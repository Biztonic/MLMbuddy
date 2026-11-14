import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/domain/repositories/contact_repository.dart';

class MockContactRepository implements ContactRepository {
  final List<ContactLead> _contacts = [];

  MockContactRepository() {
    _seedContacts();
  }

  void _seedContacts() {
    final now = DateTime.now();
    _contacts.addAll([
      ContactLead(
        id: 'lead-1',
        name: 'Priya Patel',
        phone: '+91 98234 56789',
        email: 'priya.p@example.com',
        companyId: 'herbalife',
        warmth: WarmthLevel.hot,
        stage: PipelineStage.followUp,
        focus: FocusArea.product,
        notes: 'Tried shake sample, loved mango flavour. Waiting on price discount.',
        lastContactedAt: now.subtract(const Duration(days: 2)),
        nextActionDue: now.subtract(const Duration(hours: 3)), // Due now
      ),
      ContactLead(
        id: 'lead-2',
        name: 'Amit Verma',
        phone: '+91 91234 56780',
        email: 'amit.verma@example.com',
        companyId: 'herbalife',
        warmth: WarmthLevel.hot,
        stage: PipelineStage.share,
        focus: FocusArea.business,
        notes: 'Looking for part-time income opportunity. Invited to Saturday Zoom rally.',
        lastContactedAt: now.subtract(const Duration(days: 1)),
        nextActionDue: now.add(const Duration(hours: 12)),
      ),
      ContactLead(
        id: 'lead-3',
        name: 'Sneha Kulkarni',
        phone: '+91 99887 76655',
        email: 'sneha.k@example.com',
        companyId: 'herbalife',
        warmth: WarmthLevel.warm,
        stage: PipelineStage.followUp,
        focus: FocusArea.product,
        notes: 'Weight management inquiry. Asked for nutrition facts sheet.',
        lastContactedAt: now.subtract(const Duration(days: 3)),
        nextActionDue: now.subtract(const Duration(hours: 1)), // Due now
      ),
      ContactLead(
        id: 'lead-4',
        name: 'Rajesh Nair',
        phone: '+91 97654 32109',
        email: 'rajesh.n@example.com',
        companyId: 'vestige',
        warmth: WarmthLevel.cold,
        stage: PipelineStage.share,
        focus: FocusArea.business,
        notes: 'Met at fitness expo. Needs introductory brochure.',
        lastContactedAt: null,
        nextActionDue: now.subtract(const Duration(hours: 5)),
      ),
      ContactLead(
        id: 'lead-5',
        name: 'Deepika Iyer',
        phone: '+91 98980 12345',
        email: 'deepika.i@example.com',
        companyId: 'herbalife',
        warmth: WarmthLevel.hot,
        stage: PipelineStage.convert,
        focus: FocusArea.product,
        notes: 'Purchased Formula 1 + Afresh combo! Set 30-day refill check.',
        lastContactedAt: now.subtract(const Duration(days: 5)),
        nextActionDue: null,
        repurchaseDueDate: now.add(const Duration(days: 25)),
        isCustomer: true,
      ),
      ContactLead(
        id: 'lead-6',
        name: 'Vikram Joshi',
        phone: '+91 94567 89012',
        email: 'vikram.j@example.com',
        companyId: 'herbalife',
        warmth: WarmthLevel.warm,
        stage: PipelineStage.repurchase,
        focus: FocusArea.product,
        notes: '28 days since last protein canister purchase. Due for refill!',
        lastContactedAt: now.subtract(const Duration(days: 28)),
        nextActionDue: now.subtract(const Duration(hours: 2)), // Due now
        repurchaseDueDate: now.subtract(const Duration(days: 1)),
        isCustomer: true,
      ),
      ContactLead(
        id: 'lead-7',
        name: 'Ananya Roy',
        phone: '+91 93456 78901',
        email: 'ananya.roy@example.com',
        companyId: 'amway',
        warmth: WarmthLevel.cold,
        stage: PipelineStage.share,
        focus: FocusArea.product,
        notes: 'Skin care catalog shared via WhatsApp.',
        lastContactedAt: now.subtract(const Duration(days: 4)),
        nextActionDue: now.add(const Duration(days: 2)),
      ),
    ]);
  }

  @override
  Future<List<ContactLead>> getContacts() async {
    return List.unmodifiable(_contacts);
  }

  @override
  Future<ContactLead?> getContactById(String id) async {
    try {
      return _contacts.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> addContact(ContactLead contact) async {
    _contacts.removeWhere((c) => c.id == contact.id);
    _contacts.insert(0, contact);
  }

  @override
  Future<void> addContacts(List<ContactLead> contacts) async {
    for (final contact in contacts) {
      await addContact(contact);
    }
  }

  @override
  Future<void> updateContact(ContactLead contact) async {
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
    } else {
      _contacts.insert(0, contact);
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);
  }

  @override
  Future<List<ContactLead>> getDueFollowups() async {
    final now = DateTime.now();
    return _contacts.where((c) {
      if (c.stage != PipelineStage.followUp && c.stage != PipelineStage.share) {
        return false;
      }
      return c.nextActionDue != null && c.nextActionDue!.isBefore(now.add(const Duration(hours: 1)));
    }).toList();
  }

  @override
  Future<List<ContactLead>> getDueRepurchases() async {
    final now = DateTime.now();
    return _contacts.where((c) {
      return c.stage == PipelineStage.repurchase ||
          (c.repurchaseDueDate != null && c.repurchaseDueDate!.isBefore(now.add(const Duration(days: 3))));
    }).toList();
  }
}
