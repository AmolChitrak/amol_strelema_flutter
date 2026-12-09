import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/client_models.dart';

class ClientSwitcherBar extends StatelessWidget {
  const ClientSwitcherBar({
    super.key,
    required this.clients,
    required this.selectedId,
    required this.onSelected,
  });

  final List<PoliticalClient> clients;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: clients.length,
        itemBuilder: (_, i) {
          final c = clients[i];
          final active = c.id == selectedId;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: ValueKey('client_chip_${c.id}'),
              selected: active,
              showCheckmark: false,
              selectedColor: AppTheme.primary,
              avatar: CircleAvatar(
                backgroundColor: active ? Colors.white24 : AppTheme.border,
                child: Text(c.initials, style: TextStyle(fontSize: 10, color: active ? Colors.white : AppTheme.primary)),
              ),
              label: Text(
                c.name,
                style: TextStyle(fontSize: 12.5, color: active ? Colors.white : null, fontWeight: FontWeight.w600),
              ),
              onSelected: (_) => onSelected(c.id),
            ),
          );
        },
      ),
    );
  }
}

class ClientProfileCard extends StatelessWidget {
  const ClientProfileCard({super.key, required this.client});

  static final _numberFormat = NumberFormat.decimalPattern('en_IN');
  final PoliticalClient client;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(client.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(client.fullLocation, style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stat('Voters', _numberFormat.format(client.totalVoters)),
              _stat('Booths', _numberFormat.format(client.totalBooths)),
              _stat('Wards', '${client.wards.length}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String val) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
    ],
  );
}

class SentimentCard extends StatelessWidget {
  const SentimentCard({super.key, required this.sentiment});

  final SentimentBreakdown sentiment;

  @override
  Widget build(BuildContext context) {
    final pos = sentiment.positive < 0 ? 0 : sentiment.positive;
    final neu = sentiment.neutral < 0 ? 0 : sentiment.neutral;
    final neg = sentiment.negative < 0 ? 0 : sentiment.negative;
    final total = pos + neu + neg;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sentiment Breakdown', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 9,
                child: total == 0
                    ? const ColoredBox(color: AppTheme.border)
                    : Row(
                        children: [
                          if (pos > 0) Expanded(flex: pos, child: const ColoredBox(color: AppTheme.positive)),
                          if (neu > 0) Expanded(flex: neu, child: const ColoredBox(color: AppTheme.neutral)),
                          if (neg > 0) Expanded(flex: neg, child: const ColoredBox(color: AppTheme.negative)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text('Positive $pos%', style: const TextStyle(fontSize: 12, color: AppTheme.positive, fontWeight: FontWeight.w600)),
                Text('Neutral $neu%', style: const TextStyle(fontSize: 12, color: AppTheme.neutral, fontWeight: FontWeight.w600)),
                Text('Negative $neg%', style: const TextStyle(fontSize: 12, color: AppTheme.negative, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WardCard extends StatelessWidget {
  const WardCard({super.key, required this.ward});

  final WardReport ward;

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = switch (ward.dominantSentiment) {
      'positive' => ('Positive', AppTheme.positive, AppTheme.positiveBg),
      'negative' => ('Needs Attention', AppTheme.negative, AppTheme.negativeBg),
      _ => ('Neutral', AppTheme.neutral, AppTheme.neutralBg),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(ward.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700))),
                StatusBadge(label: label, fg: fg, bg: bg),
              ],
            ),
            const SizedBox(height: 4),
            Text('${ward.boothCount} booths • Top: ${ward.topIssue}', style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text('Outreach: ${ward.outreachPercent.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primary)),
                Text('Resolved: ${ward.resolvedCount}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.positive)),
                Text('Pending: ${ward.pendingCount}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.accent)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
