import 'package:flutter/foundation.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/domain/repositories/contact_repository.dart';

class RawPhoneContact {
  final String name;
  final String phone;
  final String? email;

  const RawPhoneContact({
    required this.name,
    required this.phone,
    this.email,
  });
}

class ContactProvider extends ChangeNotifier {
  final ContactRepository _repository;

  List<ContactLead> _contacts = [];
  bool _isLoading = false;
  WarmthLevel? _warmthFilter;
  PipelineStage? _stageFilter;
  FocusArea? _focusFilter;
  String _searchQuery = '';
  String _currentCompanyId = 'herbalife';

  ContactProvider(this._repository);

  List<ContactLead> get contacts => _contacts;
  bool get isLoading => _isLoading;
  WarmthLevel? get warmthFilter => _warmthFilter;
  PipelineStage? get stageFilter => _stageFilter;
  FocusArea? get focusFilter => _focusFilter;
  String get searchQuery => _searchQuery;
  String get currentCompanyId => _currentCompanyId;

  int get hotCount => _contacts.where((c) => c.warmth == WarmthLevel.hot).length;
  int get warmCount => _contacts.where((c) => c.warmth == WarmthLevel.warm).length;
  int get coldCount => _contacts.where((c) => c.warmth == WarmthLevel.cold).length;
  int get productCount => _contacts.where((c) => c.focus == FocusArea.product).length;
  int get businessCount => _contacts.where((c) => c.focus == FocusArea.business).length;

  List<ContactLead> get filteredContacts {
    return _contacts.where((c) {
      if (_warmthFilter != null && c.warmth != _warmthFilter) return false;
      if (_stageFilter != null && c.stage != _stageFilter) return false;
      if (_focusFilter != null && c.focus != _focusFilter) return false;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchName = c.name.toLowerCase().contains(query);
        final matchPhone = c.phone.contains(query);
        final matchNotes = c.notes.toLowerCase().contains(query);
        if (!matchName && !matchPhone && !matchNotes) return false;
      }
      return true;
    }).toList();
  }

  void setCompany(String companyId) {
    _currentCompanyId = companyId;
    notifyListeners();
  }

  void setWarmthFilter(WarmthLevel? warmth) {
    _warmthFilter = warmth;
    notifyListeners();
  }

  void setStageFilter(PipelineStage? stage) {
    _stageFilter = stage;
    notifyListeners();
  }

  void setFocusFilter(FocusArea? focus) {
    _focusFilter = focus;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadContacts() async {
    _isLoading = true;
    notifyListeners();
    _contacts = await _repository.getContacts();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addContact(ContactLead contact) async {
    await _repository.addContact(contact);
    await loadContacts();
  }

  Future<void> updateContact(ContactLead contact) async {
    await _repository.updateContact(contact);
    await loadContacts();
  }

  Future<void> deleteContact(String id) async {
    await _repository.deleteContact(id);
    await loadContacts();
  }

  Future<void> importContacts(
    List<RawPhoneContact> rawContacts, {
    WarmthLevel defaultWarmth = WarmthLevel.warm,
    FocusArea defaultFocus = FocusArea.product,
  }) async {
    final newLeads = rawContacts.map((raw) {
      final id = 'lead_${DateTime.now().microsecondsSinceEpoch}_${raw.phone.replaceAll(RegExp(r'\D'), '')}';
      return ContactLead(
        id: id,
        name: raw.name,
        phone: raw.phone,
        email: raw.email,
        companyId: _currentCompanyId,
        warmth: defaultWarmth,
        stage: PipelineStage.share,
        focus: defaultFocus,
        notes: 'Imported from phone contacts.',
        nextActionDue: DateTime.now().add(const Duration(hours: 24)),
      );
    }).toList();

    await _repository.addContacts(newLeads);
    await loadContacts();
  }

  Future<void> captureInboundBookingLead({
    required String name,
    required String phone,
    String? email,
    required String notes,
    required DateTime slotTime,
  }) async {
    // Check if phone number already exists
    final cleanIncoming = phone.replaceAll(RegExp(r'\D'), '');
    final existingIndex = _contacts.indexWhere((c) {
      final cleanExisting = c.phone.replaceAll(RegExp(r'\D'), '');
      if (cleanIncoming.isEmpty || cleanExisting.isEmpty) {
        return false;
      }
      if (cleanIncoming.length < 10 || cleanExisting.length < 10) {
        return cleanIncoming == cleanExisting;
      }
      return cleanExisting.endsWith(cleanIncoming) || cleanIncoming.endsWith(cleanExisting);
    });

    if (existingIndex != -1) {
      final existing = _contacts[existingIndex];
      final updated = existing.copyWith(
        email: existing.email ?? email,
        notes: '${existing.notes}\n[Appointment Booked]: $notes',
        nextActionDue: slotTime,
        warmth: WarmthLevel.hot, // They booked an appointment - they are hot!
        stage: existing.stage == PipelineStage.share ? PipelineStage.followUp : existing.stage,
      );
      await updateContact(updated);
    } else {
      final id = 'inbound_${DateTime.now().microsecondsSinceEpoch}';
      final newLead = ContactLead(
        id: id,
        name: name,
        phone: phone,
        email: email,
        companyId: _currentCompanyId,
        warmth: WarmthLevel.hot,
        stage: PipelineStage.followUp,
        focus: FocusArea.product,
        notes: '[Public Inbound Booking]: $notes',
        nextActionDue: slotTime,
      );
      await addContact(newLead);
    }
  }
}
