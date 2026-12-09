import 'dart:async';

import 'package:amol_strelema_flutter/core/database/app_database.dart';
import 'package:amol_strelema_flutter/core/network/connectivity_service.dart';
import 'package:amol_strelema_flutter/core/network/dio_client.dart';
import 'package:amol_strelema_flutter/core/providers/core_providers.dart';
import 'package:amol_strelema_flutter/features/grievance/models/grievance.dart';
import 'package:amol_strelema_flutter/features/grievance/providers/grievance_providers.dart';
import 'package:amol_strelema_flutter/features/sync_queue/providers/sync_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeConnectivity extends ConnectivityService {
  _FakeConnectivity({required this.online});
  bool online;
  final _ctrl = StreamController<bool>.broadcast();

  @override
  Future<bool> isConnected() async => online;

  @override
  Stream<bool> get onChanged => _ctrl.stream;

  void dispose() => _ctrl.close();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase db;
  late _FakeConnectivity connectivity;
  late DioClient dioClient;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(customPath: inMemoryDatabasePath);
    connectivity = _FakeConnectivity(online: true);
    dioClient = DioClient(latency: Duration.zero);
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        connectivityServiceProvider.overrideWithValue(connectivity),
        dioClientProvider.overrideWithValue(dioClient),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    connectivity.dispose();
    await db.close();
  });

  test('saves offline, syncs when online, and prevents duplicates', () async {
    connectivity.online = false;

    final saved = await container.read(grievanceListProvider.notifier).addGrievance(
      citizenName: 'Meera Joshi',
      mobileNumber: '9822012345',
      clientId: 'client_siddharth_shirole',
      clientName: 'Siddharth Shirole',
      wardId: 'ward_sn_01',
      wardName: 'Ward 12 — Shivajinagar Gaothan',
      issueCategory: 'Water Supply',
      sentiment: SentimentType.negative,
      notes: 'Low water pressure in lane 4 since morning.',
    );

    expect(saved.syncStatus, GrievanceSyncStatus.pending);
    await container.read(syncQueueProvider.notifier).syncAllPending();
    expect(container.read(syncQueueProvider).error, contains('offline'));

    connectivity.online = true;
    await container.read(syncQueueProvider.notifier).syncAllPending();

    final list = await container.read(grievanceListProvider.future);
    expect(list.single.syncStatus, GrievanceSyncStatus.synced);
    expect(dioClient.syncedServerIds, {saved.clientLocalId});

    // Second sync skips already-synced records
    await container.read(syncQueueProvider.notifier).syncAllPending();
    expect(dioClient.syncedServerIds.length, 1);
  });

  test('marks failed on API error and recovers on retry', () async {
    dioClient.simulateFailure = true;

    await container.read(grievanceListProvider.notifier).addGrievance(
      citizenName: 'Vikram Pawar',
      mobileNumber: '9765432109',
      clientId: 'client_ravindra_chavan',
      clientName: 'Ravindra Chavan',
      wardId: 'ward_dm_01',
      wardName: 'Dombivli East',
      issueCategory: 'Roads & Drainage',
      sentiment: SentimentType.neutral,
      notes: 'Drain cover broken near station road.',
    );

    await container.read(syncQueueProvider.notifier).syncAllPending();
    final failed = (await container.read(grievanceListProvider.future)).single;
    expect(failed.syncStatus, GrievanceSyncStatus.failed);
    expect(failed.syncAttempts, 1);

    dioClient.simulateFailure = false;
    await container.read(syncQueueProvider.notifier).retryItem(failed);

    final synced = (await container.read(grievanceListProvider.future)).single;
    expect(synced.syncStatus, GrievanceSyncStatus.synced);
  });
}
