import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../grievance/models/grievance.dart';

class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key, required this.isOnline, required this.pendingCount});

  final bool isOnline;
  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final fg = isOnline ? AppTheme.synced : AppTheme.negative;
    final bg = isOnline ? AppTheme.syncedBg : AppTheme.negativeBg;
    final text = isOnline
        ? (pendingCount > 0 ? 'Online • $pendingCount pending sync' : 'Online • All synced')
        : 'Offline • Saved safely in SQLite';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(isOnline ? Icons.wifi : Icons.wifi_off, color: fg, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: fg))),
        ],
      ),
    );
  }
}

class SyncGrievanceTile extends StatelessWidget {
  const SyncGrievanceTile({
    super.key,
    required this.grievance,
    required this.isSyncing,
    required this.onRetry,
  });

  final Grievance grievance;
  final bool isSyncing;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('dd MMM, hh:mm a').format(grievance.createdAt);
    final (label, fg, bg) = switch (grievance.syncStatus) {
      GrievanceSyncStatus.synced => ('Synced', AppTheme.synced, AppTheme.syncedBg),
      GrievanceSyncStatus.failed => ('Sync Failed', AppTheme.negative, AppTheme.negativeBg),
      GrievanceSyncStatus.pending => ('Pending Sync', AppTheme.pending, AppTheme.pendingBg),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(grievance.citizenName, style: const TextStyle(fontWeight: FontWeight.w700))),
                if (isSyncing)
                  const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  StatusBadge(label: label, fg: fg, bg: bg),
              ],
            ),
            Text(
              '+91 ${grievance.mobileNumber} • ${grievance.issueCategory}',
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
            Text(
              '${grievance.clientName} — ${grievance.wardName}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primary),
            ),
            const SizedBox(height: 4),
            Text(grievance.notes, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (grievance.lastError != null && grievance.needsSync)
              Text(
                'Error (#${grievance.syncAttempts}): ${grievance.lastError}',
                style: const TextStyle(fontSize: 11.5, color: AppTheme.negative),
              ),
            Row(
              children: [
                Text(
                  'ID: ${grievance.shortId} • $time',
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
                const Spacer(),
                if (grievance.needsSync && !isSyncing)
                  TextButton(
                    onPressed: onRetry,
                    child: Text(grievance.syncStatus == GrievanceSyncStatus.failed ? 'Retry' : 'Sync'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
