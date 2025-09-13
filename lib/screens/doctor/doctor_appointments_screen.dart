import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../services/notification_service.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';

class DoctorAppointmentsScreen extends ConsumerStatefulWidget {
  final String userId;

  const DoctorAppointmentsScreen({super.key, required this.userId});

  @override
  ConsumerState<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState
    extends ConsumerState<DoctorAppointmentsScreen> {
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Pending',
    'Confirmed',
    'Today',
    'Upcoming',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => _filters.map((filter) {
              return PopupMenuItem<String>(
                value: filter,
                child: Row(
                  children: [
                    Icon(
                      _getFilterIcon(filter),
                      color: _selectedFilter == filter
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(filter),
                    if (_selectedFilter == filter) const SizedBox(width: 8),
                    if (_selectedFilter == filter)
                      Icon(
                        Icons.check,
                        color: Theme.of(context).colorScheme.primary,
                        size: 16,
                      ),
                  ],
                ),
              );
            }).toList(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_selectedFilter),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final appointmentsAsync = ref.watch(
            doctorAppointmentsStreamProvider(widget.userId),
          );

          return appointmentsAsync.when(
            data: (appointments) {
              final filteredAppointments = _filterAppointments(appointments);

              if (filteredAppointments.isEmpty) {
                return EmptyStateWidget(
                  message: _getEmptyMessage(),
                  icon: _getEmptyIcon(),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: filteredAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = filteredAppointments[index];
                  return _AppointmentCard(
                    appointment: appointment,
                    onAccept: () => _handleAppointmentAction(
                      ref,
                      appointment,
                      AppointmentStatus.confirmed,
                    ),
                    onReject: () => _handleAppointmentAction(
                      ref,
                      appointment,
                      AppointmentStatus.cancelled,
                    ),
                    onTap: () => _showAppointmentDetails(context, appointment),
                  );
                },
              );
            },
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to load appointments',
              onRetry: () =>
                  ref.refresh(doctorAppointmentsStreamProvider(widget.userId)),
            ),
          );
        },
      ),
    );
  }

  List<AppointmentModel> _filterAppointments(
    List<AppointmentModel> appointments,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_selectedFilter) {
      case 'Pending':
        return appointments
            .where((apt) => apt.status == AppointmentStatus.pending)
            .toList();
      case 'Confirmed':
        return appointments
            .where((apt) => apt.status == AppointmentStatus.confirmed)
            .toList();
      case 'Today':
        return appointments.where((apt) {
          final aptDate = DateTime(
            apt.appointmentDate.year,
            apt.appointmentDate.month,
            apt.appointmentDate.day,
          );
          return aptDate.isAtSameMomentAs(today);
        }).toList();
      case 'Upcoming':
        return appointments.where((apt) => apt.isUpcoming).toList();
      default:
        return appointments;
    }
  }

  String _getEmptyMessage() {
    switch (_selectedFilter) {
      case 'Pending':
        return 'No pending appointments';
      case 'Confirmed':
        return 'No confirmed appointments';
      case 'Today':
        return 'No appointments today';
      case 'Upcoming':
        return 'No upcoming appointments';
      default:
        return 'No appointments found';
    }
  }

  IconData _getEmptyIcon() {
    switch (_selectedFilter) {
      case 'Pending':
        return Icons.pending;
      case 'Confirmed':
        return Icons.check_circle;
      case 'Today':
        return Icons.today;
      case 'Upcoming':
        return Icons.schedule;
      default:
        return Icons.calendar_today;
    }
  }

  IconData _getFilterIcon(String filter) {
    switch (filter) {
      case 'Pending':
        return Icons.pending;
      case 'Confirmed':
        return Icons.check_circle;
      case 'Today':
        return Icons.today;
      case 'Upcoming':
        return Icons.schedule;
      default:
        return Icons.list;
    }
  }

  Future<void> _handleAppointmentAction(
    WidgetRef ref,
    AppointmentModel appointment,
    AppointmentStatus status,
  ) async {
    try {
      await ref.read(
        updateAppointmentStatusProvider(
          UpdateAppointmentStatusParams(
            appointmentId: appointment.id,
            status: status,
          ),
        ).future,
      );

      // Send notification to patient
      if (status == AppointmentStatus.confirmed) {
        await NotificationService.instance.sendAppointmentConfirmation(
          userId: appointment.patientId,
          appointment: appointment.copyWith(status: status),
        );
      } else if (status == AppointmentStatus.cancelled) {
        await NotificationService.instance.sendAppointmentCancellation(
          userId: appointment.patientId,
          appointment: appointment.copyWith(status: status),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Appointment ${status.toString().split('.').last.toLowerCase()} successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update appointment: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAppointmentDetails(
    BuildContext context,
    AppointmentModel appointment,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appointment Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow('Patient', appointment.patientName),
              _DetailRow(
                'Date',
                DateFormat(
                  'EEEE, MMMM d, y',
                ).format(appointment.appointmentDate),
              ),
              _DetailRow('Time', appointment.timeSlot),
              _DetailRow('Status', appointment.statusDisplayName),
              if (appointment.reason != null)
                _DetailRow('Reason', appointment.reason!),
              if (appointment.notes != null)
                _DetailRow('Notes', appointment.notes!),
              _DetailRow(
                'Fee',
                '\$${appointment.consultationFee.toStringAsFixed(2)}',
              ),
            ],
          ),
        ),
        actions: [
          if (appointment.status == AppointmentStatus.pending) ...[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleAppointmentAction(
                  ref,
                  appointment,
                  AppointmentStatus.cancelled,
                );
              },
              child: const Text('Reject'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleAppointmentAction(
                  ref,
                  appointment,
                  AppointmentStatus.confirmed,
                );
              },
              child: const Text('Accept'),
            ),
          ] else
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onTap;

  const _AppointmentCard({
    required this.appointment,
    required this.onAccept,
    required this.onReject,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getStatusColor(context),
                    child: Icon(_getStatusIcon(), color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.patientName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          appointment.reason ?? 'No reason provided',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(status: appointment.status),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat(
                      'EEEE, MMMM d, y',
                    ).format(appointment.appointmentDate),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    appointment.timeSlot,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              if (appointment.status == AppointmentStatus.pending) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onReject,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onAccept,
                        child: const Text('Accept'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(BuildContext context) {
    switch (appointment.status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return Colors.green;
      case AppointmentStatus.cancelled:
        return Colors.red;
      case AppointmentStatus.completed:
        return Colors.blue;
      case AppointmentStatus.rescheduled:
        return Colors.purple;
    }
  }

  IconData _getStatusIcon() {
    switch (appointment.status) {
      case AppointmentStatus.pending:
        return Icons.pending;
      case AppointmentStatus.confirmed:
        return Icons.check;
      case AppointmentStatus.cancelled:
        return Icons.cancel;
      case AppointmentStatus.completed:
        return Icons.done_all;
      case AppointmentStatus.rescheduled:
        return Icons.schedule;
    }
  }
}

class _StatusChip extends StatelessWidget {
  final AppointmentStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(context).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor(context)),
      ),
      child: Text(
        _getStatusText(),
        style: TextStyle(
          color: _getStatusColor(context),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor(BuildContext context) {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return Colors.green;
      case AppointmentStatus.cancelled:
        return Colors.red;
      case AppointmentStatus.completed:
        return Colors.blue;
      case AppointmentStatus.rescheduled:
        return Colors.purple;
    }
  }

  String _getStatusText() {
    switch (status) {
      case AppointmentStatus.pending:
        return 'PENDING';
      case AppointmentStatus.confirmed:
        return 'CONFIRMED';
      case AppointmentStatus.cancelled:
        return 'CANCELLED';
      case AppointmentStatus.completed:
        return 'COMPLETED';
      case AppointmentStatus.rescheduled:
        return 'RESCHEDULED';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
