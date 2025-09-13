import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';
import '../models/patient_model.dart';
import '../models/appointment_model.dart';
import '../models/notification_model.dart';
import 'firebase_service.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();

  DatabaseService._();

  final FirebaseFirestore _firestore = FirebaseService.instance.firestore;

  // Doctor operations
  Future<List<DoctorModel>> getAllDoctors() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('doctors')
          .orderBy('name')
          .get();

      return snapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting doctors: $e');
      return [];
    }
  }

  Future<DoctorModel?> getDoctor(String doctorId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('doctors')
          .doc(doctorId)
          .get();

      if (doc.exists) {
        return DoctorModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting doctor: $e');
      return null;
    }
  }

  Future<void> updateDoctorProfile(DoctorModel doctor) async {
    try {
      await _firestore
          .collection('doctors')
          .doc(doctor.id)
          .update(doctor.toFirestore());
    } catch (e) {
      print('Error updating doctor profile: $e');
      rethrow;
    }
  }

  // Patient operations
  Future<PatientModel?> getPatient(String patientId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('patients')
          .doc(patientId)
          .get();

      if (doc.exists) {
        return PatientModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting patient: $e');
      return null;
    }
  }

  Future<void> updatePatientProfile(PatientModel patient) async {
    try {
      await _firestore
          .collection('patients')
          .doc(patient.id)
          .update(patient.toFirestore());
    } catch (e) {
      print('Error updating patient profile: $e');
      rethrow;
    }
  }

  // Appointment operations
  Future<String> createAppointment(AppointmentModel appointment) async {
    try {
      final DocumentReference docRef = await _firestore
          .collection('appointments')
          .add(appointment.toFirestore());
      return docRef.id;
    } catch (e) {
      print('Error creating appointment: $e');
      rethrow;
    }
  }

  Future<List<AppointmentModel>> getPatientAppointments(
    String patientId,
  ) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('appointments')
          .where('patientId', isEqualTo: patientId)
          .orderBy('appointmentDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting patient appointments: $e');
      return [];
    }
  }

  Future<List<AppointmentModel>> getDoctorAppointments(String doctorId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('appointments')
          .where('doctorId', isEqualTo: doctorId)
          .orderBy('appointmentDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AppointmentModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting doctor appointments: $e');
      return [];
    }
  }

  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': status.toString().split('.').last,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error updating appointment status: $e');
      rethrow;
    }
  }

  Future<void> updateAppointment(
    String appointmentId,
    Map<String, dynamic> updates,
  ) async {
    try {
      updates['updatedAt'] = Timestamp.fromDate(DateTime.now());
      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .update(updates);
    } catch (e) {
      print('Error updating appointment: $e');
      rethrow;
    }
  }

  // Notification operations
  Future<void> createNotification(NotificationModel notification) async {
    try {
      await _firestore
          .collection('notifications')
          .add(notification.toFirestore());
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }

  Future<List<NotificationModel>> getUserNotifications(String userId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting user notifications: $e');
      return [];
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
        'readAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  // Search operations
  Future<List<DoctorModel>> searchDoctors(String query) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('doctors')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: query + 'z')
          .get();

      return snapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error searching doctors: $e');
      return [];
    }
  }

  Future<List<DoctorModel>> getDoctorsBySpecialization(
    String specialization,
  ) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('doctors')
          .where('specialization', isEqualTo: specialization)
          .get();

      return snapshot.docs
          .map((doc) => DoctorModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error getting doctors by specialization: $e');
      return [];
    }
  }

  // Stream operations for real-time updates
  Stream<List<AppointmentModel>> getPatientAppointmentsStream(
    String patientId,
  ) {
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppointmentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<AppointmentModel>> getDoctorAppointmentsStream(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppointmentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<NotificationModel>> getUserNotificationsStream(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .toList(),
        );
  }
}


