import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_bootstrap.dart';

class VentvoAuthOutcome {
  const VentvoAuthOutcome({
    required this.authenticated,
    this.requiresEmailVerification = false,
    this.errorMessage,
  });

  final bool authenticated;
  final bool requiresEmailVerification;
  final String? errorMessage;
}

class VentvoAuthService {
  VentvoAuthService({SupabaseClient? client}) : _overrideClient = client;

  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get isBackendEnabled => _client != null;

  String? get currentAccountId => _client?.auth.currentUser?.id;

  bool get isSignedIn => _client?.auth.currentSession != null;

  Future<VentvoAuthOutcome> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      // Local prototype fallback when Supabase credentials are not supplied.
      return const VentvoAuthOutcome(authenticated: true);
    }

    try {
      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      if (response.session != null) {
        return const VentvoAuthOutcome(authenticated: true);
      }
      return const VentvoAuthOutcome(
        authenticated: false,
        requiresEmailVerification: true,
      );
    } on AuthException catch (error) {
      return VentvoAuthOutcome(
        authenticated: false,
        errorMessage: error.message,
      );
    } catch (_) {
      return const VentvoAuthOutcome(
        authenticated: false,
        errorMessage: 'Could not create your account right now.',
      );
    }
  }

  Future<VentvoAuthOutcome> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      return const VentvoAuthOutcome(
        authenticated: false,
        errorMessage: 'Backend sign-in requires Supabase configuration.',
      );
    }

    try {
      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return VentvoAuthOutcome(
        authenticated: response.session != null,
        errorMessage:
            response.session == null ? 'Unable to start a session.' : null,
      );
    } on AuthException catch (error) {
      return VentvoAuthOutcome(
        authenticated: false,
        errorMessage: error.message,
      );
    } catch (_) {
      return const VentvoAuthOutcome(
        authenticated: false,
        errorMessage: 'Could not sign in right now.',
      );
    }
  }

  Future<String?> sendPasswordReset(String email) async {
    final client = _client;
    if (client == null) {
      return 'Password reset requires Supabase configuration.';
    }

    try {
      await client.auth.resetPasswordForEmail(email.trim());
      return null;
    } on AuthException catch (error) {
      return error.message;
    } catch (_) {
      return 'Could not send reset instructions right now.';
    }
  }

  Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    await client.auth.signOut();
  }
}

final ventvoAuthServiceProvider = Provider<VentvoAuthService>((ref) {
  return VentvoAuthService();
});