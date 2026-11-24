import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/supabase_bootstrap.dart';
import '../../../core/utils/id_generator.dart';
import '../models/vent.dart';

class SupabaseVentRepository {
  SupabaseVentRepository({SupabaseClient? client}) : _overrideClient = client;

  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get isAvailable => _client != null && _client!.auth.currentUser != null;

  Future<List<Vent>> fetchVents() async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) {
      return const [];
    }

    final rows = await client
        .from('vents')
        .select()
        .order('created_at', ascending: true);

    return [
      for (final row in rows) ventFromRow(Map<String, dynamic>.from(row)),
    ];
  }

  Future<void> upsertVent(Vent vent) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    if (!IdGenerator.isValidUuid(vent.id) ||
        !IdGenerator.isValidUuid(vent.spaceId)) {
      return;
    }

    final ownerVoiceId = await _resolveOrClaimVoiceId(
      client,
      fallbackName: vent.voiceName,
      fallbackMark: vent.voiceMark,
      fallbackSeedId: vent.voiceSeedId,
    );
    if (ownerVoiceId == null) return;

    await client.from('vents').upsert(
          ventToRow(vent, ownerVoiceId: ownerVoiceId),
        );
  }

  Future<void> deleteVent(String ventId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    if (!IdGenerator.isValidUuid(ventId)) return;

    await client.from('vents').delete().eq('id', ventId);
  }

  Future<String?> _resolveOrClaimVoiceId(
    SupabaseClient client, {
    String? fallbackName,
    String fallbackMark = '◇',
    String? fallbackSeedId,
  }) async {
    if (client.auth.currentUser == null) return null;

    final current = await client.rpc('current_voice_id');
    final existingId = current?.toString();
    if (IdGenerator.isValidUuid(existingId)) {
      return existingId;
    }

    final claimed = await client.rpc(
      'claim_or_create_voice',
      params: <String, dynamic>{
        'p_name': fallbackName ?? 'Voice',
        'p_mark': fallbackMark,
        'p_seed_id': fallbackSeedId,
      },
    );

    if (claimed is String && IdGenerator.isValidUuid(claimed)) {
      return claimed;
    }
    final claimedRow = claimed is List
        ? (claimed.isEmpty ? null : claimed.first)
        : claimed;
    if (claimedRow is Map) {
      final id = (claimedRow['id'] ?? claimedRow['voice_id'])?.toString();
      if (IdGenerator.isValidUuid(id)) return id;
    }
    return null;
  }

  static Map<String, dynamic> ventToRow(
    Vent vent, {
    required String ownerVoiceId,
  }) {
    return <String, dynamic>{
      'id': vent.id,
      'space_id': vent.spaceId,
      'owner_voice_id': ownerVoiceId,
      'voice_name': vent.voiceName,
      'voice_mark': vent.voiceMark,
      'voice_seed_id': vent.voiceSeedId,
      'content': vent.content,
      'originating_crash_out_id': vent.originatingCrashOutId,
      'is_active': vent.isActive,
      'visibility': vent.visibility.name,
      'safety_state': vent.safetyState.name,
      'created_at': vent.createdAt.toUtc().toIso8601String(),
    };
  }

  static Vent ventFromRow(Map<String, dynamic> row) {
    final createdRaw = row['created_at']?.toString();
    final createdAt =
        createdRaw != null ? DateTime.tryParse(createdRaw) : null;
    final isActive = row['is_active'] as bool? ?? true;

    return Vent(
      id: row['id'].toString(),
      content: row['content']?.toString() ?? '',
      spaceId: row['space_id'].toString(),
      voiceMark: row['voice_mark']?.toString() ?? '◇',
      ownerVoiceId: row['owner_voice_id']?.toString(),
      voiceName: row['voice_name']?.toString(),
      voiceSeedId: row['voice_seed_id']?.toString(),
      createdAt: createdAt ?? DateTime.now(),
      visibility: _parseVisibility(row['visibility']),
      safetyState: _parseSafetyState(row['safety_state']),
      lifecycleState:
          isActive ? VentLifecycleState.active : VentLifecycleState.archived,
      originatingCrashOutId: row['originating_crash_out_id']?.toString(),
    );
  }

  static VentVisibility _parseVisibility(Object? value) {
    return VentVisibility.values.firstWhere(
      (item) => item.name == value?.toString(),
      orElse: () => VentVisibility.public,
    );
  }

  static VentSafetyState _parseSafetyState(Object? value) {
    return VentSafetyState.values.firstWhere(
      (item) => item.name == value?.toString(),
      orElse: () => VentSafetyState.approved,
    );
  }
}
