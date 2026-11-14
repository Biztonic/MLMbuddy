import 'package:mlmbuddy/domain/models/appointment.dart';
import 'package:mlmbuddy/domain/repositories/appointment_repository.dart';

class MockAppointmentRepository implements AppointmentRepository {
  final List<Appointment> _appointments = [];

  MockAppointmentRepository() {
    _seedAppointments();
  }

  void _seedAppointments() {
    final now = DateTime.now();
    _appointments.addAll([
      Appointment(
        id: 'apt-1',
        distributorId: 'current-user',
        clientName: 'Priya Patel',
        clientPhone: '+91 98234 56789',
        clientEmail: 'priya.p@example.com',
        notes: 'Discussion on 30-Day Breakfast Program & taste test',
        scheduledAt: DateTime(now.year, now.month, now.day, 16, 0),
        status: AppointmentStatus.scheduled,
      ),
      Appointment(
        id: 'apt-2',
        distributorId: 'current-user',
        clientName: 'Amit Verma',
        clientPhone: '+91 91234 56780',
        clientEmail: 'amit.verma@example.com',
        notes: 'Business opportunity walkthrough & mentor onboarding',
        scheduledAt: DateTime(now.year, now.month, now.day + 1, 11, 30),
        status: AppointmentStatus.scheduled,
      ),
      Appointment(
        id: 'apt-3',
        distributorId: 'current-user',
        clientName: 'Vikram Joshi',
        clientPhone: '+91 94567 89012',
        clientEmail: 'vikram.j@example.com',
        notes: 'Monthly wellness review & repurchase check-in',
        scheduledAt: DateTime(now.year, now.month, now.day - 1, 15, 0),
        status: AppointmentStatus.completed,
      ),
    ]);
  }

  @override
  Future<List<Appointment>> getAppointments() async {
    return List.unmodifiable(_appointments);
  }

  @override
  Future<void> createAppointment(Appointment appointment) async {
    _appointments.add(appointment);
  }

  @override
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status) async {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _appointments[index] = _appointments[index].copyWith(status: status);
    }
  }

  @override
  Future<List<BookingSlot>> getAvailableSlots(DateTime date) async {
    // Generate 30-minute standard distributor consultation windows: 10am to 7pm
    final slots = <BookingSlot>[];
    final hours = [10, 11, 14, 15, 16, 17, 18];

    for (final h in hours) {
      for (final m in [0, 30]) {
        final slotTime = DateTime(date.year, date.month, date.day, h, m);
        final isBooked = _appointments.any((a) =>
            a.status == AppointmentStatus.scheduled &&
            a.scheduledAt.year == slotTime.year &&
            a.scheduledAt.month == slotTime.month &&
            a.scheduledAt.day == slotTime.day &&
            a.scheduledAt.hour == slotTime.hour &&
            a.scheduledAt.minute == slotTime.minute);

        slots.add(BookingSlot(dateTime: slotTime, isAvailable: !isBooked));
      }
    }
    return slots;
  }
}
