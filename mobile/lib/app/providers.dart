// Riverpod providers for dependency injection
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dio/dio.dart';

import 'core/network/api_client.dart';
import 'features/auth/auth_controller.dart';

// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Dio API client provider
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient.instance;
});

// Auth controller provider
final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref);
});

// Router provider (initialized after auth)
final routerProvider = Provider<GoRouter>((ref) {
  // This will be overridden in main.dart after AuthController is created
  throw UnimplementedError('Router must be initialized in main.dart');
});

// Current user role provider (derived from auth state)
final currentUserRoleProvider = Provider<String?>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user?.role;
});

// Current user team ID provider (for crew)
final currentUserTeamIdProvider = Provider<String?>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.user?.teamId;
});

// Authentication status provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.isAuthenticated;
});

// Loading state provider
final isLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.isLoading;
});

// Error message provider
final authErrorProvider = Provider<String?>((ref) {
  final authState = ref.watch(authControllerProvider);
  return authState.error;
});
