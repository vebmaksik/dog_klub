import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/training_group.dart';
import '../repositories/persistent_repositories.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  List<TrainingGroup> _items = [];
  final Set<int> _selected = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<PersistentGroupRepository>();
    final items = await repo.all();
    if (!mounted) return;
    setState(() {
      _items = items;
      _selected.removeWhere((id) => !_items.any((g) => g.id == id));
      _loading = false;
    });
  }

  void _toggle(int id) {
    setState(() {
      _selected.contains(id) ? _selected.remove(id) : _selected.add(id);
    });
  }

  Future<void> _deleteMany() async {
    if (_selected.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить выбранные?'),
        content: Text('Будет удалено групп: ${_selected.length}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = context.read<PersistentGroupRepository>();
    await repo.deleteMany(_selected.toList());
    _selected.clear();
    await _load();
  }

  Future<void> _delete(TrainingGroup g) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить группу?'),
        content: Text('Группа «${g.name}» будет удалена.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = context.read<PersistentGroupRepository>();
    await repo.delete(g.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final venueRepo = context.read<PersistentVenueRepository>();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Группы', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              if (_selected.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: _deleteMany,
                  icon: const Icon(Icons.delete_sweep, color: AppTheme.danger),
                  label: Text(
                    'Удалить выбранные (${_selected.length})',
                    style: const TextStyle(color: AppTheme.danger),
                  ),
                ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () async {
                  await context.push('/groups/new');
                  if (!mounted) return;
                  await _load();
                },
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.accent),
                  )
                : ListView.separated(
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final g = _items[index];
                      return GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selected.contains(g.id),
                              onChanged: (_) => _toggle(g.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  FutureBuilder(
                                    future: venueRepo.byId(g.venueId),
                                    builder: (context, snap) {
                                      final v = snap.data;
                                      return Text(
                                        'Площадка: ${v?.name ?? '—'} · '
                                        'уровень: ${g.level} · '
                                        'до ${g.maxDogs} собак',
                                        style: const TextStyle(
                                          color: AppTheme.textMuted,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await context.push('/groups/${g.id}/edit');
                                if (!mounted) return;
                                await _load();
                              },
                              icon: const Icon(
                                Icons.edit,
                                size: 18,
                                color: AppTheme.accentSoft,
                              ),
                              label: const Text('Изменить'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () => _delete(g),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppTheme.danger,
                              ),
                              label: const Text(
                                'Удалить',
                                style: TextStyle(color: AppTheme.danger),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
