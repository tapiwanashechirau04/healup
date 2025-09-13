import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/doctor_provider.dart';
import '../../models/doctor_model.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class DoctorAvailabilityScreen extends ConsumerStatefulWidget {
  final String userId;

  const DoctorAvailabilityScreen({super.key, required this.userId});

  @override
  ConsumerState<DoctorAvailabilityScreen> createState() =>
      _DoctorAvailabilityScreenState();
}

class _DoctorAvailabilityScreenState
    extends ConsumerState<DoctorAvailabilityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _specializationController = TextEditingController();
  final _bioController = TextEditingController();
  final _consultationDurationController = TextEditingController();
  final _consultationFeeController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = false;
  DoctorModel? _currentDoctor;

  final List<String> _availableDays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  final List<String> _timeSlots = [
    '09:00',
    '09:30',
    '10:00',
    '10:30',
    '11:00',
    '11:30',
    '12:00',
    '12:30',
    '13:00',
    '13:30',
    '14:00',
    '14:30',
    '15:00',
    '15:30',
    '16:00',
    '16:30',
    '17:00',
    '17:30',
    '18:00',
    '18:30',
    '19:00',
    '19:30',
    '20:00',
  ];

  @override
  void initState() {
    super.initState();
    _loadDoctorData();
  }

  @override
  void dispose() {
    _specializationController.dispose();
    _bioController.dispose();
    _consultationDurationController.dispose();
    _consultationFeeController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctorData() async {
    final doctor = await ref.read(doctorProvider(widget.userId).future);
    if (doctor != null) {
      setState(() {
        _currentDoctor = doctor;
        _specializationController.text = doctor.specialization;
        _bioController.text = doctor.bio ?? '';
        _consultationDurationController.text = doctor.consultationDuration
            .toString();
        _consultationFeeController.text = doctor.consultationFee.toString();
      });
    }
  }

  Future<void> _saveAvailability() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentDoctor == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedDoctor = _currentDoctor!.copyWith(
        specialization: _specializationController.text.trim(),
        bio: _bioController.text.trim().isNotEmpty
            ? _bioController.text.trim()
            : null,
        consultationDuration:
            int.tryParse(_consultationDurationController.text) ?? 30,
        consultationFee:
            double.tryParse(_consultationFeeController.text) ?? 0.0,
        updatedAt: DateTime.now(),
      );

      await ref.read(updateDoctorProfileProvider(updatedDoctor).future);

      setState(() {
        _isEditing = false;
        _currentDoctor = updatedDoctor;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Availability updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update availability: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability'),
        centerTitle: true,
        actions: [
          if (!_isEditing && _currentDoctor != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final doctorAsync = ref.watch(doctorProvider(widget.userId));

          return doctorAsync.when(
            data: (doctor) {
              if (doctor == null) {
                return const CustomErrorWidget(message: 'Doctor not found');
              }

              return _isLoading
                  ? const LoadingWidget(message: 'Saving...')
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Profile Information
                            _SectionTitle('Profile Information'),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Specialization',
                              controller: _specializationController,
                              enabled: _isEditing,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your specialization';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Bio',
                              controller: _bioController,
                              enabled: _isEditing,
                              maxLines: 3,
                              hint:
                                  'Tell patients about your experience and expertise',
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Consultation Duration (minutes)',
                                    controller: _consultationDurationController,
                                    enabled: _isEditing,
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter duration';
                                      }
                                      final duration = int.tryParse(value);
                                      if (duration == null || duration <= 0) {
                                        return 'Please enter a valid duration';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Consultation Fee (\$)',
                                    controller: _consultationFeeController,
                                    enabled: _isEditing,
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter fee';
                                      }
                                      final fee = double.tryParse(value);
                                      if (fee == null || fee < 0) {
                                        return 'Please enter a valid fee';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),

                            // Available Days
                            _SectionTitle('Available Days'),
                            const SizedBox(height: 16),
                            _buildAvailableDaysGrid(),
                            const SizedBox(height: 32),

                            // Time Slots
                            _SectionTitle('Available Time Slots'),
                            const SizedBox(height: 16),
                            _buildTimeSlotsGrid(),
                            const SizedBox(height: 32),

                            // Action Buttons
                            if (_isEditing) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        setState(() {
                                          _isEditing = false;
                                        });
                                        _loadDoctorData(); // Reset form
                                      },
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: CustomButton(
                                      text: 'Save',
                                      onPressed: _saveAvailability,
                                      isLoading: _isLoading,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
            },
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to load doctor data',
              onRetry: () => ref.refresh(doctorProvider(widget.userId)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvailableDaysGrid() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _availableDays.map((day) {
        final isSelected = _currentDoctor?.availableDays.contains(day) ?? false;
        return FilterChip(
          label: Text(day.toUpperCase()),
          selected: isSelected,
          onSelected: _isEditing
              ? (selected) {
                  setState(() {
                    if (_currentDoctor != null) {
                      final updatedDays = List<String>.from(
                        _currentDoctor!.availableDays,
                      );
                      if (selected) {
                        updatedDays.add(day);
                      } else {
                        updatedDays.remove(day);
                      }
                      _currentDoctor = _currentDoctor!.copyWith(
                        availableDays: updatedDays,
                      );
                    }
                  });
                }
              : null,
        );
      }).toList(),
    );
  }

  Widget _buildTimeSlotsGrid() {
    return Column(
      children: _availableDays.map((day) {
        final isDaySelected =
            _currentDoctor?.availableDays.contains(day) ?? false;
        final dayTimeSlots = _currentDoctor?.availability[day] ?? [];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.toUpperCase(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDaySelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                if (isDaySelected)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _timeSlots.map((timeSlot) {
                      final isSelected = dayTimeSlots.contains(timeSlot);
                      return FilterChip(
                        label: Text(timeSlot),
                        selected: isSelected,
                        onSelected: _isEditing
                            ? (selected) {
                                setState(() {
                                  if (_currentDoctor != null) {
                                    final updatedAvailability =
                                        Map<String, List<String>>.from(
                                          _currentDoctor!.availability,
                                        );
                                    if (selected) {
                                      updatedAvailability[day] = [
                                        ...(updatedAvailability[day] ?? []),
                                        timeSlot,
                                      ];
                                    } else {
                                      updatedAvailability[day] =
                                          (updatedAvailability[day] ?? [])
                                              .where((slot) => slot != timeSlot)
                                              .toList();
                                    }
                                    _currentDoctor = _currentDoctor!.copyWith(
                                      availability: updatedAvailability,
                                    );
                                  }
                                });
                              }
                            : null,
                      );
                    }).toList(),
                  )
                else
                  Text(
                    'Select this day to set time slots',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}


