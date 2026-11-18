import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/supabase_bootstrap.dart';
import '../models/ventvo_voice.dart';

class SupabaseVoiceRepository {
  SupabaseVoiceRepository({SupabaseClient? client}) : _overrideClient = client;

  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get isAvailable => _client != null && _client!.auth.currentUser != null;

  Future<VentvoVoice?> fetchCurrentVoice() async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return null;

    final mapping = await client
        .from('account_voices')
        .select(
          'voice_id, voices(id, name, mark, seed_id, expression, resonance, created_at)',
        )
        .eq('account_id', user.id)
        .maybeSingle();

    if (mapping == null) return null;
    final voiceData = mapping['voices'];
    if (voiceData is Map<String, dynamic>) {
      return voiceFromRow(voiceData);
    }
    return null;
  }

  Future<VentvoVoice> claimOrCreateVoice(VentvoVoice draft) async {
    final client = _client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) {
      return draft;
    }

    final response = await client.rpc(
      'claim_or_create_voice',
      params: <String, dynamic>{
        'p_name': draft.name ?? 'Voice',
        'p_mark': draft.mark ?? '◇',
        'p_seed_id': draft.seedId,
        'p_expression': draft.expression,
        'p_resonance': draft.resonance,
      },
    );

    final row = response is List
        ? (response.isEmpty ? null : response.first)
        : response;
    if (row is Map<String, dynamic>) {
      return voiceFromRow(row);
    }
    return draft;
  }

  static VentvoVoice voiceFromRow(Map<String, dynamic> row) {
    final createdRaw = row['created_at']?.toString();
    final createdAt =
        createdRaw != null ? DateTime.tryParse(createdRaw) : null;

    return VentvoVoice(
      voiceId: row['id']?.toString(),
      seedId: row['seed_id']?.toString(),
      name: row['name']?.toString(),
      mark: row['mark']?.toString(),
      expression: row['expression']?.toString(),
      resonance: row['resonance']?.toString(),
      createdAt: createdAt ?? DateTime.now(),
    );
  }
}