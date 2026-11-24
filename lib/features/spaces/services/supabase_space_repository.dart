import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/supabase_bootstrap.dart';
import '../../../core/utils/id_generator.dart';
import '../models/space.dart';

class SupabaseSpaceRepository {
  SupabaseSpaceRepository({SupabaseClient? client}) : _overrideClient = client;

  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get isAvailable => _client != null && _client!.auth.currentUser != null;

  Future<List<Space>> fetchSpaces() async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) {
      return const [];
    }

    final rows = await client
        .from('spaces')
        .select()
        .order('created_at', ascending: true);

    return [
      for (final row in rows) spaceFromRow(Map<String, dynamic>.from(row)),
    ];
  }

  Future<void> upsertSpace(Space space) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    if (!IdGenerator.isValidUuid(space.id)) return;

    final creatorVoiceId = await _resolveOrClaimVoiceId(
      client,
      fallbackMark: space.creatorVoiceMark,
    );
    if (creatorVoiceId == null) return;

    await client.from('spaces').upsert(
          spaceToRow(space, creatorVoiceId: creatorVoiceId),
        );
  }

  Future<void> deleteSpace(String spaceId) async {
    final client = _client;
    if (client == null || client.auth.currentUser == null) return;
    if (!IdGenerator.isValidUuid(spaceId)) return;

    await client.from('spaces').delete().eq('id', spaceId);
  }

  Future<String?> _resolveOrClaimVoiceId(
    SupabaseClient client, {
    String fallbackMark = '◇',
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
        'p_name': 'Voice',
        'p_mark': fallbackMark,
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

  static Map<String, dynamic> spaceToRow(
    Space space, {
    required String creatorVoiceId,
  }) {
    final validVentIds = space.allVentIds
        .where(IdGenerator.isValidUuid)
        .toList();

    return <String, dynamic>{
      'id': space.id,
      'mode': space.mode.name,
      'originating_vent_id': IdGenerator.isValidUuid(space.originatingVentId)
          ? space.originatingVentId
          : null,
      'creator_voice_id': creatorVoiceId,
      'creator_voice_mark': space.creatorVoiceMark,
      'vent_ids': validVentIds,
      'created_at': space.createdAt.toUtc().toIso8601String(),
    };
  }

  static Space spaceFromRow(Map<String, dynamic> row) {
    final createdRaw = row['created_at']?.toString();
    final createdAt =
        createdRaw != null ? DateTime.tryParse(createdRaw) : null;
    final modeRaw = row['mode']?.toString();
    final parsedMode = SpaceMode.values.firstWhere(
      (item) => item.name == modeRaw,
      orElse: () => SpaceMode.justListen,
    );

    final rawVentIds = row['vent_ids'];
    final ventIds = rawVentIds is List
        ? rawVentIds.map((e) => e.toString()).toList()
        : <String>[];

    final originatingId = row['originating_vent_id']?.toString() ??
        (ventIds.isNotEmpty ? ventIds.first : '');

    return Space(
      id: row['id'].toString(),
      mode: parsedMode,
      originatingVentId: originatingId,
      creatorVoiceId: row['creator_voice_id']?.toString(),
      creatorVoiceMark: row['creator_voice_mark']?.toString() ?? '◇',
      createdAt: createdAt ?? DateTime.now(),
      ventIds: ventIds,
    );
  }
}
