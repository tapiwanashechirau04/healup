import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';

class DataSeedingService {
  static DataSeedingService? _instance;
  static DataSeedingService get instance =>
      _instance ??= DataSeedingService._();

  DataSeedingService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> seedDummyData() async {
    try {
      // Check if doctors already exist
      final doctorsSnapshot = await _firestore
          .collection('doctors')
          .limit(1)
          .get();
      if (doctorsSnapshot.docs.isNotEmpty) {
        print('Doctors already exist, skipping seeding');
        return;
      }

      print('Seeding dummy doctor data...');

      final doctors = _getDummyDoctors();

      for (final doctor in doctors) {
        await _firestore.collection('doctors').add(doctor.toFirestore());
        print('Added doctor: ${doctor.name}');
      }

      print('Dummy data seeding completed successfully');
    } catch (e) {
      print('Error seeding dummy data: $e');
    }
  }

  List<DoctorModel> _getDummyDoctors() {
    final now = DateTime.now();

    return [
      DoctorModel(
        id: 'doctor1',
        name: 'Dr. Sarah Johnson',
        email: 'sarah.johnson@healup.com',
        specialization: 'Cardiology',
        phoneNumber: '+1-555-0101',
        bio:
            'Experienced cardiologist with over 10 years of practice. Specializes in heart disease prevention and treatment.',
        rating: 4.8,
        totalReviews: 127,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
        availability: {
          'monday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'tuesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'wednesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'thursday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'friday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
        },
        consultationDuration: 30,
        consultationFee: 150.0,
        createdAt: now,
        updatedAt: now,
      ),
      DoctorModel(
        id: 'doctor2',
        name: 'Dr. Michael Chen',
        email: 'michael.chen@healup.com',
        specialization: 'Dermatology',
        phoneNumber: '+1-555-0102',
        bio:
            'Board-certified dermatologist specializing in skin cancer detection and cosmetic dermatology.',
        rating: 4.6,
        totalReviews: 89,
        availableDays: [
          'monday',
          'tuesday',
          'wednesday',
          'thursday',
          'friday',
          'saturday',
        ],
        availability: {
          'monday': [
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'tuesday': [
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'wednesday': [
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'thursday': [
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'friday': [
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'saturday': ['09:00', '10:00', '11:00', '12:00'],
        },
        consultationDuration: 45,
        consultationFee: 120.0,
        createdAt: now,
        updatedAt: now,
      ),
      DoctorModel(
        id: 'doctor3',
        name: 'Dr. Emily Rodriguez',
        email: 'emily.rodriguez@healup.com',
        specialization: 'Pediatrics',
        phoneNumber: '+1-555-0103',
        bio:
            'Pediatrician with a passion for children\'s health. Specializes in developmental pediatrics and adolescent medicine.',
        rating: 4.9,
        totalReviews: 203,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
        availability: {
          'monday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
          ],
          'tuesday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
          ],
          'wednesday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
          ],
          'thursday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
          ],
          'friday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
          ],
        },
        consultationDuration: 30,
        consultationFee: 100.0,
        createdAt: now,
        updatedAt: now,
      ),
      DoctorModel(
        id: 'doctor4',
        name: 'Dr. David Kim',
        email: 'david.kim@healup.com',
        specialization: 'Orthopedics',
        phoneNumber: '+1-555-0104',
        bio:
            'Orthopedic surgeon specializing in sports medicine and joint replacement surgery.',
        rating: 4.7,
        totalReviews: 156,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
        availability: {
          'monday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'tuesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'wednesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'thursday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'friday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
        },
        consultationDuration: 45,
        consultationFee: 200.0,
        createdAt: now,
        updatedAt: now,
      ),
      DoctorModel(
        id: 'doctor5',
        name: 'Dr. Lisa Thompson',
        email: 'lisa.thompson@healup.com',
        specialization: 'Neurology',
        phoneNumber: '+1-555-0105',
        bio:
            'Neurologist with expertise in treating migraines, epilepsy, and neurodegenerative diseases.',
        rating: 4.5,
        totalReviews: 94,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
        availability: {
          'monday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'tuesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'wednesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'thursday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'friday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
        },
        consultationDuration: 60,
        consultationFee: 180.0,
        createdAt: now,
        updatedAt: now,
      ),
      DoctorModel(
        id: 'doctor6',
        name: 'Dr. James Wilson',
        email: 'james.wilson@healup.com',
        specialization: 'General Medicine',
        phoneNumber: '+1-555-0106',
        bio:
            'Family medicine physician providing comprehensive healthcare for patients of all ages.',
        rating: 4.4,
        totalReviews: 178,
        availableDays: [
          'monday',
          'tuesday',
          'wednesday',
          'thursday',
          'friday',
          'saturday',
        ],
        availability: {
          'monday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'tuesday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'wednesday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'thursday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'friday': [
            '08:00',
            '09:00',
            '10:00',
            '11:00',
            '14:00',
            '15:00',
            '16:00',
            '17:00',
          ],
          'saturday': ['09:00', '10:00', '11:00', '12:00', '13:00'],
        },
        consultationDuration: 30,
        consultationFee: 80.0,
        createdAt: now,
        updatedAt: now,
      ),
      DoctorModel(
        id: 'doctor7',
        name: 'Dr. Maria Garcia',
        email: 'maria.garcia@healup.com',
        specialization: 'Psychiatry',
        phoneNumber: '+1-555-0107',
        bio:
            'Psychiatrist specializing in mood disorders, anxiety, and cognitive behavioral therapy.',
        rating: 4.6,
        totalReviews: 112,
        availableDays: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
        availability: {
          'monday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'tuesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'wednesday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'thursday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
          'friday': ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00'],
        },
        consultationDuration: 50,
        consultationFee: 160.0,
        createdAt: now,
        updatedAt: now,
      ),
    ];
  }
}


