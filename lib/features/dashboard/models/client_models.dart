import 'package:flutter/foundation.dart';

@immutable
class SentimentBreakdown {
  const SentimentBreakdown({required this.positive, required this.neutral, required this.negative});

  factory SentimentBreakdown.fromJson(Map<String, dynamic> j) => SentimentBreakdown(
    positive: (j['positive'] as num).toInt(),
    neutral: (j['neutral'] as num).toInt(),
    negative: (j['negative'] as num).toInt(),
  );

  final int positive, neutral, negative;
}

@immutable
class WardReport {
  const WardReport({
    required this.id,
    required this.name,
    required this.boothCount,
    required this.outreachPercent,
    required this.resolvedCount,
    required this.pendingCount,
    required this.dominantSentiment,
    required this.topIssue,
  });

  factory WardReport.fromJson(Map<String, dynamic> j) => WardReport(
    id: j['id'] as String,
    name: j['name'] as String,
    boothCount: (j['boothCount'] as num).toInt(),
    outreachPercent: (j['outreachPercent'] as num).toDouble(),
    resolvedCount: (j['resolvedCount'] as num).toInt(),
    pendingCount: (j['pendingCount'] as num).toInt(),
    dominantSentiment: j['dominantSentiment'] as String,
    topIssue: j['topIssue'] as String,
  );

  final String id, name, dominantSentiment, topIssue;
  final int boothCount, resolvedCount, pendingCount;
  final double outreachPercent;
}

@immutable
class PoliticalClient {
  const PoliticalClient({
    required this.id,
    required this.name,
    required this.constituency,
    required this.region,
    required this.totalVoters,
    required this.totalBooths,
    required this.voterOutreachPercent,
    required this.grievancesResolved,
    required this.grievancesPending,
    required this.sentiment,
    required this.wards,
  });

  factory PoliticalClient.fromJson(Map<String, dynamic> j) => PoliticalClient(
    id: j['id'] as String,
    name: j['name'] as String,
    constituency: j['constituency'] as String,
    region: j['region'] as String,
    totalVoters: (j['totalVoters'] as num).toInt(),
    totalBooths: (j['totalBooths'] as num).toInt(),
    voterOutreachPercent: (j['voterOutreachPercent'] as num).toDouble(),
    grievancesResolved: (j['grievancesResolved'] as num).toInt(),
    grievancesPending: (j['grievancesPending'] as num).toInt(),
    sentiment: SentimentBreakdown.fromJson(j['sentiment'] as Map<String, dynamic>),
    wards: (j['wards'] as List).map((e) => WardReport.fromJson(e as Map<String, dynamic>)).toList(),
  );

  final String id, name, constituency, region;
  final int totalVoters, totalBooths, grievancesResolved, grievancesPending;
  final double voterOutreachPercent;
  final SentimentBreakdown sentiment;
  final List<WardReport> wards;

  String get fullLocation => '$constituency ($region)';
  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();
  double get resolutionRate {
    final total = grievancesResolved + grievancesPending;
    return total == 0 ? 0 : (grievancesResolved / total) * 100;
  }
}
