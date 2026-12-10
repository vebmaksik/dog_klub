import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Группы и занятия',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final g in n.groups)
                SizedBox(
                  width: 300,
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
                          'Уровень: ${g.level}',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        Text(
                          'Максимум собак: ${g.maxDogs}',
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => n.selectGroup(
                            n.selectedGroupId == g.id ? null : g.id,
                          ),
                          child: Text(
                            n.selectedGroupId == g.id
                                ? 'Показать все занятия'
                                : 'Занятия группы',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Занятия', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (n.lessons.isEmpty)
            const Text(
              'Нет занятий по выбранному фильтру',
              style: TextStyle(color: AppTheme.textMuted),
            )
          else
            Column(
              children: [
                for (final l in n.lessons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.event, color: AppTheme.accent),
                          const SizedBox(width: 12),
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
                          Text(
                            '${l.durationMinutes} мин',
                            style: const TextStyle(color: AppTheme.textMuted),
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
