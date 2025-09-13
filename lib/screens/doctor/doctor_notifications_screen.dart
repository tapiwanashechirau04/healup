import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';

class DoctorNotificationsScreen extends ConsumerStatefulWidget {
  final String userId;

  const DoctorNotificationsScreen({super.key, required this.userId});

  @override
  ConsumerState<DoctorNotificationsScreen> createState() =>
      _DoctorNotificationsScreenState();
}

class _DoctorNotificationsScreenState
    extends ConsumerState<DoctorNotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        actions: [
          Consumer(
            builder: (context, ref, child) {
              return TextButton(
                onPressed: () async {
                  // Mark all as read
                  final notifications = await ref.read(
                    userNotificationsProvider(widget.userId).future,
                  );
                  for (final notification in notifications) {
                    if (!notification.isRead) {
                      await ref.read(
                        markNotificationAsReadProvider(notification.id).future,
                      );
                    }
                  }
                },
                child: const Text('Mark All Read'),
              );
            },
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final notificationsAsync = ref.watch(
            userNotificationsStreamProvider(widget.userId),
          );

          return notificationsAsync.when(
            data: (notifications) {
              if (notifications.isEmpty) {
                return const EmptyStateWidget(
                  message: 'No notifications yet',
                  icon: Icons.notifications_none,
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _NotificationCard(
                    notification: notification,
                    onTap: () =>
                        _handleNotificationTap(context, ref, notification),
                  );
                },
              );
            },
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to load notifications',
              onRetry: () =>
                  ref.refresh(userNotificationsStreamProvider(widget.userId)),
            ),
          );
        },
      ),
    );
  }

  void _handleNotificationTap(
    BuildContext context,
    WidgetRef ref,
    NotificationModel notification,
  ) {
    // Mark as read if not already read
    if (!notification.isRead) {
      ref.read(markNotificationAsReadProvider(notification.id).future);
    }

    // Handle different notification types
    switch (notification.type) {
      case NotificationType.appointmentConfirmation:
      case NotificationType.appointmentCancellation:
      case NotificationType.appointmentReschedule:
      case NotificationType.appointmentReminder:
        // Navigate to appointments screen
        // This would typically be handled by the parent widget
        break;
      case NotificationType.general:
        // Show notification details
        _showNotificationDetails(context, notification);
        break;
    }
  }

  void _showNotificationDetails(
    BuildContext context,
    NotificationModel notification,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.title),
        content: Text(notification.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const _NotificationCard({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: notification.isRead
                ? null
                : Theme.of(context).colorScheme.primary.withOpacity(0.05),
          ),
          child: Row(
            children: [
              // Notification Icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getNotificationColor(context).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  _getNotificationIcon(),
                  color: _getNotificationColor(context),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),

              // Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: notification.isRead
                                      ? FontWeight.normal
                                      : FontWeight.bold,
                                ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          notification.typeDisplayName,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: _getNotificationColor(context),
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const Spacer(),
                        Text(
                          _formatTime(notification.createdAt),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getNotificationColor(BuildContext context) {
    switch (notification.type) {
      case NotificationType.appointmentConfirmation:
        return Colors.green;
      case NotificationType.appointmentReminder:
        return Colors.blue;
      case NotificationType.appointmentCancellation:
        return Colors.red;
      case NotificationType.appointmentReschedule:
        return Colors.orange;
      case NotificationType.general:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _getNotificationIcon() {
    switch (notification.type) {
      case NotificationType.appointmentConfirmation:
        return Icons.check_circle;
      case NotificationType.appointmentReminder:
        return Icons.schedule;
      case NotificationType.appointmentCancellation:
        return Icons.cancel;
      case NotificationType.appointmentReschedule:
        return Icons.schedule;
      case NotificationType.general:
        return Icons.notifications;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
