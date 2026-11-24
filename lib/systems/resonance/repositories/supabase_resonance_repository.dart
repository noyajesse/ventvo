import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/supabase_bootstrap.dart';
import '../../../core/utils/id_generator.dart';
import '../models/resonance_connection.dart';
import 'local_resonance_repository.dart';

class SupabaseResonanceRepository extends LocalResonanceRepository {
  SupabaseResonanceRepository({SupabaseClient? client})
      : _overrideClient = client;

  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get _isRemoteAvailable =>
      _client != null && _client!.auth.currentUser != null;

  @override
  Future<void> saveConnection(ResonanceConnection connection) async {
    await super.saveConnection(connection);
    if (!_isRemoteAvailable) return;

    final sourceVoice = connection.sourceVoiceId ?? connection.sourceId;
    final targetVoice = connection.targetVoiceId ?? connection.targetId;
    if (!IdGenerator.isValidUuid(sourceVoice) ||
        !IdGenerator.isValidUuid(targetVoice) ||
        sourceVoice == targetVoice) {
      return;
    }

    await _client!.from('resonance_connections').upsert(<String, dynamic>{
      if (IdGenerator.isValidUuid(connection.id)) 'id': connection.id,
      'source_voice_id': sourceVoice,
      'target_voice_id': targetVoice,
      'status': connection.state.name,
      'created_at': connection.createdAt.toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> updateConnection(ResonanceConnection connection) async {
    await super.updateConnection(connection);
    if (!_isRemoteAvailable || !IdGenerator.isValidUuid(connection.id)) return;

    await _client!.from('resonance_connections').update(<String, dynamic>{
      'status': connection.state.name,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', connection.id);
  }

  @override
  Future<ResonanceConnection?> getConnectionBetween(
    String sourceId,
    String targetId,
  ) async {
    if (_isRemoteAvailable &&
        IdGenerator.isValidUuid(sourceId) &&
        IdGenerator.isValidUuid(targetId)) {
      try {
        final row = await _client!
            .from('resonance_connections')
            .select()
            .eq('source_voice_id', sourceId)
            .eq('target_voice_id', targetId)
            .maybeSingle();

        if (row != null) {
          final parsed = _fromRow(Map<String, dynamic>.from(row));
          await super.saveConnection(parsed);
          return parsed;
        }
      } catch (_) {
        // Fall back to in-memory cache when offline.
      }
    }
    return super.getConnectionBetween(sourceId, targetId);
  }

  @override
  Future<List<ResonanceConnection>> getConnectionsFor(String sourceId) async {
    final local = await super.getConnectionsFor(sourceId);
    if (!_isRemoteAvailable || !IdGenerator.isValidUuid(sourceId)) {
      return local;
    }

    try {
      final rows = await _client!
          .from('resonance_connections')
          .select()
          .eq('source_voice_id', sourceId);

      final merged = <String, ResonanceConnection>{
        for (final item in local) item.id: item,
        for (final rawRow in rows)
          _fromRow(Map<String, dynamic>.from(rawRow)).id:
              _fromRow(Map<String, dynamic>.from(rawRow)),
      };
      return merged.values.toList(growable: false);
    } catch (_) {
      return local;
    }
  }

  @override
  Future<List<ResonanceConnection>> getConnectionsInvolving(String id) async {
    final local = await super.getConnectionsInvolving(id);
    if (!_isRemoteAvailable || !IdGenerator.isValidUuid(id)) {
      return local;
    }

    try {
      final rows = await _client!
          .from('resonance_connections')
          .select()
          .or('source_voice_id.eq.$id,target_voice_id.eq.$id');

      final merged = <String, ResonanceConnection>{
        for (final item in local) item.id: item,
        for (final rawRow in rows)
          _fromRow(Map<String, dynamic>.from(rawRow)).id:
              _fromRow(Map<String, dynamic>.from(rawRow)),
      };
      return merged.values.toList(growable: false);
    } catch (_) {
      return local;
    }
  }

  ResonanceConnection _fromRow(Map<String, dynamic> row) {
    final sourceVoiceId = row['source_voice_id'].toString();
    final targetVoiceId = row['target_voice_id'].toString();
    final statusRaw = row['status']?.toString();
    final parsedState = ResonanceConnectionState.values.firstWhere(
      (item) => item.name == statusRaw,
      orElse: () => ResonanceConnectionState.suggested,
    );
    final createdAt =
        DateTime.tryParse(row['created_at']?.toString() ?? '') ??
            DateTime.now();

    return ResonanceConnection(
      id: row['id'].toString(),
      sourceId: sourceVoiceId,
      targetId: targetVoiceId,
      sourceVoiceId: sourceVoiceId,
      targetVoiceId: targetVoiceId,
      type: ResonanceConnectionType.sharedExperience,
      strength: 0.8,
      state: parsedState,
      createdAt: createdAt,
    );
  }
}
