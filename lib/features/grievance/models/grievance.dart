import 'package:flutter/foundation.dart';

enum SentimentType {
  positive('positive', 'Positive'),
  neutral('neutral', 'Neutral'),
  negative('negative', 'Negative');

  const SentimentType(this.value, this.label);
  final String value, label;

  static SentimentType fromValue(String v) =>
      values.firstWhere((e) => e.value == v, orElse: () => neutral);
}

enum GrievanceSyncStatus {
  pending('pending'),
  synced('synced'),
  failed('failed');

  const GrievanceSyncStatus(this.value);
  final String value;

  static GrievanceSyncStatus fromValue(String v) =>
      values.firstWhere((e) => e.value == v, orElse: () => pending);
}

@immutable
class Grievance {
  const Grievance({
    required this.clientLocalId,
    required this.citizenName,
    required this.mobileNumber,
    required this.clientId,
    required this.clientName,
    required this.wardId,
    required this.wardName,
    required this.issueCategory,
    required this.sentiment,
    required this.notes,
    required this.syncStatus,
    required this.createdAt,
    this.photoPath,
    this.syncAttempts = 0,
    this.lastError,
  });

  factory Grievance.fromDb(Map<String, Object?> m) => Grievance(
    clientLocalId: m['client_local_id']! as String,
    citizenName: m['citizen_name']! as String,
    mobileNumber: m['mobile_number']! as String,
    clientId: m['client_id']! as String,
    clientName: m['client_name']! as String,
    wardId: m['ward_id']! as String,
    wardName: m['ward_name']! as String,
    issueCategory: m['issue_category']! as String,
    sentiment: SentimentType.fromValue(m['sentiment']! as String),
    photoPath: m['photo_path'] as String?,
    notes: m['notes']! as String,
    syncStatus: GrievanceSyncStatus.fromValue(m['sync_status']! as String),
    syncAttempts: (m['sync_attempts'] as int?) ?? 0,
    lastError: m['last_error'] as String?,
    createdAt: DateTime.parse(m['created_at']! as String),
  );

  final String clientLocalId, citizenName, mobileNumber, clientId, clientName;
  final String wardId, wardName, issueCategory, notes;
  final SentimentType sentiment;
  final GrievanceSyncStatus syncStatus;
  final String? photoPath, lastError;
  final int syncAttempts;
  final DateTime createdAt;

  bool get needsSync => syncStatus != GrievanceSyncStatus.synced;
  String get shortId =>
      clientLocalId.length <= 8 ? clientLocalId : clientLocalId.substring(0, 8);

  Map<String, Object?> toDb() => {
    'client_local_id': clientLocalId,
    'citizen_name': citizenName,
    'mobile_number': mobileNumber,
    'client_id': clientId,
    'client_name': clientName,
    'ward_id': wardId,
    'ward_name': wardName,
    'issue_category': issueCategory,
    'sentiment': sentiment.value,
    'photo_path': photoPath,
    'notes': notes,
    'sync_status': syncStatus.value,
    'sync_attempts': syncAttempts,
    'last_error': lastError,
    'created_at': createdAt.toIso8601String(),
  };

  Map<String, dynamic> toApiJson() => {
    'clientLocalId': clientLocalId,
    'citizenName': citizenName,
    'mobileNumber': mobileNumber,
    'clientId': clientId,
    'wardId': wardId,
    'issueCategory': issueCategory,
    'sentiment': sentiment.value,
    'photoPath': photoPath,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };
}
