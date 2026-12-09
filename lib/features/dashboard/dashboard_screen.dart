import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/widgets/common_widgets.dart';
import 'providers/dashboard_providers.dart';
import 'widgets/dashboard_widgets.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
    Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);
    final client = ref.watch(selectedClientProvider).valueOrNull;
    final activeFilter = ref.watch(wardFilterProvider);
    final wards = ref.watch(filteredWardsProvider);
    final syncedReports = ref.watch(selectedClientSyncedGrievancesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: clientsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StatePlaceholder(
          icon: Icons.error_outline,
          title: 'Failed to load clients',
          message: '$e',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(clientsProvider),
        ),
        data: (clients) {
          if (clients.isEmpty || client == null) {
            return const StatePlaceholder(
              icon: Icons.groups_outlined,
              title: 'No Clients',
              message: 'No constituency profiles available.',
            );
          }

          return Column(
            children: [
              ClientSwitcherBar(
                clients: clients,
                selectedId: client.id,
                onSelected: (id) {
                  ref.read(selectedClientIdProvider.notifier).state = id;
                  ref.read(wardFilterProvider.notifier).state = WardFilter.all;
                  ref.read(wardSearchProvider.notifier).state = '';
                  _searchCtrl.clear();
                },
              ),
              const Divider(height: 1),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClientProfileCard(client: client),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: KpiCard(
                                    title: 'Voter Outreach',
                                    value: '${client.voterOutreachPercent.toStringAsFixed(1)}%',
                                    subtitle: '${client.totalBooths} booths',
                                    icon: Icons.campaign_outlined,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: KpiCard(
                                    title: 'Resolved / Pending',
                                    value: '${client.grievancesResolved} / ${client.grievancesPending}',
                                    subtitle: '${client.resolutionRate.toStringAsFixed(0)}% resolved',
                                    icon: Icons.task_alt_rounded,
                                    color: AppTheme.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SentimentCard(sentiment: client.sentiment),
                            if (syncedReports.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                'Synced Field Reports (${syncedReports.length})',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 8),
                              ...syncedReports.take(3).map(
                                (g) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Card(
                                    child: ListTile(
                                      dense: true,
                                      title: Text(
                                        '${g.citizenName} • ${g.issueCategory}',
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      subtitle: Text(
                                        '${g.wardName}\n${g.notes}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: const StatusBadge(
                                        label: 'Synced',
                                        fg: AppTheme.synced,
                                        bg: AppTheme.syncedBg,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Text(
                              'Ward Reports (${wards.length}/${client.wards.length})',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _searchCtrl,
                              onChanged: (v) => ref.read(wardSearchProvider.notifier).state = v,
                              decoration: const InputDecoration(
                                hintText: 'Search ward or issue...',
                                prefixIcon: Icon(Icons.search),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 36,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: WardFilter.values.length,
                                itemBuilder: (_, i) {
                                  final f = WardFilter.values[i];
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: FilterChip(
                                      selected: f == activeFilter,
                                      label: Text(f.label),
                                      onSelected: (_) => ref.read(wardFilterProvider.notifier).state = f,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (wards.isEmpty)
                      SliverToBoxAdapter(
                        child: StatePlaceholder(
                          icon: Icons.filter_list_off,
                          title: 'No Matching Wards',
                          message: 'Try another filter or search term.',
                          actionLabel: 'Reset',
                          onAction: () {
                            _searchCtrl.clear();
                            ref.read(wardSearchProvider.notifier).state = '';
                            ref.read(wardFilterProvider.notifier).state = WardFilter.all;
                          },
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                        sliver: SliverList.separated(
                          itemCount: wards.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, i) => WardCard(ward: wards[i]),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
