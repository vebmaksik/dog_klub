import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';

class CompetitionsScreen extends StatefulWidget {
  const CompetitionsScreen({super.key});

  @override
  State<CompetitionsScreen> createState() => _CompetitionsScreenState();
}

class _CompetitionsScreenState extends State<CompetitionsScreen> {
  bool _loading = true;
  String? _error;
  List<_CompRow> _items = [];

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
      final records = await pb.collection('competitions').getFullList(sort: '-date');
      if (!mounted) return;
      setState(() {
        _items = records.map((r) {
          final rawParticipants = r.data['participants'];
          final participants = rawParticipants is List ? rawParticipants : [];
          
          DateTime parsedDate = DateTime.now();
          final dateStr = r.getStringValue('date');
          if (dateStr.isNotEmpty) {
            parsedDate = DateTime.tryParse(dateStr) ?? DateTime.now();
          }

          return _CompRow(
            id: r.id,
            title: r.getStringValue('title'),
            discipline: r.getStringValue('discipline'),
            date: parsedDate,
            participantCount: participants.length,
          );
        }).toList();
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Соревнования',
                  style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => context.go('/competitions/new'),
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          else if (_error != null)
            Center(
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
            )
          else if (_items.isEmpty)
            const Text('Соревнований нет', style: TextStyle(color: AppTheme.textMuted))
          else
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final c in _items)
                  SizedBox(
                    width: 340,
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.title, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text('Дисциплина: ${c.discipline.isEmpty ? '—' : c.discipline}',
                              style: const TextStyle(color: AppTheme.textMuted)),
                          Text(
                              'Дата: ${c.date.day.toString().padLeft(2, '0')}.'
                              '${c.date.month.toString().padLeft(2, '0')}.'
                              '${c.date.year}',
                              style: const TextStyle(color: AppTheme.textMuted)),
                          Text('Участников: ${c.participantCount}',
                              style: const TextStyle(color: AppTheme.textMuted)),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => context.go('/competitions/${c.id}/edit'),
                            icon: const Icon(Icons.edit, size: 18, color: AppTheme.accentSoft),
                            label: const Text('Изменить'),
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

class _CompRow {
  final String id;
  final String title;
  final String discipline;
  final DateTime date;
  final int participantCount;
  _CompRow({
    required this.id,
    required this.title,
    required this.discipline,
    required this.date,
    required this.participantCount,
  });
}