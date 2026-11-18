import 'package:flutter_test/flutter_test.dart';
import 'package:ventvo/core/backend/supabase_bootstrap.dart';
import 'package:ventvo/core/backend/supabase_config.dart';
import 'package:ventvo/core/backend/ventvo_auth_service.dart';
import 'package:ventvo/features/ventvo_voice/services/supabase_voice_repository.dart';

void main() {
  test('SupabaseConfig defaults to unconfigured when dart-defines are omitted', () {
    expect(SupabaseConfig.isConfigured, isFalse);
    expect(SupabaseBootstrap.isReady, isFalse);
    expect(SupabaseBootstrap.clientOrNull, isNull);
  });

  test('VentvoAuthService preserves local sign-up fallback without backend', () async {
    final auth = VentvoAuthService();
    expect(auth.isBackendEnabled, isFalse);
    expect(auth.isSignedIn, isFalse);

    final signUp = await auth.signUpWithEmail(
      email: 'voice@example.com',
      password: 'password123',
    );
    expect(signUp.authenticated, isTrue);

    final signIn = await auth.signInWithEmail(
      email: 'voice@example.com',
      password: 'password123',
    );
    expect(signIn.authenticated, isFalse);
    expect(signIn.errorMessage, isNotNull);
  });

  test('SupabaseVoiceRepository maps public voice rows without private account fields', () {
    final voice = SupabaseVoiceRepository.voiceFromRow(<String, dynamic>{
      'id': '11111111-1111-1111-1111-111111111111',
      'seed_id': 'vaelor',
      'name': 'VAELOR',
      'mark': '◇',
      'expression': 'Give it somewhere to exist.',
      'resonance': 'Give it somewhere to exist.',
      'created_at': '2026-11-18T12:00:00.000Z',
    });

    expect(voice.voiceId, '11111111-1111-1111-1111-111111111111');
    expect(voice.seedId, 'vaelor');
    expect(voice.name, 'VAELOR');
    expect(voice.mark, '◇');
    expect(voice.createdAt.toUtc().year, 2026);
  });
}