import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/doctor_provider.dart';
import '../../models/doctor_model.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/error_widget.dart';
import 'doctor_detail_screen.dart';
import 'book_appointment_screen.dart';

class DoctorListScreen extends ConsumerStatefulWidget {
  const DoctorListScreen({super.key});

  @override
  ConsumerState<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends ConsumerState<DoctorListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedSpecialization = 'All';

  final List<String> _specializations = [
    'All',
    'Cardiology',
    'Dermatology',
    'Neurology',
    'Orthopedics',
    'Pediatrics',
    'Psychiatry',
    'General Medicine',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find Doctors'), centerTitle: true),
      body: Column(
        children: [
          // Search and Filter Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search doctors by name...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Specialization Filter
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _specializations.length,
                    itemBuilder: (context, index) {
                      final specialization = _specializations[index];
                      final isSelected =
                          specialization == _selectedSpecialization;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: FilterChip(
                          label: Text(specialization),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedSpecialization = specialization;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Doctors List
          Expanded(child: _buildDoctorsList()),
        ],
      ),
    );
  }

  Widget _buildDoctorsList() {
    if (_searchQuery.isNotEmpty) {
      return Consumer(
        builder: (context, ref, child) {
          final searchResults = ref.watch(searchDoctorsProvider(_searchQuery));

          return searchResults.when(
            data: (doctors) => _buildDoctorsGrid(doctors),
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to search doctors',
              onRetry: () => ref.refresh(searchDoctorsProvider(_searchQuery)),
            ),
          );
        },
      );
    } else if (_selectedSpecialization != 'All') {
      return Consumer(
        builder: (context, ref, child) {
          final doctorsBySpecialization = ref.watch(
            doctorsBySpecializationProvider(_selectedSpecialization),
          );

          return doctorsBySpecialization.when(
            data: (doctors) => _buildDoctorsGrid(doctors),
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to load doctors',
              onRetry: () => ref.refresh(
                doctorsBySpecializationProvider(_selectedSpecialization),
              ),
            ),
          );
        },
      );
    } else {
      return Consumer(
        builder: (context, ref, child) {
          final allDoctors = ref.watch(doctorsProvider);

          return allDoctors.when(
            data: (doctors) => _buildDoctorsGrid(doctors),
            loading: () => const LoadingWidget(),
            error: (error, stack) => CustomErrorWidget(
              message: 'Failed to load doctors',
              onRetry: () => ref.refresh(doctorsProvider),
            ),
          );
        },
      );
    }
  }

  Widget _buildDoctorsGrid(List<DoctorModel> doctors) {
    if (doctors.isEmpty) {
      return EmptyStateWidget(
        message: _searchQuery.isNotEmpty
            ? 'No doctors found for "$_searchQuery"'
            : 'No doctors available',
        icon: Icons.search_off,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemCount: doctors.length,
      itemBuilder: (context, index) {
        final doctor = doctors[index];
        return _DoctorCard(
          doctor: doctor,
          onTap: () => _navigateToDoctorDetail(doctor),
          onBookAppointment: () => _navigateToBookAppointment(doctor),
        );
      },
    );
  }

  void _navigateToDoctorDetail(DoctorModel doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DoctorDetailScreen(doctor: doctor),
      ),
    );
  }

  void _navigateToBookAppointment(DoctorModel doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BookAppointmentScreen(doctor: doctor),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onTap;
  final VoidCallback onBookAppointment;

  const _DoctorCard({
    required this.doctor,
    required this.onTap,
    required this.onBookAppointment,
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
                  // Doctor Avatar
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.1),
                    backgroundImage: doctor.profileImageUrl != null
                        ? NetworkImage(doctor.profileImageUrl!)
                        : null,
                    child: doctor.profileImageUrl == null
                        ? Icon(
                            Icons.person,
                            size: 30,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),

                  // Doctor Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${doctor.name}',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialization,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${doctor.rating.toStringAsFixed(1)} (${doctor.totalReviews} reviews)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (doctor.bio != null && doctor.bio!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  doctor.bio!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onTap,
                      child: const Text('View Profile'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onBookAppointment,
                      child: const Text('Book Appointment'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
