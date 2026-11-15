import 'package:flutter/foundation.dart';
import 'package:mlmbuddy/domain/models/appointment.dart';
import 'package:mlmbuddy/domain/repositories/appointment_repository.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentRepository _repository;
  final Function(Appointment appointment)? onAppointmentBooked;

  List<Appointment> _appointments = [];
  bool _isLoading = false;
  final String _distributorUsername = 'alex_herba';
  int _slotDurationMinutes = 30;

  AppointmentProvider(
    this._repository, {
    this.onAppointmentBooked,
  }) {
    loadAppointments();
  }

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String get distributorUsername => _distributorUsername;
  int get slotDurationMinutes => _slotDurationMinutes;

  List<Appointment> get upcomingAppointments {
    final now = DateTime.now();
    return _appointments
        .where((a) => a.status == AppointmentStatus.scheduled && a.scheduledAt.isAfter(now.subtract(const Duration(hours: 1))))
        .toList();
  }

  Future<void> loadAppointments() async {
    _isLoading = true;
    notifyListeners();
    _appointments = await _repository.getAppointments();
    _isLoading = false;
    notifyListeners();
  }

  Future<List<BookingSlot>> fetchAvailableSlots(DateTime date) async {
    return await _repository.getAvailableSlots(date);
  }

  Future<void> bookAppointment({
    required String clientName,
    required String clientPhone,
    String clientEmail = '',
    String notes = '',
    required DateTime slotTime,
  }) async {
    final newAppointment = Appointment(
      id: 'apt_${DateTime.now().microsecondsSinceEpoch}',
      distributorId: _distributorUsername,
      clientName: clientName,
      clientPhone: clientPhone,
      clientEmail: clientEmail,
      notes: notes,
      scheduledAt: slotTime,
      status: AppointmentStatus.scheduled,
    );

    await _repository.createAppointment(newAppointment);
    await loadAppointments();
    if (onAppointmentBooked != null) {
      await onAppointmentBooked!(newAppointment);
    }
  }

  Future<void> updateStatus(String id, AppointmentStatus status) async {
    await _repository.updateAppointmentStatus(id, status);
    await loadAppointments();
  }

  void updateAvailabilityConfig({required int durationMinutes}) {
    _slotDurationMinutes = durationMinutes;
    notifyListeners();
  }
}
