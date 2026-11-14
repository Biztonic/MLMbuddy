enum AppointmentStatus { scheduled, completed, cancelled }

class BookingSlot {
  final DateTime dateTime;
  final bool isAvailable;

  const BookingSlot({
    required this.dateTime,
    this.isAvailable = true,
  });
}

class Appointment {
  final String id;
  final String distributorId;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final String notes;
  final DateTime scheduledAt;
  final AppointmentStatus status;

  const Appointment({
    required this.id,
    required this.distributorId,
    required this.clientName,
    required this.clientPhone,
    this.clientEmail = '',
    this.notes = '',
    required this.scheduledAt,
    this.status = AppointmentStatus.scheduled,
  });

  Appointment copyWith({
    String? id,
    String? distributorId,
    String? clientName,
    String? clientPhone,
    String? clientEmail,
    String? notes,
    DateTime? scheduledAt,
    AppointmentStatus? status,
  }) {
    return Appointment(
      id: id ?? this.id,
      distributorId: distributorId ?? this.distributorId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientEmail: clientEmail ?? this.clientEmail,
      notes: notes ?? this.notes,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
    );
  }
}
