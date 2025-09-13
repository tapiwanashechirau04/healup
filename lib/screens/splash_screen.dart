import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../navigation/app_router.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';
import '../services/data_seeding_service.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize Firebase
      await FirebaseService.instance.initialize();

      // Initialize notifications
      await NotificationService.instance.initialize();

      // Seed dummy data
      await DataSeedingService.instance.seedDummyData();

      // Wait a bit for splash effect
      await Future.delayed(const Duration(seconds: 2));

      // Check authentication state
      final authState = ref.read(authStateProvider);
      authState.when(
        data: (user) {
          if (user != null) {
            // User is logged in, navigate to appropriate home
            _navigateToHome();
          } else {
            // User is not logged in, navigate to login
            Navigator.of(context).pushReplacementNamed(AppRouter.login);
          }
        },
        loading: () {
          // Still loading, stay on splash
        },
        error: (error, stack) {
          // Error occurred, navigate to login
          Navigator.of(context).pushReplacementNamed(AppRouter.login);
        },
      );
    } catch (e) {
      print('Error initializing app: $e');
      Navigator.of(context).pushReplacementNamed(AppRouter.login);
    }
  }

  Future<void> _navigateToHome() async {
    try {
      final currentUser = await ref.read(currentUserProvider.future);
      if (currentUser != null) {
        if (currentUser.role.toString().contains('doctor')) {
          Navigator.of(context).pushReplacementNamed(AppRouter.doctorHome);
        } else {
          Navigator.of(context).pushReplacementNamed(AppRouter.patientHome);
        }
      } else {
        Navigator.of(context).pushReplacementNamed(AppRouter.login);
      }
    } catch (e) {
      Navigator.of(context).pushReplacementNamed(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.medical_services,
                size: 60,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 32),
            // App Name
            Text(
              'HealUp',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your Health, Our Priority',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 48),
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
