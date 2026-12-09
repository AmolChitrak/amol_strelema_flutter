import 'package:amol_strelema_flutter/core/theme.dart';
import 'package:amol_strelema_flutter/features/dashboard/dashboard_screen.dart';
import 'package:amol_strelema_flutter/features/dashboard/models/client_models.dart';
import 'package:amol_strelema_flutter/features/dashboard/providers/dashboard_providers.dart';
import 'package:amol_strelema_flutter/features/grievance/models/grievance.dart';
import 'package:amol_strelema_flutter/features/grievance/providers/grievance_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeGrievanceListNotifier extends GrievanceListNotifier {
  _FakeGrievanceListNotifier(this._items);
  final List<Grievance> _items;

  @override
  Future<List<Grievance>> build() async => _items;
}

void main() {
  const mockClients = [
    PoliticalClient(
      id: 'c1',
      name: 'Siddharth Shirole',
      constituency: 'Shivajinagar',
      region: 'Pune',
      totalVoters: 298450,
      totalBooths: 284,
      voterOutreachPercent: 78.4,
      grievancesResolved: 412,
      grievancesPending: 64,
      sentiment: SentimentBreakdown(positive: 64, neutral: 23, negative: 13),
      wards: [
        WardReport(
          id: 'w1',
          name: 'Ward 12 — Shivajinagar Gaothan',
          boothCount: 58,
          outreachPercent: 82.5,
          resolvedCount: 108,
          pendingCount: 14,
          dominantSentiment: 'positive',
          topIssue: 'Water Supply',
        ),
      ],
    ),
    PoliticalClient(
      id: 'c2',
      name: 'Ravindra Chavan',
      constituency: 'Dombivli',
      region: 'Thane / MMR',
      totalVoters: 342700,
      totalBooths: 310,
      voterOutreachPercent: 79.6,
      grievancesResolved: 476,
      grievancesPending: 71,
      sentiment: SentimentBreakdown(positive: 63, neutral: 24, negative: 13),
      wards: [
        WardReport(
          id: 'w2',
          name: 'Dombivli East — Phadke Road',
          boothCount: 86,
          outreachPercent: 83.4,
          resolvedCount: 142,
          pendingCount: 16,
          dominantSentiment: 'positive',
          topIssue: 'Roads & Drainage',
        ),
      ],
    ),
  ];

  testWidgets('switching client updates profile, KPIs, and wards', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final syncedGrievance = Grievance(
      clientLocalId: 'local-12345678',
      citizenName: 'Amit Patil',
      mobileNumber: '9876543210',
      clientId: 'c2',
      clientName: 'Ravindra Chavan',
      wardId: 'w2',
      wardName: 'Dombivli East — Phadke Road',
      issueCategory: 'Electricity',
      sentiment: SentimentType.negative,
      notes: 'Streetlight outage near station road.',
      syncStatus: GrievanceSyncStatus.synced,
      createdAt: DateTime(2026, 12, 9),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clientsProvider.overrideWith((_) async => mockClients),
          grievanceListProvider.overrideWith(
            () => _FakeGrievanceListNotifier([syncedGrievance]),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shivajinagar (Pune)'), findsOneWidget);
    expect(find.text('412 / 64'), findsOneWidget);

    final chip2 = find.byKey(const ValueKey('client_chip_c2'));
    await tester.ensureVisible(chip2);
    await tester.tap(chip2);
    await tester.pumpAndSettle();

    // Synced grievance updates client pending count (71 -> 72), ward pending (16 -> 17),
    // ward top issue (Electricity), and appears under Synced Field Reports.
    expect(find.text('Dombivli (Thane / MMR)'), findsOneWidget);
    expect(find.text('476 / 72'), findsOneWidget);
    expect(find.text('Pending: 17'), findsOneWidget);
    expect(find.textContaining('Top: Electricity'), findsOneWidget);
    expect(find.text('Amit Patil • Electricity'), findsOneWidget);
  });
}
