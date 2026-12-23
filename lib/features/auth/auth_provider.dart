import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/network/supabase_client.dart';

enum AuthStatus { initialSession, signedIn, signedOut, userUpdated }

class AuthState {
  const AuthState({required this.status, this.session, this.error});

  final AuthStatus status;
  final Session? session;
  final String? error;

  bool get isAuthenticated => session != null;
  bool get isLoading => status == AuthStatus.initialSession;
}

/// Authentication state provider bridging Supabase Auth to Riverpod.
class AuthStateProvider extends Notifier<AuthState> {
  @override
  AuthState build() {
    final subscription = SupabaseBootstrap.client.auth.onAuthStateChange.listen(
      (event) {
        final status = switch (event.event) {
          AuthChangeEvent.signedIn => AuthStatus.signedIn,
          AuthChangeEvent.signedOut => AuthStatus.signedOut,
          AuthChangeEvent.userUpdated => AuthStatus.userUpdated,
          _ => AuthStatus.initialSession,
        };
        state = AuthState(status: status, session: event.session);
      },
    );
    ref.onDispose(subscription.cancel);
    return AuthState(
      status: AuthStatus.initialSession,
      session: SupabaseBootstrap.client.auth.currentSession,
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthState(status: AuthStatus.initialSession);
    try {
      await SupabaseBootstrap.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      state = AuthState(
        status: AuthStatus.signedIn,
        session: SupabaseBootstrap.client.auth.currentSession,
      );
    } catch (error) {
      state = AuthState(status: AuthStatus.signedOut, error: error.toString());
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AuthState(status: AuthStatus.initialSession);
    try {
      await SupabaseBootstrap.client.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
      );
      state = AuthState(
        status: AuthStatus.signedIn,
        session: SupabaseBootstrap.client.auth.currentSession,
      );
    } catch (error) {
      state = AuthState(status: AuthStatus.signedOut, error: error.toString());
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AuthState(status: AuthStatus.initialSession);
    try {
      await SupabaseBootstrap.client.auth.signInWithOAuth(
        OAuthProvider.google,
        scopes: 'profile email',
      );
      state = AuthState(
        status: AuthStatus.signedIn,
        session: SupabaseBootstrap.client.auth.currentSession,
      );
    } catch (error) {
      state = AuthState(status: AuthStatus.signedOut, error: error.toString());
    }
  }

  Future<void> signOut() async {
    await SupabaseBootstrap.client.auth.signOut();
    state = const AuthState(status: AuthStatus.signedOut);
  }
}

final authProvider = NotifierProvider<AuthStateProvider, AuthState>(
  AuthStateProvider.new,
);
