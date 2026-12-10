import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/competition_entry.dart';
import '../state/competition_list_notifier.dart';

class CompetitionsScreen extends StatelessWidget {
  const CompetitionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.watch<CompetitionListNotifier>();
    final venueById = {for (final v in seedVenues) v.id: v.name};
    final dogById = {for (final d in seedDogs) d.id: d.name};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Соревнования',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => context.go('/competitions/new'),
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (n.loading)
            const Center(
              child: CircularProgressIndicator(color: AppTheme.accent),
            )
          else
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final c in n.result)
                  SizedBox(
                    width: 340,
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Дисциплина: ${c.discipline}',
                            style: const TextStyle(color: AppTheme.textMuted),
                          ),
                          Text(
                            'Площадка: ${venueById[c.venueId] ?? '—'}',
                            style: const TextStyle(color: AppTheme.textMuted),
                          ),
                          Text(
                            'Дата: ${c.date.day.toString().padLeft(2, '0')}.'
                            '${c.date.month.toString().padLeft(2, '0')}.'
                            '${c.date.year}',
                            style: const TextStyle(color: AppTheme.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                onPressed: () =>
                                    context.go('/competitions/${c.id}/edit'),
                                icon: const Icon(
                                  Icons.edit,
                                  size: 18,
                                  color: AppTheme.accentSoft,
                                ),
                                label: const Text('Изменить'),
                              ),
                              OutlinedButton(
                                onPressed: () => n.toggleEntries(c.id),
                                child: Text(
                                  n.isExpanded(c.id)
                                      ? 'Скрыть участников'
                                      : 'Участники',
                                ),
                              ),
                            ],
                          ),
                          if (n.isExpanded(c.id) &&
                              n.entries[c.id] != null) ...[
                            const SizedBox(height: 8),
                            for (final e in n.entries[c.id]!)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${dogById[e.dogId] ?? 'Собака ${e.dogId}'} — '
                                        '${_statusLabel(e.status)}',
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (e.place != null)
                                      Text(
                                        '${e.place} место',
                                        style: const TextStyle(
                                          color: AppTheme.accent,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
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

  String _statusLabel(EntryStatus s) => switch (s) {
    EntryStatus.pending => 'ожидает',
    EntryStatus.approved => 'подтверждена',
    EntryStatus.rejected => 'отклонена',
    EntryStatus.completed => 'завершена',
  };
}
