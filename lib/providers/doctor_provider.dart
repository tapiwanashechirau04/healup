import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/doctor_model.dart';
import '../services/database_service.dart';

final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService.instance,
);

final doctorsProvider = FutureProvider<List<DoctorModel>>((ref) async {
  final databaseService = ref.watch(databaseServiceProvider);
  return await databaseService.getAllDoctors();
});

final doctorProvider = FutureProvider.family<DoctorModel?, String>((
  ref,
  doctorId,
) async {
  final databaseService = ref.watch(databaseServiceProvider);
  return await databaseService.getDoctor(doctorId);
});

final searchDoctorsProvider = FutureProvider.family<List<DoctorModel>, String>((
  ref,
  query,
) async {
  final databaseService = ref.watch(databaseServiceProvider);
  if (query.isEmpty) return [];
  return await databaseService.searchDoctors(query);
});

final doctorsBySpecializationProvider =
    FutureProvider.family<List<DoctorModel>, String>((
      ref,
      specialization,
    ) async {
      final databaseService = ref.watch(databaseServiceProvider);
      return await databaseService.getDoctorsBySpecialization(specialization);
    });

final updateDoctorProfileProvider = FutureProvider.family<void, DoctorModel>((
  ref,
  doctor,
) async {
  final databaseService = ref.watch(databaseServiceProvider);
  await databaseService.updateDoctorProfile(doctor);
});


