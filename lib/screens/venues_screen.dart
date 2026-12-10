import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/venue.dart';
import '../repositories/persistent_repositories.dart';

class VenuesScreen extends StatefulWidget {
  const VenuesScreen({super.key});

  @override
  State<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends State<VenuesScreen> {
  List<Venue> _items = [];
  final Set<int> _selected = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<PersistentVenueRepository>();
    final items = await repo.all();
    if (!mounted) return;
    setState(() {
      _items = items;
      _selected.removeWhere((id) => !_items.any((v) => v.id == id));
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
    final venueRepo = context.read<PersistentVenueRepository>();
    final blocked = <String>[];
    for (final id in _selected) {
      final venue = _items.firstWhere((v) => v.id == id);
      final groups = await venueRepo.countGroups(id);
      if (groups > 0) blocked.add('${venue.name} ($groups групп)');
    }
    if (!mounted) return;
    if (blocked.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Удаление невозможно'),
          content: Text(
            'Нельзя удалить площадки со связанными группами:\n'
            '${blocked.join('\n')}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Понятно'),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить выбранные?'),
        content: Text('Будет удалено площадок: ${_selected.length}'),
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
    await venueRepo.deleteMany(_selected.toList());
    _selected.clear();
    await _load();
  }

  Future<void> _delete(Venue v) async {
    final venueRepo = context.read<PersistentVenueRepository>();
    final groups = await venueRepo.countGroups(v.id);
    if (!mounted) return;
    if (groups > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Удаление невозможно'),
          content: Text(
            'На площадке «${v.name}» есть $groups связанных групп. '
            'Сначала удалите или перенесите их.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Понятно'),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить площадку?'),
        content: Text('Площадка «${v.name}» будет удалена.'),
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
    await venueRepo.delete(v.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Площадки',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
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
                  await context.push('/venues/new');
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
                      final v = _items[index];
                      return GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selected.contains(v.id),
                              onChanged: (_) => _toggle(v.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${v.address} · ${v.surface}',
                                    style: const TextStyle(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  Text(
                                    'Вместимость: ${v.capacity}',
                                    style: const TextStyle(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await context.push('/venues/${v.id}/edit');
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
                              onPressed: () => _delete(v),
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
