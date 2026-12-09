import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../grievance/models/grievance.dart';
import '../../grievance/providers/grievance_providers.dart';

final connectivityStreamProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  yield await service.isConnected();
  yield* service.onChanged;
});

@immutable
class SyncState {
  const SyncState({
    this.isSyncing = false,
    this.activeIds = const {},
    this.message,
    this.error,
  });

  final bool isSyncing;
  final Set<String> activeIds;
  final String? message;
  final String? error;

  SyncState copyWith({
    bool? isSyncing,
    Set<String>? activeIds,
    String? message,
    String? error,
  }) => SyncState(
    isSyncing: isSyncing ?? this.isSyncing,
    activeIds: activeIds ?? this.activeIds,
    message: message,
    error: error,
  );
}

class SyncQueueController extends Notifier<SyncState> {
  @override
  SyncState build() => const SyncState();

  Future<void> syncAllPending() async {
    if (state.isSyncing) return;

    if (!await ref.read(connectivityServiceProvider).isConnected()) {
      state = state.copyWith(error: 'Device is offline. Connect to sync.');
      return;
    }

    final pending = await ref.read(grievanceRepositoryProvider).getPending();
    if (pending.isEmpty) {
      state = state.copyWith(message: 'All grievances are already synced.');
      return;
    }

    state = const SyncState(isSyncing: true);
    var synced = 0;
    var failed = 0;

    try {
      for (final item in pending) {
        if (await _uploadOne(item)) {
          synced++;
        } else {
          failed++;
        }
      }
      await ref.read(grievanceListProvider.notifier).refresh();
      state = SyncState(
        message: synced > 0 ? 'Synced $synced item(s).' : null,
        error: failed > 0 ? '$failed item(s) failed. Tap Retry.' : null,
      );
    } catch (e) {
      state = SyncState(error: 'Sync failed: $e');
    }
  }

  Future<void> retryItem(Grievance grievance) async {
    if (!grievance.needsSync || state.activeIds.contains(grievance.clientLocalId)) {
      return;
    }
    if (!await ref.read(connectivityServiceProvider).isConnected()) {
      state = state.copyWith(error: 'Device is offline.');
      return;
    }

    final ok = await _uploadOne(grievance);
    await ref.read(grievanceListProvider.notifier).refresh();
    state = state.copyWith(
      message: ok ? 'Synced ${grievance.citizenName}.' : null,
      error: ok ? null : 'Retry failed for ${grievance.citizenName}.',
    );
  }

  Future<bool> _uploadOne(Grievance item) async {
    final id = item.clientLocalId;
    if (!item.needsSync || state.activeIds.contains(id)) return false;

    state = state.copyWith(
      isSyncing: state.isSyncing,
      activeIds: {...state.activeIds, id},
    );

    final repo = ref.read(grievanceRepositoryProvider);
    try {
      await ref.read(dioClientProvider).uploadGrievance(item.toApiJson(), id);
      await repo.markSynced(id);
      return true;
    } catch (e) {
      await repo.markFailed(id, '$e', item.syncAttempts + 1);
      return false;
    } finally {
      final remaining = {...state.activeIds}..remove(id);
      state = state.copyWith(isSyncing: state.isSyncing, activeIds: remaining);
    }
  }
}

final syncQueueProvider = NotifierProvider<SyncQueueController, SyncState>(
  SyncQueueController.new,
);
