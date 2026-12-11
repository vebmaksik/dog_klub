import 'package:flutter/material.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';

class TrainingScreen extends StatefulWidget {
  const TrainingScreen({super.key});

  @override
  State<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  bool _loading = true;
  String? _error;
  List<_GroupRow> _groups = [];
  Map<String, String> _venues = {};
  Map<String, List<_LessonRow>> _lessons = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final venues = await pb.collection('venues').getFullList(sort: 'name');
      final groups = await pb.collection('groups').getFullList(sort: 'name');
      final lessons = await pb.collection('lessons').getFullList(sort: 'scheduledAt');
      if (!mounted) return;
      setState(() {
        _venues = {for (final v in venues) v.id: v.getStringValue('name')};
        _groups = groups
            .map((g) => _GroupRow(
                  id: g.id,
                  name: g.getStringValue('name'),
                  venueId: g.getStringValue('venue'),
                  level: g.getStringValue('level'),
                  maxDogs: g.getIntValue('maxDogs'),
                ))
            .toList();
        _lessons = {};
        for (final l in lessons) {
          final gid = l.getStringValue('group');
          _lessons.putIfAbsent(gid, () => []).add(_LessonRow(
                topic: l.getStringValue('topic'),
                scheduledAt: l.get<DateTime>('scheduledAt').toLocal(),
              ));
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Ошибка загрузки: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.accent));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: AppTheme.danger)),
            const SizedBox(height: 12),
            FilledButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить')),
          ],
        ),
      );
    }
    if (_groups.isEmpty) {
      return const Center(
          child: Text('Групп нет', style: TextStyle(color: AppTheme.textMuted)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Группы и занятия',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final g in _groups)
                SizedBox(
                  width: 320,
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.name,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text('Площадка: ${_venues[g.venueId] ?? '—'}',
                            style:
                                const TextStyle(color: AppTheme.textMuted)),
                        Text('Уровень: ${g.level}',
                            style:
                                const TextStyle(color: AppTheme.textMuted)),
                        Text('Максимум собак: ${g.maxDogs}',
                            style:
                                const TextStyle(color: AppTheme.textMuted)),
                        const SizedBox(height: 8),
                        Text('Занятия',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 4),
                        if ((_lessons[g.id] ?? []).isEmpty)
                          const Text('Занятий пока нет',
                              style: TextStyle(color: AppTheme.textMuted))
                        else
                          for (final l in _lessons[g.id]!)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.event,
                                      size: 16, color: AppTheme.accent),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${l.topic} — '
                                      '${l.scheduledAt.day.toString().padLeft(2, '0')}.'
                                      '${l.scheduledAt.month.toString().padLeft(2, '0')}.'
                                      '${l.scheduledAt.year} '
                                      '${l.scheduledAt.hour.toString().padLeft(2, '0')}:'
                                      '${l.scheduledAt.minute.toString().padLeft(2, '0')}',
                                      style: const TextStyle(
                                          color: AppTheme.textPrimary),
                                    ),
                                  ),
                                ],
                              ),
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

class _GroupRow {
  final String id;
  final String name;
  final String venueId;
  final String level;
  final int maxDogs;
  _GroupRow({
    required this.id,
    required this.name,
    required this.venueId,
    required this.level,
    required this.maxDogs,
  });
}

class _LessonRow {
  final String topic;
  final DateTime scheduledAt;
  _LessonRow({required this.topic, required this.scheduledAt});
}