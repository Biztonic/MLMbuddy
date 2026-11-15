import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_appointment_repository.dart';
import 'package:mlmbuddy/data/repositories/mock_contact_repository.dart';
import 'package:mlmbuddy/domain/models/contact_lead.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';
import 'package:mlmbuddy/presentation/providers/contact_provider.dart';

void main() {
  test('Booking an appointment automatically registers prospect as Hot lead in Pure List', () async {
    final contactRepo = MockContactRepository();
    final contactProvider = ContactProvider(contactRepo);
    await contactProvider.loadContacts();

    final appointmentRepo = MockAppointmentRepository();
    final appointmentProvider = AppointmentProvider(
      appointmentRepo,
      onAppointmentBooked: (apt) async {
        await contactProvider.captureInboundBookingLead(
          name: apt.clientName,
          phone: apt.clientPhone,
          email: apt.clientEmail,
          notes: 'Inbound booking: ${apt.notes}',
          slotTime: apt.scheduledAt,
        );
      },
    );

    final countBefore = contactProvider.contacts.length;
    final slotTime = DateTime.now().add(const Duration(days: 1));

    await appointmentProvider.bookAppointment(
      clientName: 'Kavita Singhania',
      clientPhone: '+91 98123 45678',
      notes: 'Interested in weight loss plan',
      slotTime: slotTime,
    );

    expect(contactProvider.contacts.length, countBefore + 1);
    final newLead = contactProvider.contacts.firstWhere((c) => c.phone == '+91 98123 45678');
    expect(newLead.name, 'Kavita Singhania');
    expect(newLead.warmth, WarmthLevel.hot);
    expect(newLead.stage, PipelineStage.followUp);
    expect(newLead.notes, contains('weight loss plan'));
  });

  test('Booking for existing contact updates notes and sets nextActionDue without duplicating', () async {
    final contactRepo = MockContactRepository();
    final contactProvider = ContactProvider(contactRepo);
    await contactProvider.loadContacts();

    final existing = contactProvider.contacts.first;
    final countBefore = contactProvider.contacts.length;
    final slotTime = DateTime.now().add(const Duration(days: 2));

    await contactProvider.captureInboundBookingLead(
      name: existing.name,
      phone: existing.phone,
      notes: 'Scheduled business discovery',
      slotTime: slotTime,
    );

    expect(contactProvider.contacts.length, countBefore);
    final updated = contactProvider.contacts.firstWhere((c) => c.id == existing.id);
    expect(updated.notes, contains('Scheduled business discovery'));
    expect(updated.nextActionDue, slotTime);
  });
}
