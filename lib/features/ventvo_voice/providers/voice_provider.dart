import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ventvo_voice.dart';
import '../services/supabase_voice_repository.dart';
import '../services/voice_identity_catalog.dart';
import '../services/voice_storage.dart';

class VentvoVoiceNotifier extends AsyncNotifier<VentvoVoice?> {
  final VentvoVoiceStorage _storage = VentvoVoiceStorage();
  final SupabaseVoiceRepository _remote = SupabaseVoiceRepository();

  @override
  Future<VentvoVoice?> build() async {
    if (_remote.isAvailable) {
      try {
        final remoteVoice = await _remote.fetchCurrentVoice();
        if (remoteVoice != null) {
          final normalized = _backfillSeedId(remoteVoice);
          await _storage.save(normalized);
          return normalized;
        }
      } catch (_) {
        // Fall back to cached local Voice if offline.
      }
    }

    final voice = await _storage.load();
    if (voice == null) return null;

    final normalized = _backfillSeedId(voice);
    if (normalized.seedId != voice.seedId) {
      await _storage.save(normalized);
    }
    return normalized;
  }

  VentvoVoice _backfillSeedId(VentvoVoice voice) {
    if (voice.seedId != null) return voice;
    final name = voice.name?.trim().toLowerCase();
    if (name == null || name.isEmpty) return voice;

    for (final seed in VoiceIdentityCatalog.seeds) {
      if (seed.word.toLowerCase() == name) {
        return voice.copyWith(seedId: seed.id);
      }
    }
    return voice;
  }

  Future<void> _persist(VentvoVoice voice) async {
    state = AsyncData(voice);
    await _storage.save(voice);
  }

  Future<VentvoVoice> ensureVoice() async {
    final existing = state.asData?.value;
    if (existing != null) return existing;

    final stored = await _storage.load();
    if (stored != null) {
      state = AsyncData(stored);
      return stored;
    }

    final now = DateTime.now();
    final voice = VentvoVoice(
      voiceId: 'voice_${now.millisecondsSinceEpoch}',
      createdAt: now,
    );
    await _persist(voice);
    return voice;
  }

  Future<void> setVoice(VentvoVoice voice) async {
    var resolved = _backfillSeedId(voice);
    if (_remote.isAvailable) {
      try {
        resolved = _backfillSeedId(await _remote.claimOrCreateVoice(resolved));
      } catch (_) {
        // Preserve local Voice creation even if network sync is temporarily offline.
      }
    }
    await _persist(resolved);
  }

  Future<void> updateExpression(String expression) async {
    final voice = state.asData?.value;
    if (voice == null) return;

    await _persist(voice.copyWith(expression: expression));
  }

  Future<void> updateResonance(String resonance) async {
    final voice = state.asData?.value;
    if (voice == null) return;

    await _persist(voice.copyWith(resonance: resonance));
  }

  Future<void> updateMark(String mark) async {
    final voice = state.asData?.value;
    if (voice == null) return;

    await _persist(voice.copyWith(mark: mark));
  }

  Future<void> updateName(String name) async {
    final voice = state.asData?.value;
    if (voice == null) return;

    await _persist(voice.copyWith(name: name));
  }

  Future<void> clearVoice() async {
    await _storage.clear();
    state = const AsyncData(null);
  }
}

final ventvoVoiceProvider =
    AsyncNotifierProvider<VentvoVoiceNotifier, VentvoVoice?>(
  VentvoVoiceNotifier.new,
);