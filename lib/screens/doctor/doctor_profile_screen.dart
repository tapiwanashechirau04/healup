import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../models/doctor_model.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../navigation/app_router.dart';

class DoctorProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const DoctorProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<DoctorProfileScreen> createState() =>
      _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends ConsumerState<DoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _specializationController = TextEditingController();
  final _bioController = TextEditingController();
  final _consultationDurationController = TextEditingController();
  final _consultationFeeController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = false;
  DoctorModel? _currentDoctor;

  @override
  void initState() {
    super.initState();
    _loadDoctorData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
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
        _nameController.text = doctor.name;
        _phoneController.text = doctor.phoneNumber ?? '';
        _specializationController.text = doctor.specialization;
        _bioController.text = doctor.bio ?? '';
        _consultationDurationController.text = doctor.consultationDuration
            .toString();
        _consultationFeeController.text = doctor.consultationFee.toString();
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentDoctor == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedDoctor = _currentDoctor!.copyWith(
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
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
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: ${e.toString()}'),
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

  Future<void> _signOut() async {
    try {
      await ref.read(authServiceProvider).signOut();
      if (mounted) {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRouter.login, (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to sign out: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          if (!_isEditing)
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
                            // Profile Header
                            Center(
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 60,
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary.withOpacity(0.1),
                                    backgroundImage:
                                        doctor.profileImageUrl != null
                                        ? NetworkImage(doctor.profileImageUrl!)
                                        : null,
                                    child: doctor.profileImageUrl == null
                                        ? Icon(
                                            Icons.medical_services,
                                            size: 60,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Dr. ${doctor.name}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    doctor.email,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Personal Information
                            _SectionTitle('Personal Information'),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Full Name',
                              controller: _nameController,
                              enabled: _isEditing,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              enabled: _isEditing,
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 32),

                            // Professional Information
                            _SectionTitle('Professional Information'),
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

                            // Statistics
                            _SectionTitle('Statistics'),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _StatCard(
                                    title: 'Rating',
                                    value: doctor.rating.toStringAsFixed(1),
                                    icon: Icons.star,
                                    color: Colors.amber,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _StatCard(
                                    title: 'Reviews',
                                    value: '${doctor.totalReviews}',
                                    icon: Icons.reviews,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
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
                                      onPressed: _saveProfile,
                                      isLoading: _isLoading,
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              CustomButton(
                                text: 'Sign Out',
                                onPressed: _signOut,
                                type: ButtonType.outline,
                                isFullWidth: true,
                                icon: Icons.logout,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
            },
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to load profile',
              onRetry: () => ref.refresh(doctorProvider(widget.userId)),
            ),
          );
        },
      ),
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


