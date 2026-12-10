import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../state/training_list_notifier.dart';

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.watch<TrainingListNotifier>();
    if (n.loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.accent),
      );
    }

    final venueById = {for (final v in n.venues) v.id: v.name};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Группы и занятия',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              DropdownButton<int?>(
                value: n.selectedVenueId,
                hint: const Text('Все площадки'),
                dropdownColor: AppTheme.surfaceAlt,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Все площадки'),
                  ),
                  for (final v in n.venues)
                    DropdownMenuItem(value: v.id, child: Text(v.name)),
                ],
                onChanged: (id) => n.selectVenue(id),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final g in n.groups)
                SizedBox(
                  width: 320,
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Площадка: ${venueById[g.venueId] ?? '—'}',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        Text(
                          'Уровень: ${g.level}',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        Text(
                          'Максимум собак: ${g.maxDogs}',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Занятия',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        for (final l in seedLessons.where(
                          (l) => l.groupId == g.id,
                        ))
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.event,
                                  size: 16,
                                  color: AppTheme.accent,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${l.topic} — '
                                    '${l.scheduledAt.day.toString().padLeft(2, '0')}.'
                                    '${l.scheduledAt.month.toString().padLeft(2, '0')}.'
                                    '${l.scheduledAt.year} '
                                    '${l.scheduledAt.hour.toString().padLeft(2, '0')}:00',
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (seedLessons.where((l) => l.groupId == g.id).isEmpty)
                          const Text(
                            'Занятий пока нет',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
