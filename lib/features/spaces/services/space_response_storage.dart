import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/supabase_bootstrap.dart';
import '../../../core/utils/id_generator.dart';
import '../models/space_response.dart';

class SpaceResponseStorage {
  SpaceResponseStorage({SupabaseClient? client}) : _overrideClient = client;

  static const _responsesKey = 'ventvo_space_responses';
  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get _isRemoteAvailable =>
      _client != null && _client!.auth.currentUser != null;

  Future<List<SpaceResponse>> loadForSpace(String spaceId) async {
    if (_isRemoteAvailable && IdGenerator.isValidUuid(spaceId)) {
      try {
        final remote = await _fetchRemoteForSpace(_client!, spaceId);
        await _replaceCacheForSpace(spaceId, remote);
        return remote;
      } catch (_) {
        // Fall back to local cache when offline.
      }
    }

    final all = await _loadAll();
    return all.where((response) => response.spaceId == spaceId).toList();
  }

  Future<void> add(SpaceResponse response) async {
    final responses = await _loadAll();
    responses.add(response);
    await _saveAll(responses);

    if (_isRemoteAvailable && IdGenerator.isValidUuid(response.spaceId)) {
      await _pushRemoteResponse(_client!, response);
    }
  }

  Future<void> update(SpaceResponse response) async {
    final responses = await _loadAll();
    final index = responses.indexWhere((item) => item.id == response.id);
    if (index == -1) return;
    responses[index] = response;
    await _saveAll(responses);

    if (_isRemoteAvailable &&
        response.isHeard &&
        IdGenerator.isValidUuid(response.spaceId)) {
      await _pushRemoteResponse(_client!, response);
    }
  }

  Future<List<SpaceResponse>> _fetchRemoteForSpace(
    SupabaseClient client,
    String spaceId,
  ) async {
    final results = <SpaceResponse>[];

    final echoRows = await client
        .from('echoes')
        .select()
        .eq('space_id', spaceId)
        .order('created_at', ascending: true);

    for (final rawRow in echoRows) {
      final row = Map<String, dynamic>.from(rawRow);
      final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
      results.add(
        SpaceResponse(
          id: row['id'].toString(),
          spaceId: row['space_id'].toString(),
          voiceMark: row['voice_mark']?.toString() ?? '◇',
          authorVoiceId: row['author_voice_id']?.toString(),
          content: row['content']?.toString() ?? '',
          createdAt: createdAt ?? DateTime.now(),
          isMoment: false,
          isHeard: false,
        ),
      );
    }

    final heardRows = await client
        .from('space_heard_acknowledgements')
        .select('space_id, voice_id, created_at, voices(mark)')
        .eq('space_id', spaceId)
        .order('created_at', ascending: true);

    for (final rawRow in heardRows) {
      final row = Map<String, dynamic>.from(rawRow);
      final voiceId = row['voice_id']?.toString() ?? '';
      final voiceData = row['voices'];
      final mark = voiceData is Map
          ? (voiceData['mark']?.toString() ?? '◇')
          : '◇';
      final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');

      results.add(
        SpaceResponse(
          id: 'heard_${spaceId}_$voiceId',
          spaceId: spaceId,
          voiceMark: mark,
          authorVoiceId: voiceId,
          content: 'Heard',
          createdAt: createdAt ?? DateTime.now(),
          isMoment: false,
          isHeard: true,
        ),
      );
    }

    final spaceRow = await client
        .from('spaces')
        .select('originating_vent_id')
        .eq('id', spaceId)
        .maybeSingle();
    final originatingVentId = spaceRow?['originating_vent_id']?.toString();

    final ventRows = await client
        .from('vents')
        .select()
        .eq('space_id', spaceId)
        .order('created_at', ascending: true);

    for (final rawRow in ventRows) {
      final row = Map<String, dynamic>.from(rawRow);
      final ventId = row['id']?.toString() ?? '';
      if (ventId == originatingVentId) continue;
      final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');

      results.add(
        SpaceResponse(
          id: 'moment_$ventId',
          spaceId: spaceId,
          ventId: ventId,
          voiceMark: row['voice_mark']?.toString() ?? '◇',
          authorVoiceId: row['owner_voice_id']?.toString(),
          content: row['content']?.toString() ?? '',
          createdAt: createdAt ?? DateTime.now(),
          isMoment: true,
          isHeard: false,
        ),
      );
    }

    results.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return results;
  }

  Future<void> _pushRemoteResponse(
    SupabaseClient client,
    SpaceResponse response,
  ) async {
    if (response.isMoment) return;

    final voiceId = await _resolveOrClaimVoiceId(
      client,
      fallbackMark: response.voiceMark,
    );
    if (voiceId == null) return;

    if (response.isHeard) {
      await client.from('space_heard_acknowledgements').upsert(
        <String, dynamic>{
          'space_id': response.spaceId,
          'voice_id': voiceId,
          'created_at': response.createdAt.toUtc().toIso8601String(),
        },
        onConflict: 'space_id,voice_id',
      );
      return;
    }

    if (!IdGenerator.isValidUuid(response.id)) return;

    await client.from('echoes').insert(<String, dynamic>{
      'id': response.id,
      'space_id': response.spaceId,
      'author_voice_id': voiceId,
      'voice_mark': response.voiceMark,
      'content': response.content,
      'created_at': response.createdAt.toUtc().toIso8601String(),
    });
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

  Future<void> _replaceCacheForSpace(
    String spaceId,
    List<SpaceResponse> fresh,
  ) async {
    final existing = await _loadAll();
    final otherSpaces =
        existing.where((item) => item.spaceId != spaceId).toList();
    await _saveAll([...otherSpaces, ...fresh]);
  }

  Future<List<SpaceResponse>> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_responsesKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final list = <SpaceResponse>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final parsed = _fromMap(item);
          if (parsed != null) list.add(parsed);
        }
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(List<SpaceResponse> responses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _responsesKey,
      jsonEncode(responses.map(_toMap).toList()),
    );
  }

  Map<String, dynamic> _toMap(SpaceResponse response) {
    return {
      'id': response.id,
      'spaceId': response.spaceId,
      'ventId': response.ventId,
      'voiceMark': response.voiceMark,
      'authorVoiceId': response.authorVoiceId,
      'content': response.content,
      'createdAt': response.createdAt.toIso8601String(),
      'isMoment': response.isMoment,
      'isHeard': response.isHeard,
    };
  }

  SpaceResponse? _fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final spaceId = map['spaceId'];
    final ventId = map['ventId'];
    final voiceMark = map['voiceMark'];
    final authorVoiceId = map['authorVoiceId'];
    final content = map['content'];
    final createdAt = map['createdAt'];
    final isMoment = map['isMoment'];
    final isHeard = map['isHeard'];

    if (id is! String ||
        spaceId is! String ||
        (ventId != null && ventId is! String) ||
        voiceMark is! String ||
        (authorVoiceId != null && authorVoiceId is! String) ||
        content is! String ||
        createdAt is! String ||
        (isMoment != null && isMoment is! bool) ||
        (isHeard != null && isHeard is! bool)) {
      return null;
    }

    final parsedCreatedAt = DateTime.tryParse(createdAt);
    if (parsedCreatedAt == null) return null;

    return SpaceResponse(
      id: id,
      spaceId: spaceId,
      ventId: ventId as String?,
      voiceMark: voiceMark,
      authorVoiceId: authorVoiceId as String?,
      content: content,
      createdAt: parsedCreatedAt,
      isMoment: isMoment as bool? ?? false,
      isHeard: isHeard as bool? ?? false,
    );
  }
}
