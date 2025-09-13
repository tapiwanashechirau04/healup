import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import '../../navigation/app_router.dart';

class PatientProfileScreen extends ConsumerStatefulWidget {
  final String userId;

  const PatientProfileScreen({super.key, required this.userId});

  @override
  ConsumerState<PatientProfileScreen> createState() =>
      _PatientProfileScreenState();
}

class _PatientProfileScreenState extends ConsumerState<PatientProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _medicalHistoryController = TextEditingController();
  final _allergiesController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = false;
  String? _selectedGender;
  DateTime? _selectedDateOfBirth;

  @override
  void initState() {
    super.initState();
    _loadPatientData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emergencyContactController.dispose();
    _medicalHistoryController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _loadPatientData() async {
    final patient = await ref.read(patientProvider(widget.userId).future);
    if (patient != null) {
      _nameController.text = patient.name;
      _phoneController.text = patient.phoneNumber ?? '';
      _addressController.text = patient.address ?? '';
      _emergencyContactController.text = patient.emergencyContact ?? '';
      _medicalHistoryController.text = patient.medicalHistory ?? '';
      _allergiesController.text = patient.allergies.join(', ');
      _selectedGender = patient.gender;
      _selectedDateOfBirth = patient.dateOfBirth;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final currentPatient = await ref.read(
        patientProvider(widget.userId).future,
      );
      if (currentPatient == null) return;

      final updatedPatient = currentPatient.copyWith(
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        address: _addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : null,
        emergencyContact: _emergencyContactController.text.trim().isNotEmpty
            ? _emergencyContactController.text.trim()
            : null,
        medicalHistory: _medicalHistoryController.text.trim().isNotEmpty
            ? _medicalHistoryController.text.trim()
            : null,
        allergies: _allergiesController.text.trim().isNotEmpty
            ? _allergiesController.text
                  .trim()
                  .split(',')
                  .map((e) => e.trim())
                  .toList()
            : [],
        gender: _selectedGender,
        dateOfBirth: _selectedDateOfBirth,
        updatedAt: DateTime.now(),
      );

      await ref.read(updatePatientProfileProvider(updatedPatient).future);

      setState(() {
        _isEditing = false;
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
          final patientAsync = ref.watch(patientProvider(widget.userId));

          return patientAsync.when(
            data: (patient) {
              if (patient == null) {
                return const CustomErrorWidget(message: 'Patient not found');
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
                                        patient.profileImageUrl != null
                                        ? NetworkImage(patient.profileImageUrl!)
                                        : null,
                                    child: patient.profileImageUrl == null
                                        ? Icon(
                                            Icons.person,
                                            size: 60,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    patient.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    patient.email,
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
                            const SizedBox(height: 16),

                            // Gender Selection
                            if (_isEditing) ...[
                              Text(
                                'Gender',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: RadioListTile<String>(
                                      title: const Text('Male'),
                                      value: 'Male',
                                      groupValue: _selectedGender,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedGender = value;
                                        });
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: RadioListTile<String>(
                                      title: const Text('Female'),
                                      value: 'Female',
                                      groupValue: _selectedGender,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedGender = value;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ] else if (_selectedGender != null) ...[
                              _InfoRow('Gender', _selectedGender!),
                              const SizedBox(height: 16),
                            ],

                            // Date of Birth
                            if (_isEditing) ...[
                              InkWell(
                                onTap: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate:
                                        _selectedDateOfBirth ?? DateTime(2000),
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime.now(),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _selectedDateOfBirth = picked;
                                    });
                                  }
                                },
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
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        _selectedDateOfBirth != null
                                            ? '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}'
                                            : 'Select Date of Birth',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color:
                                                  _selectedDateOfBirth != null
                                                  ? Colors.black
                                                  : Colors.grey[600],
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ] else if (_selectedDateOfBirth != null) ...[
                              _InfoRow(
                                'Date of Birth',
                                '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}',
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Contact Information
                            _SectionTitle('Contact Information'),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Address',
                              controller: _addressController,
                              enabled: _isEditing,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Emergency Contact',
                              controller: _emergencyContactController,
                              enabled: _isEditing,
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 32),

                            // Medical Information
                            _SectionTitle('Medical Information'),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Medical History',
                              controller: _medicalHistoryController,
                              enabled: _isEditing,
                              maxLines: 3,
                              hint:
                                  'Any previous medical conditions, surgeries, etc.',
                            ),
                            const SizedBox(height: 16),

                            CustomTextField(
                              label: 'Allergies',
                              controller: _allergiesController,
                              enabled: _isEditing,
                              hint: 'Separate multiple allergies with commas',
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
                                        _loadPatientData(); // Reset form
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
              onRetry: () => ref.refresh(patientProvider(widget.userId)),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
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
    );
  }
}
