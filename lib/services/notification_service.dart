import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/notification_model.dart';
import '../models/appointment_model.dart';
import 'database_service.dart';

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<void> initialize() async {
    // Initialize local notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for iOS
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
  }

  Future<void> scheduleAppointmentReminder({
    required AppointmentModel appointment,
    required int minutesBefore,
  }) async {
    final DateTime reminderTime = appointment.appointmentDate.subtract(
      Duration(minutes: minutesBefore),
    );

    if (reminderTime.isBefore(DateTime.now())) return;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'appointment_reminders',
          'Appointment Reminders',
          channelDescription: 'Notifications for upcoming appointments',
          importance: Importance.high,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _localNotifications.zonedSchedule(
      appointment.id.hashCode,
      'Appointment Reminder',
      'You have an appointment with Dr. ${appointment.doctorName} at ${_formatTime(appointment.appointmentDate)}',
      tz.TZDateTime.from(reminderTime, tz.getLocation('UTC')),
      platformDetails,
      payload: appointment.id,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAppointmentReminder(String appointmentId) async {
    await _localNotifications.cancel(appointmentId.hashCode);
  }

  Future<void> sendAppointmentConfirmation({
    required String userId,
    required AppointmentModel appointment,
  }) async {
    final notification = NotificationModel(
      id: '', // Will be set by Firestore
      userId: userId,
      title: 'Appointment Confirmed',
      body:
          'Your appointment with Dr. ${appointment.doctorName} on ${_formatDate(appointment.appointmentDate)} at ${appointment.timeSlot} has been confirmed.',
      type: NotificationType.appointmentConfirmation,
      data: {'appointmentId': appointment.id},
      createdAt: DateTime.now(),
    );

    await _databaseService.createNotification(notification);
    await _sendPushNotification(notification);
  }

  Future<void> sendAppointmentCancellation({
    required String userId,
    required AppointmentModel appointment,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: userId,
      title: 'Appointment Cancelled',
      body:
          'Your appointment with Dr. ${appointment.doctorName} on ${_formatDate(appointment.appointmentDate)} has been cancelled.',
      type: NotificationType.appointmentCancellation,
      data: {'appointmentId': appointment.id},
      createdAt: DateTime.now(),
    );

    await _databaseService.createNotification(notification);
    await _sendPushNotification(notification);
  }

  Future<void> sendAppointmentReschedule({
    required String userId,
    required AppointmentModel appointment,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: userId,
      title: 'Appointment Rescheduled',
      body:
          'Your appointment with Dr. ${appointment.doctorName} has been rescheduled to ${_formatDate(appointment.appointmentDate)} at ${appointment.timeSlot}.',
      type: NotificationType.appointmentReschedule,
      data: {'appointmentId': appointment.id},
      createdAt: DateTime.now(),
    );

    await _databaseService.createNotification(notification);
    await _sendPushNotification(notification);
  }

  Future<void> sendAppointmentReminder({
    required String userId,
    required AppointmentModel appointment,
  }) async {
    final notification = NotificationModel(
      id: '',
      userId: userId,
      title: 'Appointment Reminder',
      body:
          'You have an appointment with Dr. ${appointment.doctorName} tomorrow at ${appointment.timeSlot}.',
      type: NotificationType.appointmentReminder,
      data: {'appointmentId': appointment.id},
      createdAt: DateTime.now(),
    );

    await _databaseService.createNotification(notification);
    await _sendPushNotification(notification);
  }

  Future<void> _sendPushNotification(NotificationModel notification) async {
    // This would typically send a push notification via FCM
    // For now, we'll just show a local notification
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'general_notifications',
          'General Notifications',
          channelDescription: 'General app notifications',
          importance: Importance.high,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _localNotifications.show(
      notification.id.hashCode,
      notification.title,
      notification.body,
      platformDetails,
      payload: notification.data?['appointmentId'],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'instant_notifications',
          'Instant Notifications',
          channelDescription: 'Instant notifications',
          importance: Importance.high,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }
}
