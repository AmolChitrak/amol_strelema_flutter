import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../grievance/models/grievance.dart';
import '../../grievance/providers/grievance_providers.dart';
import '../models/client_models.dart';
import '../repository/client_repository.dart';

enum WardFilter {
  all('All Wards'),
  positive('Positive'),
  neutral('Neutral'),
  negative('Needs Attention'),
  highPending('High Pending');

  const WardFilter(this.label);
  final String label;
}

final clientRepositoryProvider = Provider<ClientRepository>(
  (_) => ClientRepository(),
);

final clientsProvider = FutureProvider<List<PoliticalClient>>(
  (ref) => ref.watch(clientRepositoryProvider).getClients(),
);

final selectedClientIdProvider = StateProvider<String?>((_) => null);
final wardFilterProvider = StateProvider<WardFilter>((_) => WardFilter.all);
final wardSearchProvider = StateProvider<String>((_) => '');

final selectedClientProvider = Provider<AsyncValue<PoliticalClient?>>((ref) {
  final clients = ref.watch(clientsProvider);
  final selectedId = ref.watch(selectedClientIdProvider);
  final allGrievances = ref.watch(grievanceListProvider).valueOrNull ?? const [];

  return clients.whenData((list) {
    if (list.isEmpty) return null;
    final base = selectedId == null
        ? list.first
        : list.firstWhere((c) => c.id == selectedId, orElse: () => list.first);

    final synced = allGrievances
        .where((g) => g.clientId == base.id && !g.needsSync)
        .toList(growable: false);

    if (synced.isEmpty) return base;

    final updatedWards = base.wards.map((ward) {
      final wardSynced = synced.where((g) => g.wardId == ward.id).toList();
      if (wardSynced.isEmpty) return ward;
      return WardReport(
        id: ward.id,
        name: ward.name,
        boothCount: ward.boothCount,
        outreachPercent: ward.outreachPercent,
        resolvedCount: ward.resolvedCount,
        pendingCount: ward.pendingCount + wardSynced.length,
        dominantSentiment: ward.dominantSentiment,
        topIssue: wardSynced.first.issueCategory,
      );
    }).toList(growable: false);

    return PoliticalClient(
      id: base.id,
      name: base.name,
      constituency: base.constituency,
      region: base.region,
      totalVoters: base.totalVoters,
      totalBooths: base.totalBooths,
      voterOutreachPercent: base.voterOutreachPercent,
      grievancesResolved: base.grievancesResolved,
      grievancesPending: base.grievancesPending + synced.length,
      sentiment: _mergeSentiment(base.sentiment, synced),
      wards: updatedWards,
    );
  });
});

SentimentBreakdown _mergeSentiment(
  SentimentBreakdown base,
  List<Grievance> synced,
) {
  final pos = base.positive +
      synced.where((g) => g.sentiment == SentimentType.positive).length;
  final neu = base.neutral +
      synced.where((g) => g.sentiment == SentimentType.neutral).length;
  final neg = base.negative +
      synced.where((g) => g.sentiment == SentimentType.negative).length;
  final total = pos + neu + neg;
  if (total == 0) return base;

  final pPct = ((pos / total) * 100).round();
  final nPct = ((neu / total) * 100).round();
  final negPct = (100 - pPct - nPct).clamp(0, 100);
  return SentimentBreakdown(positive: pPct, neutral: nPct, negative: negPct);
}

/// Synced field grievances belonging to the currently selected client.
final selectedClientSyncedGrievancesProvider = Provider<List<Grievance>>((ref) {
  final client = ref.watch(selectedClientProvider).valueOrNull;
  if (client == null) return const [];
  final all = ref.watch(grievanceListProvider).valueOrNull ?? const [];
  return all
      .where((g) => g.clientId == client.id && !g.needsSync)
      .toList(growable: false);
});

final filteredWardsProvider = Provider<List<WardReport>>((ref) {
  final client = ref.watch(selectedClientProvider).valueOrNull;
  if (client == null) return const [];

  final filter = ref.watch(wardFilterProvider);
  final query = ref.watch(wardSearchProvider).trim().toLowerCase();

  return client.wards.where((ward) {
    final matchesFilter = switch (filter) {
      WardFilter.all => true,
      WardFilter.positive => ward.dominantSentiment == 'positive',
      WardFilter.neutral => ward.dominantSentiment == 'neutral',
      WardFilter.negative => ward.dominantSentiment == 'negative',
      WardFilter.highPending => ward.pendingCount >= 20,
    };
    if (!matchesFilter) return false;
    if (query.isEmpty) return true;
    return ward.name.toLowerCase().contains(query) ||
        ward.topIssue.toLowerCase().contains(query);
  }).toList(growable: false);
});
