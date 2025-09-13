import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/doctor_model.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';
import '../../services/notification_service.dart';

class BookAppointmentScreen extends ConsumerStatefulWidget {
  final DoctorModel doctor;

  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  ConsumerState<BookAppointmentScreen> createState() =>
      _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends ConsumerState<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedTimeSlot;
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlot = null; // Reset time slot when date changes
      });
    }
  }

  List<String> _getAvailableTimeSlots() {
    if (_selectedDate == null) return [];

    final dayName = DateFormat('EEEE').format(_selectedDate!).toLowerCase();
    return widget.doctor.getAvailableTimeSlots(dayName);
  }

  Future<void> _bookAppointment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      _showErrorSnackBar('Please select a date');
      return;
    }
    if (_selectedTimeSlot == null) {
      _showErrorSnackBar('Please select a time slot');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Get current user
      final currentUser = await ref.read(currentUserProvider.future);
      if (currentUser == null) {
        _showErrorSnackBar('Please sign in to book an appointment');
        return;
      }

      // Create appointment
      final appointment = AppointmentModel(
        id: '', // Will be set by Firestore
        patientId: currentUser.id,
        doctorId: widget.doctor.id,
        patientName: currentUser.name,
        doctorName: widget.doctor.name,
        doctorSpecialization: widget.doctor.specialization,
        appointmentDate: _selectedDate!,
        timeSlot: _selectedTimeSlot!,
        reason: _reasonController.text.trim(),
        consultationFee: widget.doctor.consultationFee,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save appointment
      final appointmentId = await ref.read(
        createAppointmentProvider(appointment).future,
      );

      // Schedule reminder
      await NotificationService.instance.scheduleAppointmentReminder(
        appointment: appointment.copyWith(id: appointmentId),
        minutesBefore: 60, // 1 hour before
      );

      if (mounted) {
        Navigator.of(context).pop();
        _showSuccessSnackBar('Appointment booked successfully!');
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Failed to book appointment: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment'), centerTitle: true),
      body: _isLoading
          ? const LoadingWidget(message: 'Booking appointment...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Doctor Info Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.1),
                              backgroundImage:
                                  widget.doctor.profileImageUrl != null
                                  ? NetworkImage(widget.doctor.profileImageUrl!)
                                  : null,
                              child: widget.doctor.profileImageUrl == null
                                  ? Icon(
                                      Icons.person,
                                      size: 30,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dr. ${widget.doctor.name}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    widget.doctor.specialization,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                  ),
                                  Text(
                                    'Fee: \$${widget.doctor.consultationFee.toStringAsFixed(2)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Date Selection
                    Text(
                      'Select Date',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _selectDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedDate != null
                                  ? DateFormat(
                                      'EEEE, MMMM d, y',
                                    ).format(_selectedDate!)
                                  : 'Tap to select date',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: _selectedDate != null
                                        ? Colors.black
                                        : Colors.grey[600],
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Time Slot Selection
                    if (_selectedDate != null) ...[
                      Text(
                        'Select Time Slot',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildTimeSlotsGrid(),
                      const SizedBox(height: 24),
                    ],

                    // Reason Field
                    CustomTextField(
                      label: 'Reason for Visit',
                      hint:
                          'Briefly describe your symptoms or reason for the appointment',
                      controller: _reasonController,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please provide a reason for the visit';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Book Appointment Button
                    CustomButton(
                      text: 'Book Appointment',
                      onPressed: _bookAppointment,
                      isFullWidth: true,
                      icon: Icons.calendar_today,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTimeSlotsGrid() {
    final availableSlots = _getAvailableTimeSlots();

    if (availableSlots.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Text(
          'No available time slots for this date',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: availableSlots.map((slot) {
        final isSelected = slot == _selectedTimeSlot;
        return InkWell(
          onTap: () {
            setState(() {
              _selectedTimeSlot = slot;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[300]!,
              ),
            ),
            child: Text(
              slot,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
