import 'package:cats_offline/data/models/daily_cat.dart';
import 'package:flutter/material.dart';

class DailyCatDateHeader extends StatelessWidget {
  final DailyCat dailyCat;

  const DailyCatDateHeader({
    super.key,
    required this.dailyCat,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Column(
        children: [
          const Icon(Icons.calendar_today, size: 32),
          const SizedBox(height: 8),
          Text(
            dailyCat.formattedDateTime,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            dailyCat.dateLabel,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
