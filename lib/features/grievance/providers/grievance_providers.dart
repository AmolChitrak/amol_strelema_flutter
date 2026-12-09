import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/core_providers.dart';
import '../models/grievance.dart';
import '../repository/grievance_repository.dart';

final grievanceRepositoryProvider = Provider<GrievanceRepository>(
  (ref) => GrievanceRepository(appDatabase: ref.watch(appDatabaseProvider)),
);

class GrievanceListNotifier extends AsyncNotifier<List<Grievance>> {
  static const _uuid = Uuid();

  @override
  Future<List<Grievance>> build() =>
      ref.watch(grievanceRepositoryProvider).getAll();

  Future<Grievance> addGrievance({
    required String citizenName,
    required String mobileNumber,
    required String clientId,
    required String clientName,
    required String wardId,
    required String wardName,
    required String issueCategory,
    required SentimentType sentiment,
    required String notes,
    String? photoPath,
  }) async {
    final grievance = Grievance(
      clientLocalId: _uuid.v4(),
      citizenName: citizenName.trim(),
      mobileNumber: mobileNumber.trim(),
      clientId: clientId,
      clientName: clientName,
      wardId: wardId,
      wardName: wardName,
      issueCategory: issueCategory,
      sentiment: sentiment,
      photoPath: photoPath,
      notes: notes.trim(),
      syncStatus: GrievanceSyncStatus.pending,
      createdAt: DateTime.now(),
    );

    await ref.read(grievanceRepositoryProvider).save(grievance);
    await refresh();
    return grievance;
  }

  Future<void> refresh() async {
    state = AsyncData(await ref.read(grievanceRepositoryProvider).getAll());
  }
}

final grievanceListProvider =
    AsyncNotifierProvider<GrievanceListNotifier, List<Grievance>>(
      GrievanceListNotifier.new,
    );

final pendingGrievanceCountProvider = Provider<int>((ref) {
  final items = ref.watch(grievanceListProvider).valueOrNull ?? const [];
  return items.where((g) => g.needsSync).length;
});
