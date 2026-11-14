import 'package:flutter_test/flutter_test.dart';
import 'package:mlmbuddy/data/repositories/mock_appointment_repository.dart';
import 'package:mlmbuddy/domain/models/appointment.dart';
import 'package:mlmbuddy/presentation/providers/appointment_provider.dart';

void main() {
  test('AppointmentProvider books slot and updates schedule', () async {
    final repo = MockAppointmentRepository();
    final provider = AppointmentProvider(repo);
    await provider.loadAppointments();

    final countBefore = provider.appointments.length;
    await provider.bookAppointment(
      clientName: 'Alice Smith',
      clientPhone: '+1 555-0199',
      slotTime: DateTime.now().add(const Duration(days: 1)),
      notes: 'Interested in wellness starter kit',
    );
    expect(provider.appointments.length, countBefore + 1);
  });

  test('AppointmentProvider generates conflict-free available slots', () async {
    final repo = MockAppointmentRepository();
    final provider = AppointmentProvider(repo);
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final slots = await provider.fetchAvailableSlots(tomorrow);

    expect(slots.isNotEmpty, isTrue);
    expect(slots.any((s) => s.isAvailable), isTrue);
  });
}
