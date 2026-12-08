// Auth controller with Supabase integration
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_state.dart';
import '../../app/providers.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.ref) : super(const AuthState()) {
    _initAuthListener();
    _restoreSession();
  }

  final Ref ref;
  final _supabase = Supabase.instance.client;

  void _initAuthListener() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      final session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        _hydrateUser(session.user);
      } else if (event == AuthChangeEvent.signedOut) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          user: null,
        );
      } else if (event == AuthChangeEvent.tokenRefreshed && session != null) {
        _hydrateUser(session.user);
      }
    });
  }

  Future<void> _restoreSession() async {
    state = state.copyWith(status: AuthStatus.loading, isLoading: true);

    final session = _supabase.auth.currentSession;
    if (session != null) {
      await _hydrateUser(session.user);
    } else {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    }
  }

  Future<void> _hydrateUser(User user) async {
    try {
      // Fetch profile from database to get authoritative role and team_id
      final profileResponse = await _supabase
          .from('profiles')
          .select('full_name, role, team_id')
          .eq('id', user.id)
          .single();

      final authUser = AuthUser.fromSupabase(user, profileResponse);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: authUser,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      // Fallback to JWT metadata if profile fetch fails
      final fallbackUser = AuthUser(
        id: user.id,
        email: user.email ?? '',
        fullName: user.userMetadata?['full_name'] ?? 'User',
        role: user.userMetadata?['role'] ?? 'citizen',
        teamId: null,
      );
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: fallbackUser,
        isLoading: false,
        error: null,
      );
    }
  }

  Future<void> signInWithEmail(String email) async {
    state = state.copyWith(
        status: AuthStatus.loading, isLoading: true, error: null);

    try {
      await _supabase.auth.signInWithOtp(
        email: email,
        emailRedirectTo: 'io.supabase.flutter://login-callback/',
      );
      state = state.copyWith(
        status: AuthStatus.loading,
        isLoading: false,
        error: 'Check your email for the magic link',
      );
    } on AuthException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        error: 'An unexpected error occurred',
      );
    }
  }

  Future<void> signInWithOtp(String email, String otp) async {
    state = state.copyWith(
        status: AuthStatus.loading, isLoading: true, error: null);

    try {
      await _supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.email,
      );
      // _hydrateUser will be called via auth state listener
    } on AuthException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        isLoading: false,
        error: 'An unexpected error occurred',
      );
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);

    try {
      await _supabase.auth.signOut();
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        user: null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to sign out',
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}
