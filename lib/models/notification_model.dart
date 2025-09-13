import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  appointmentConfirmation,
  appointmentReminder,
  appointmentCancellation,
  appointmentReschedule,
  general,
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final Map<String, dynamic>? data; // Additional data like appointmentId
  final DateTime createdAt;
  final DateTime? readAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    this.data,
    required this.createdAt,
    this.readAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> docData = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      userId: docData['userId'] ?? '',
      title: docData['title'] ?? '',
      body: docData['body'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.toString() == 'NotificationType.${docData['type']}',
        orElse: () => NotificationType.general,
      ),
      isRead: docData['isRead'] ?? false,
      data: docData['data'] != null
          ? Map<String, dynamic>.from(docData['data'])
          : null,
      createdAt: (docData['createdAt'] as Timestamp).toDate(),
      readAt: docData['readAt'] != null
          ? (docData['readAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.toString().split('.').last,
      'isRead': isRead,
      'data': data,
      'createdAt': Timestamp.fromDate(createdAt),
      'readAt': readAt != null ? Timestamp.fromDate(readAt!) : null,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    NotificationType? type,
    bool? isRead,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }

  String get typeDisplayName {
    switch (type) {
      case NotificationType.appointmentConfirmation:
        return 'Appointment Confirmation';
      case NotificationType.appointmentReminder:
        return 'Appointment Reminder';
      case NotificationType.appointmentCancellation:
        return 'Appointment Cancellation';
      case NotificationType.appointmentReschedule:
        return 'Appointment Reschedule';
      case NotificationType.general:
        return 'General';
    }
  }
}


