import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import 'doctor_appointments_screen.dart';
import 'doctor_profile_screen.dart';
import 'doctor_notifications_screen.dart';
import 'doctor_availability_screen.dart';

class DoctorHomeScreen extends ConsumerStatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  ConsumerState<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends ConsumerState<DoctorHomeScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final currentUser = ref.watch(currentUserProvider);

        return currentUser.when(
          data: (user) {
            if (user == null) {
              return const Scaffold(
                body: Center(child: Text('Please sign in to continue')),
              );
            }

            return Scaffold(
              body: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                children: [
                  _HomeTab(userId: user.id),
                  DoctorAppointmentsScreen(userId: user.id),
                  DoctorAvailabilityScreen(userId: user.id),
                  DoctorNotificationsScreen(userId: user.id),
                  DoctorProfileScreen(userId: user.id),
                ],
              ),
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: _onTabTapped,
                type: BottomNavigationBarType.fixed,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.calendar_today),
                    label: 'Appointments',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.schedule),
                    label: 'Availability',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.notifications),
                    label: 'Notifications',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              ),
            );
          },
          loading: () =>
              const Scaffold(body: LoadingWidget(message: 'Loading...')),
          error: (error, stack) => Scaffold(
            body: CustomErrorWidget(
              message: 'Failed to load user data',
              onRetry: () => ref.refresh(currentUserProvider),
            ),
          ),
        );
      },
    );
  }
}

class _HomeTab extends ConsumerWidget {
  final String userId;

  const _HomeTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingAppointments = ref.watch(
      doctorAppointmentsStreamProvider(userId),
    );
    final notifications = ref.watch(userNotificationsStreamProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final unreadCount = notifications.when(
                data: (notifications) =>
                    notifications.where((n) => !n.isRead).length,
                loading: () => 0,
                error: (_, __) => 0,
              );

              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      // Navigate to notifications tab
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$unreadCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withOpacity(0.8),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, Dr. ${userId}', // This would be the actual doctor name
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage your appointments and patients efficiently.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Quick Stats
            Text(
              'Today\'s Overview',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            upcomingAppointments.when(
              data: (appointments) {
                final today = DateTime.now();
                final todayAppointments = appointments.where((apt) {
                  return apt.appointmentDate.year == today.year &&
                      apt.appointmentDate.month == today.month &&
                      apt.appointmentDate.day == today.day;
                }).toList();

                final pendingAppointments = appointments
                    .where((apt) => apt.status.toString().contains('pending'))
                    .length;
                final confirmedAppointments = appointments
                    .where((apt) => apt.status.toString().contains('confirmed'))
                    .length;

                return Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Today\'s Appointments',
                        value: '${todayAppointments.length}',
                        icon: Icons.calendar_today,
                        color: const Color(0xFF2196F3),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StatCard(
                        title: 'Pending',
                        value: '$pendingAppointments',
                        icon: Icons.pending,
                        color: const Color(0xFFFF9800),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StatCard(
                        title: 'Confirmed',
                        value: '$confirmedAppointments',
                        icon: Icons.check_circle,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Card(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: LoadingWidget(),
                ),
              ),
              error: (error, stack) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: CustomErrorWidget(
                    message: 'Failed to load appointments',
                    onRetry: () =>
                        ref.refresh(doctorAppointmentsStreamProvider(userId)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    title: 'View Appointments',
                    subtitle: 'Manage bookings',
                    icon: Icons.calendar_today,
                    color: const Color(0xFF2196F3),
                    onTap: () {
                      // Navigate to appointments tab
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _QuickActionCard(
                    title: 'Set Availability',
                    subtitle: 'Update schedule',
                    icon: Icons.schedule,
                    color: const Color(0xFF4CAF50),
                    onTap: () {
                      // Navigate to availability tab
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    title: 'Notifications',
                    subtitle: 'View alerts',
                    icon: Icons.notifications,
                    color: const Color(0xFFFF9800),
                    onTap: () {
                      // Navigate to notifications tab
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _QuickActionCard(
                    title: 'Profile',
                    subtitle: 'Edit details',
                    icon: Icons.person,
                    color: const Color(0xFF9C27B0),
                    onTap: () {
                      // Navigate to profile tab
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Appointments
            Text(
              'Recent Appointments',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            upcomingAppointments.when(
              data: (appointments) {
                final recentAppointments = appointments.take(3).toList();

                if (recentAppointments.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(child: Text('No appointments yet')),
                    ),
                  );
                }

                return Column(
                  children: recentAppointments
                      .map(
                        (appointment) => Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(appointment.patientName),
                            subtitle: Text(
                              appointment.reason ?? 'No reason provided',
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${appointment.appointmentDate.day}/${appointment.appointmentDate.month}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(appointment.timeSlot),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const Card(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: LoadingWidget(),
                ),
              ),
              error: (error, stack) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: CustomErrorWidget(
                    message: 'Failed to load appointments',
                    onRetry: () =>
                        ref.refresh(doctorAppointmentsStreamProvider(userId)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


