import 'package:flutter/foundation.dart';
import 'package:mlmbuddy/core/utils/whatsapp_helper.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/domain/models/outreach_template.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';

class OutreachProvider extends ChangeNotifier {
  final ContactProvider _contactProvider;
  final List<OutreachTemplate> _templates = OutreachTemplate.defaultTemplates();

  List<ContactLead> _queue = [];
  int _currentIndex = 0;
  OutreachTemplate? _selectedTemplate;
  String? _customLink;
  int _completedToday = 0;

  OutreachProvider(this._contactProvider) {
    buildQueue();
  }

  List<ContactLead> get queue => _queue;
  int get currentIndex => _currentIndex;
  int get completedToday => _completedToday;
  List<OutreachTemplate> get templates => _templates;
  OutreachTemplate? get selectedTemplate => _selectedTemplate;

  ContactLead? get currentContact {
    if (_currentIndex < 0 || _currentIndex >= _queue.length) return null;
    return _queue[_currentIndex];
  }

  bool get isQueueFinished => _queue.isEmpty || _currentIndex >= _queue.length;

  void buildQueue() {
    final contacts = _contactProvider.contacts;
    final now = DateTime.now();

    // Prioritize contacts where follow-up or repurchase is due
    final followUps = contacts.where((c) {
      if (c.stage != PipelineStage.followUp) return false;
      return c.nextActionDue == null || c.nextActionDue!.isBefore(now.add(const Duration(hours: 1)));
    }).toList();

    final repurchases = contacts.where((c) {
      if (c.stage != PipelineStage.repurchase) return false;
      return c.repurchaseDueDate == null || c.repurchaseDueDate!.isBefore(now.add(const Duration(days: 3)));
    }).toList();

    final shares = contacts.where((c) {
      if (c.stage != PipelineStage.share) return false;
      return c.lastContactedAt == null || (c.nextActionDue != null && c.nextActionDue!.isBefore(now.add(const Duration(hours: 1))));
    }).toList();

    _queue = [...followUps, ...repurchases, ...shares];
    if (_queue.isEmpty && contacts.isNotEmpty) {
      _queue = contacts.where((c) => c.stage != PipelineStage.convert).toList();
    }
    _currentIndex = 0;
    _updateSelectedTemplateForCurrent();
    notifyListeners();
  }

  void _updateSelectedTemplateForCurrent() {
    final contact = currentContact;
    if (contact == null) {
      _selectedTemplate = null;
      return;
    }

    _selectedTemplate = _templates.firstWhere(
      (t) => t.stage == contact.stage,
      orElse: () => _templates.first,
    );
  }

  void selectTemplate(OutreachTemplate template) {
    _selectedTemplate = template;
    notifyListeners();
  }

  void setCustomLink(String link) {
    _customLink = link;
    notifyListeners();
  }

  String renderCurrentMessage() {
    final contact = currentContact;
    if (contact == null) return '';

    final template = _selectedTemplate ?? _templates.first;
    return template.render(
      contactName: contact.name,
      productName: contact.focus == FocusArea.business ? 'our business opportunity' : 'wellness nutrition pack',
      customLink: _customLink ?? 'https://mlmbuddy.app/p/${contact.id}',
    );
  }

  Future<bool> launchWhatsAppForCurrent() async {
    final contact = currentContact;
    if (contact == null) return false;

    final msg = renderCurrentMessage();
    return await WhatsAppHelper.launchWhatsApp(phone: contact.phone, message: msg);
  }

  Future<void> markCurrentAndAdvance({
    required PipelineStage newStage,
    String? note,
  }) async {
    final contact = currentContact;
    if (contact != null) {
      final updatedNotes = note != null && note.isNotEmpty
          ? '${contact.notes}\n[Outreach]: $note'
          : contact.notes;

      DateTime? nextAction;
      if (newStage == PipelineStage.share) {
        nextAction = DateTime.now().add(const Duration(hours: 24));
      } else if (newStage == PipelineStage.followUp) {
        nextAction = DateTime.now().add(const Duration(days: 3));
      } else if (newStage == PipelineStage.convert) {
        nextAction = null;
      }

      final updated = contact.copyWith(
        stage: newStage,
        notes: updatedNotes,
        lastContactedAt: DateTime.now(),
        nextActionDue: nextAction,
        repurchaseDueDate: newStage == PipelineStage.convert
            ? DateTime.now().add(const Duration(days: 30))
            : contact.repurchaseDueDate,
      );

      await _contactProvider.updateContact(updated);
      _completedToday++;
    }

    _currentIndex++;
    _updateSelectedTemplateForCurrent();
    notifyListeners();
  }

  void skipCurrent() {
    _currentIndex++;
    _updateSelectedTemplateForCurrent();
    notifyListeners();
  }
}
