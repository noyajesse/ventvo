import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/vent.dart';
import '../services/supabase_vent_repository.dart';
import '../services/vent_lifecycle_service.dart';
import '../services/vent_storage.dart';

final ventStorageProvider = Provider<VentStorage>((ref) => VentStorage());

final supabaseVentRepositoryProvider = Provider<SupabaseVentRepository>(
  (ref) => SupabaseVentRepository(),
);

class VentNotifier extends AsyncNotifier<List<Vent>> {
  VentStorage get _storage => ref.read(ventStorageProvider);
  SupabaseVentRepository get _remote => ref.read(supabaseVentRepositoryProvider);

  @override
  Future<List<Vent>> build() async {
    if (_remote.isAvailable) {
      try {
        final remoteVents = await _remote.fetchVents();
        await _storage.save(remoteVents);
        return remoteVents;
      } catch (_) {
        // Fall back to local cache when offline or temporarily unreachable.
      }
    }
    return _storage.load();
  }

  Future<void> refresh() async {
    if (!_remote.isAvailable) return;
    final remoteVents = await _remote.fetchVents();
    await _storage.save(remoteVents);
    state = AsyncData(remoteVents);
  }

  Future<void> _persistLocal(List<Vent> vents) async {
    state = AsyncData(vents);
    await _storage.save(vents);
  }

  Future<void> addVent(Vent vent) async {
    final vents = [
      ...state.asData?.value ?? const <Vent>[],
      vent,
    ];
    await _persistLocal(vents);
    if (_remote.isAvailable) {
      await _remote.upsertVent(vent);
    }
  }

  Future<void> updateVent(Vent vent) async {
    final current = state.asData?.value ?? const <Vent>[];
    final vents = [
      for (final existingVent in current)
        if (existingVent.id == vent.id) vent else existingVent,
    ];
    await _persistLocal(vents);
    if (_remote.isAvailable) {
      await _remote.upsertVent(vent);
    }
  }

  Future<void> removeVent(String ventId) async {
    final current = state.asData?.value ?? const <Vent>[];
    final vents = [
      for (final vent in current)
        if (vent.id != ventId) vent,
    ];
    await _persistLocal(vents);
    if (_remote.isAvailable) {
      await _remote.deleteVent(ventId);
    }
  }

  Future<void> clearVents() async {
    await _storage.clear();
    state = const AsyncData([]);
  }
}

final ventProvider = AsyncNotifierProvider<VentNotifier, List<Vent>>(
  VentNotifier.new,
);

final ventLifecycleServiceProvider = Provider<VentLifecycleService>((ref) {
  return VentLifecycleService(
    notifier: ref.read(ventProvider.notifier),
  );
});
