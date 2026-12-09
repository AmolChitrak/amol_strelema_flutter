import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../grievance/providers/grievance_providers.dart';
import 'providers/sync_providers.dart';
import 'widgets/sync_widgets.dart';

class SyncQueueScreen extends ConsumerWidget {
  const SyncQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grievancesAsync = ref.watch(grievanceListProvider);
    final isOnline = ref.watch(connectivityStreamProvider).valueOrNull ?? false;
    final syncState = ref.watch(syncQueueProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sync Queue')),
      body: grievancesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StatePlaceholder(
          icon: Icons.error_outline,
          title: 'Failed to load queue',
          message: '$e',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(grievanceListProvider.notifier).refresh(),
        ),
        data: (items) {
          final pending = items.where((g) => g.needsSync).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                child: Column(
                  children: [
                    ConnectivityBanner(isOnline: isOnline, pendingCount: pending),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: (syncState.isSyncing || !isOnline || pending == 0)
                            ? null
                            : () => ref.read(syncQueueProvider.notifier).syncAllPending(),
                        icon: syncState.isSyncing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.sync),
                        label: Text(syncState.isSyncing ? 'Syncing...' : 'Sync Now ($pending pending)'),
                      ),
                    ),
                    if (syncState.error != null || syncState.message != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        syncState.error ?? syncState.message!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: syncState.error != null ? AppTheme.negative : AppTheme.synced,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const StatePlaceholder(
                        icon: Icons.cloud_done_outlined,
                        title: 'No Submissions',
                        message: 'Logged grievances appear here immediately.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final item = items[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SyncGrievanceTile(
                              grievance: item,
                              isSyncing: syncState.activeIds.contains(item.clientLocalId),
                              onRetry: () => ref.read(syncQueueProvider.notifier).retryItem(item),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
