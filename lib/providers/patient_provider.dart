import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/patient_model.dart';
import '../services/database_service.dart';

final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService.instance,
);

final patientProvider = FutureProvider.family<PatientModel?, String>((
  ref,
  patientId,
) async {
  final databaseService = ref.watch(databaseServiceProvider);
  return await databaseService.getPatient(patientId);
});

final updatePatientProfileProvider = FutureProvider.family<void, PatientModel>((
  ref,
  patient,
) async {
  final databaseService = ref.watch(databaseServiceProvider);
  await databaseService.updatePatientProfile(patient);
});
