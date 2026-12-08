// Auth state and user model
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUser {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? teamId;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.teamId,
  });

  factory AuthUser.fromSupabase(User user, Map<String, dynamic> profile) {
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName:
          profile['full_name'] ?? user.userMetadata?['full_name'] ?? 'User',
      role: profile['role'] ?? user.userMetadata?['role'] ?? 'citizen',
      teamId: profile['team_id'],
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isSupervisor => role == 'supervisor';
  bool get isCrew => role == 'crew';
  bool get isPlanner => role == 'planner';
  bool get isCitizen => role == 'citizen';

  bool get canVerifyReports => isAdmin;
  bool get canAssignTeams => isAdmin || isSupervisor;
  bool get canViewAnalytics => isAdmin || isSupervisor || isPlanner;
  bool get canUpdateAssignments => isAdmin || isSupervisor || isCrew;
}

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthState {
  final AuthStatus status;
  final AuthUser? user;
  final String? error;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
    this.isLoading = false,
  });

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error ?? this.error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
