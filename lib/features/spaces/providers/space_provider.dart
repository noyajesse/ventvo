import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/space.dart';
import '../services/space_storage.dart';
import '../services/supabase_space_repository.dart';

final spaceStorageProvider = Provider<SpaceStorage>((ref) {
  return SpaceStorage();
});

final supabaseSpaceRepositoryProvider = Provider<SupabaseSpaceRepository>(
  (ref) => SupabaseSpaceRepository(),
);

final spaceProvider =
    AsyncNotifierProvider<SpaceNotifier, List<Space>>(SpaceNotifier.new);

class SpaceNotifier extends AsyncNotifier<List<Space>> {
  SpaceStorage get _storage => ref.read(spaceStorageProvider);
  SupabaseSpaceRepository get _remote =>
      ref.read(supabaseSpaceRepositoryProvider);
  Future<void> _mutationQueue = Future<void>.value();

  @override
  Future<List<Space>> build() async {
    if (_remote.isAvailable) {
      try {
        final remoteSpaces = await _remote.fetchSpaces();
        await _storage.save(remoteSpaces);
        return remoteSpaces;
      } catch (_) {
        // Fall back to local cache when offline or temporarily unreachable.
      }
    }
    return _storage.load();
  }

  Future<void> refresh() {
    return _enqueueMutation(() async {
      if (!_remote.isAvailable) return;
      final remoteSpaces = await _remote.fetchSpaces();
      await _storage.save(remoteSpaces);
      state = AsyncData(List<Space>.unmodifiable(remoteSpaces));
    });
  }

  Future<T> _enqueueMutation<T>(Future<T> Function() action) {
    final completer = Completer<T>();

    _mutationQueue = _mutationQueue.then((_) async {
      try {
        final result = await action();
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (error, stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      }
    });

    return completer.future;
  }

  Future<List<Space>> _currentSpaces() async {
    final existing = state.asData?.value;
    if (existing != null) {
      return List<Space>.from(existing);
    }
    return List<Space>.from(await future);
  }

  Future<void> _persistLocal(List<Space> spaces) async {
    await _storage.save(spaces);
    state = AsyncData(List<Space>.unmodifiable(spaces));
  }

  Future<void> addSpace(Space space) {
    return _enqueueMutation(() async {
      final current = await _currentSpaces();
      await _persistLocal([...current, space]);
      if (_remote.isAvailable) {
        await _remote.upsertSpace(space);
      }
    });
  }

  Future<void> updateSpace(Space space) {
    return _enqueueMutation(() async {
      final current = await _currentSpaces();
      final spaces = [
        for (final existing in current)
          if (existing.id == space.id) space else existing,
      ];
      await _persistLocal(spaces);
      if (_remote.isAvailable) {
        await _remote.upsertSpace(space);
      }
    });
  }

  Future<void> addMoment(String spaceId, String ventId) {
    return _enqueueMutation(() async {
      final current = await _currentSpaces();
      Space? updatedTarget;
      final spaces = [
        for (final space in current)
          if (space.id == spaceId && !space.allVentIds.contains(ventId))
            updatedTarget = Space(
              id: space.id,
              mode: space.mode,
              originatingVentId: space.originatingVentId,
              creatorVoiceId: space.creatorVoiceId,
              creatorVoiceMark: space.creatorVoiceMark,
              createdAt: space.createdAt,
              ventIds: [...space.allVentIds, ventId],
            )
          else
            space,
      ];
      await _persistLocal(spaces);
      if (updatedTarget != null && _remote.isAvailable) {
        await _remote.upsertSpace(updatedTarget);
      }
    });
  }

  Future<void> removeSpace(String id) {
    return _enqueueMutation(() async {
      final current = await _currentSpaces();
      await _persistLocal(current.where((space) => space.id != id).toList());
      if (_remote.isAvailable) {
        await _remote.deleteSpace(id);
      }
    });
  }

  Future<void> clearSpaces() {
    return _enqueueMutation(() async {
      await _storage.clear();
      state = const AsyncData([]);
    });
  }
}
