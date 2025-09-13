import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService.instance,
);

final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentUserModel();
});

final signUpProvider = FutureProvider.family<UserModel?, SignUpParams>((
  ref,
  params,
) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.signUp(
    email: params.email,
    password: params.password,
    name: params.name,
    role: params.role,
    phoneNumber: params.phoneNumber,
  );
});

final signInProvider = FutureProvider.family<UserModel?, SignInParams>((
  ref,
  params,
) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.signIn(
    email: params.email,
    password: params.password,
  );
});

class SignUpParams {
  final String email;
  final String password;
  final String name;
  final UserRole role;
  final String? phoneNumber;

  SignUpParams({
    required this.email,
    required this.password,
    required this.name,
    required this.role,
    this.phoneNumber,
  });
}

class SignInParams {
  final String email;
  final String password;

  SignInParams({required this.email, required this.password});
}
