import 'package:mlmbuddy/domain/models/appointment.dart';

abstract class AppointmentRepository {
  Future<List<Appointment>> getAppointments();
  Future<void> createAppointment(Appointment appointment);
  Future<void> updateAppointmentStatus(String id, AppointmentStatus status);
  Future<List<BookingSlot>> getAvailableSlots(DateTime date);
}
