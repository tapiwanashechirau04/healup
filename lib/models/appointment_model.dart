import 'package:cloud_firestore/cloud_firestore.dart';

enum AppointmentStatus { pending, confirmed, cancelled, completed, rescheduled }

class AppointmentModel {
  final String id;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final String doctorSpecialization;
  final DateTime appointmentDate;
  final String timeSlot;
  final AppointmentStatus status;
  final String? reason;
  final String? notes;
  final String? prescription;
  final double consultationFee;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? rescheduledFromId;
  final DateTime? rescheduledAt;

  AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.doctorName,
    required this.doctorSpecialization,
    required this.appointmentDate,
    required this.timeSlot,
    this.status = AppointmentStatus.pending,
    this.reason,
    this.notes,
    this.prescription,
    this.consultationFee = 0.0,
    required this.createdAt,
    required this.updatedAt,
    this.rescheduledFromId,
    this.rescheduledAt,
  });

  factory AppointmentModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AppointmentModel(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      patientName: data['patientName'] ?? '',
      doctorName: data['doctorName'] ?? '',
      doctorSpecialization: data['doctorSpecialization'] ?? '',
      appointmentDate: (data['appointmentDate'] as Timestamp).toDate(),
      timeSlot: data['timeSlot'] ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.toString() == 'AppointmentStatus.${data['status']}',
        orElse: () => AppointmentStatus.pending,
      ),
      reason: data['reason'],
      notes: data['notes'],
      prescription: data['prescription'],
      consultationFee: (data['consultationFee'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      rescheduledFromId: data['rescheduledFromId'],
      rescheduledAt: data['rescheduledAt'] != null
          ? (data['rescheduledAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'patientName': patientName,
      'doctorName': doctorName,
      'doctorSpecialization': doctorSpecialization,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'timeSlot': timeSlot,
      'status': status.toString().split('.').last,
      'reason': reason,
      'notes': notes,
      'prescription': prescription,
      'consultationFee': consultationFee,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'rescheduledFromId': rescheduledFromId,
      'rescheduledAt': rescheduledAt != null
          ? Timestamp.fromDate(rescheduledAt!)
          : null,
    };
  }

  AppointmentModel copyWith({
    String? id,
    String? patientId,
    String? doctorId,
    String? patientName,
    String? doctorName,
    String? doctorSpecialization,
    DateTime? appointmentDate,
    String? timeSlot,
    AppointmentStatus? status,
    String? reason,
    String? notes,
    String? prescription,
    double? consultationFee,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? rescheduledFromId,
    DateTime? rescheduledAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
      doctorSpecialization: doctorSpecialization ?? this.doctorSpecialization,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      timeSlot: timeSlot ?? this.timeSlot,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      prescription: prescription ?? this.prescription,
      consultationFee: consultationFee ?? this.consultationFee,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rescheduledFromId: rescheduledFromId ?? this.rescheduledFromId,
      rescheduledAt: rescheduledAt ?? this.rescheduledAt,
    );
  }

  bool get isUpcoming {
    return appointmentDate.isAfter(DateTime.now()) &&
        status != AppointmentStatus.cancelled &&
        status != AppointmentStatus.completed;
  }

  bool get isPast {
    return appointmentDate.isBefore(DateTime.now()) ||
        status == AppointmentStatus.completed;
  }

  String get statusDisplayName {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.rescheduled:
        return 'Rescheduled';
    }
  }
}


