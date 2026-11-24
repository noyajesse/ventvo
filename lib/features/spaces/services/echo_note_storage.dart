import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/backend/supabase_bootstrap.dart';
import '../../../core/utils/id_generator.dart';
import '../models/echo_note.dart';

class EchoNoteStorage {
  EchoNoteStorage({SupabaseClient? client}) : _overrideClient = client;

  static const _notesKey = 'ventvo_echo_notes';
  final SupabaseClient? _overrideClient;

  SupabaseClient? get _client =>
      _overrideClient ?? SupabaseBootstrap.clientOrNull;

  bool get _isRemoteAvailable =>
      _client != null && _client!.auth.currentUser != null;

  Future<List<EchoNote>> loadForEcho(String echoId) async {
    if (_isRemoteAvailable && IdGenerator.isValidUuid(echoId)) {
      try {
        final rows = await _client!
            .from('echo_notes')
            .select()
            .eq('echo_id', echoId)
            .order('created_at', ascending: true);

        return [
          for (final row in rows)
            _fromSupabaseRow(Map<String, dynamic>.from(row)),
        ];
      } catch (_) {
        // Fall back to local cache when offline.
      }
    }

    final notes = await _loadAll();
    return notes.where((note) => note.echoId == echoId).toList();
  }

  Future<List<EchoNote>> loadForSpace(String spaceId) async {
    if (_isRemoteAvailable && IdGenerator.isValidUuid(spaceId)) {
      try {
        final rows = await _client!
            .from('echo_notes')
            .select()
            .eq('space_id', spaceId)
            .order('created_at', ascending: true);

        final remote = [
          for (final row in rows)
            _fromSupabaseRow(Map<String, dynamic>.from(row)),
        ];
        await _replaceCacheForSpace(spaceId, remote);
        return remote;
      } catch (_) {
        // Fall back to local cache when offline.
      }
    }

    final notes = await _loadAll();
    return notes.where((note) => note.spaceId == spaceId).toList();
  }

  Future<void> add(EchoNote note) async {
    final notes = await _loadAll();
    notes.add(note);
    await _saveAll(notes);

    if (_isRemoteAvailable &&
        IdGenerator.isValidUuid(note.id) &&
        IdGenerator.isValidUuid(note.echoId) &&
        IdGenerator.isValidUuid(note.spaceId)) {
      final client = _client!;
      final authorVoiceId = await _resolveOrClaimVoiceId(
        client,
        fallbackMark: note.voiceMark,
      );
      if (authorVoiceId == null) return;

      await client.from('echo_notes').insert(<String, dynamic>{
        'id': note.id,
        'echo_id': note.echoId,
        'space_id': note.spaceId,
        'vent_id': IdGenerator.isValidUuid(note.ventId) ? note.ventId : null,
        'author_voice_id': authorVoiceId,
        'voice_mark': note.voiceMark,
        'content': note.content,
        'created_at': note.createdAt.toUtc().toIso8601String(),
      });
    }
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

  EchoNote _fromSupabaseRow(Map<String, dynamic> row) {
    final createdAt = DateTime.tryParse(row['created_at']?.toString() ?? '');
    return EchoNote(
      id: row['id'].toString(),
      echoId: row['echo_id'].toString(),
      spaceId: row['space_id'].toString(),
      ventId: row['vent_id']?.toString(),
      authorVoiceId: row['author_voice_id']?.toString(),
      voiceMark: row['voice_mark']?.toString() ?? '◇',
      content: row['content']?.toString() ?? '',
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  Future<void> _replaceCacheForSpace(
    String spaceId,
    List<EchoNote> fresh,
  ) async {
    final existing = await _loadAll();
    final otherSpaces =
        existing.where((item) => item.spaceId != spaceId).toList();
    await _saveAll([...otherSpaces, ...fresh]);
  }

  Future<List<EchoNote>> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notesKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final list = <EchoNote>[];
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

  Future<void> _saveAll(List<EchoNote> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _notesKey,
      jsonEncode(notes.map(_toMap).toList()),
    );
  }

  Map<String, dynamic> _toMap(EchoNote note) {
    return {
      'id': note.id,
      'echoId': note.echoId,
      'spaceId': note.spaceId,
      'ventId': note.ventId,
      'authorVoiceId': note.authorVoiceId,
      'voiceMark': note.voiceMark,
      'content': note.content,
      'createdAt': note.createdAt.toIso8601String(),
    };
  }

  EchoNote? _fromMap(Map<String, dynamic> map) {
    final id = map['id'];
    final echoId = map['echoId'];
    final spaceId = map['spaceId'];
    final ventId = map['ventId'];
    final authorVoiceId = map['authorVoiceId'];
    final voiceMark = map['voiceMark'];
    final content = map['content'];
    final createdAt = map['createdAt'];

    if (id is! String ||
        echoId is! String ||
        spaceId is! String ||
        (ventId != null && ventId is! String) ||
        (authorVoiceId != null && authorVoiceId is! String) ||
        voiceMark is! String ||
        content is! String ||
        createdAt is! String) {
      return null;
    }

    final parsedCreatedAt = DateTime.tryParse(createdAt);
    if (parsedCreatedAt == null) return null;

    return EchoNote(
      id: id,
      echoId: echoId,
      spaceId: spaceId,
      ventId: ventId as String?,
      authorVoiceId: authorVoiceId as String?,
      voiceMark: voiceMark,
      content: content,
      createdAt: parsedCreatedAt,
    );
  }
}
