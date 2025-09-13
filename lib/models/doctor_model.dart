import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String id;
  final String name;
  final String email;
  final String specialization;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String? bio;
  final double rating;
  final int totalReviews;
  final List<String> availableDays; // ['monday', 'tuesday', etc.]
  final Map<String, List<String>>
  availability; // {'monday': ['09:00', '10:00']}
  final int consultationDuration; // in minutes
  final double consultationFee;
  final DateTime createdAt;
  final DateTime updatedAt;

  DoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.specialization,
    this.phoneNumber,
    this.profileImageUrl,
    this.bio,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.availableDays = const [],
    this.availability = const {},
    this.consultationDuration = 30,
    this.consultationFee = 0.0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DoctorModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return DoctorModel(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      specialization: data['specialization'] ?? '',
      phoneNumber: data['phoneNumber'],
      profileImageUrl: data['profileImageUrl'],
      bio: data['bio'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      totalReviews: data['totalReviews'] ?? 0,
      availableDays: List<String>.from(data['availableDays'] ?? []),
      availability: Map<String, List<String>>.from(
        data['availability']?.map(
              (key, value) => MapEntry(key, List<String>.from(value)),
            ) ??
            {},
      ),
      consultationDuration: data['consultationDuration'] ?? 30,
      consultationFee: (data['consultationFee'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'specialization': specialization,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'bio': bio,
      'rating': rating,
      'totalReviews': totalReviews,
      'availableDays': availableDays,
      'availability': availability,
      'consultationDuration': consultationDuration,
      'consultationFee': consultationFee,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  DoctorModel copyWith({
    String? id,
    String? name,
    String? email,
    String? specialization,
    String? phoneNumber,
    String? profileImageUrl,
    String? bio,
    double? rating,
    int? totalReviews,
    List<String>? availableDays,
    Map<String, List<String>>? availability,
    int? consultationDuration,
    double? consultationFee,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoctorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      specialization: specialization ?? this.specialization,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      bio: bio ?? this.bio,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      availableDays: availableDays ?? this.availableDays,
      availability: availability ?? this.availability,
      consultationDuration: consultationDuration ?? this.consultationDuration,
      consultationFee: consultationFee ?? this.consultationFee,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool isAvailableOnDay(String day) {
    return availableDays.contains(day.toLowerCase());
  }

  List<String> getAvailableTimeSlots(String day) {
    return availability[day.toLowerCase()] ?? [];
  }
}


