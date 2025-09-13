import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/appointment_model.dart';
import '../services/database_service.dart';

final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService.instance,
);

final patientAppointmentsProvider =
    FutureProvider.family<List<AppointmentModel>, String>((
      ref,
      patientId,
    ) async {
      final databaseService = ref.watch(databaseServiceProvider);
      return await databaseService.getPatientAppointments(patientId);
    });

final doctorAppointmentsProvider =
    FutureProvider.family<List<AppointmentModel>, String>((
      ref,
      doctorId,
    ) async {
      final databaseService = ref.watch(databaseServiceProvider);
      return await databaseService.getDoctorAppointments(doctorId);
    });

final patientAppointmentsStreamProvider =
    StreamProvider.family<List<AppointmentModel>, String>((ref, patientId) {
      final databaseService = ref.watch(databaseServiceProvider);
      return databaseService.getPatientAppointmentsStream(patientId);
    });

final doctorAppointmentsStreamProvider =
    StreamProvider.family<List<AppointmentModel>, String>((ref, doctorId) {
      final databaseService = ref.watch(databaseServiceProvider);
      return databaseService.getDoctorAppointmentsStream(doctorId);
    });

final createAppointmentProvider =
    FutureProvider.family<String, AppointmentModel>((ref, appointment) async {
      final databaseService = ref.watch(databaseServiceProvider);
      return await databaseService.createAppointment(appointment);
    });

final updateAppointmentStatusProvider =
    FutureProvider.family<void, UpdateAppointmentStatusParams>((
      ref,
      params,
    ) async {
      final databaseService = ref.watch(databaseServiceProvider);
      await databaseService.updateAppointmentStatus(
        params.appointmentId,
        params.status,
      );
    });

final updateAppointmentProvider =
    FutureProvider.family<void, UpdateAppointmentParams>((ref, params) async {
      final databaseService = ref.watch(databaseServiceProvider);
      await databaseService.updateAppointment(
        params.appointmentId,
        params.updates,
      );
    });

class UpdateAppointmentStatusParams {
  final String appointmentId;
  final AppointmentStatus status;

  UpdateAppointmentStatusParams({
    required this.appointmentId,
    required this.status,
  });
}

class UpdateAppointmentParams {
  final String appointmentId;
  final Map<String, dynamic> updates;

  UpdateAppointmentParams({required this.appointmentId, required this.updates});
}
