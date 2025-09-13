import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';
import '../services/database_service.dart';

final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService.instance,
);

final userNotificationsProvider =
    FutureProvider.family<List<NotificationModel>, String>((ref, userId) async {
      final databaseService = ref.watch(databaseServiceProvider);
      return await databaseService.getUserNotifications(userId);
    });

final userNotificationsStreamProvider =
    StreamProvider.family<List<NotificationModel>, String>((ref, userId) {
      final databaseService = ref.watch(databaseServiceProvider);
      return databaseService.getUserNotificationsStream(userId);
    });

final markNotificationAsReadProvider = FutureProvider.family<void, String>((
  ref,
  notificationId,
) async {
  final databaseService = ref.watch(databaseServiceProvider);
  await databaseService.markNotificationAsRead(notificationId);
});

final createNotificationProvider =
    FutureProvider.family<void, NotificationModel>((ref, notification) async {
      final databaseService = ref.watch(databaseServiceProvider);
      await databaseService.createNotification(notification);
    });
