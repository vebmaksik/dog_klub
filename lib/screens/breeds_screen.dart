import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/breed.dart';
import '../models/page_result.dart';
import '../repositories/persistent_repositories.dart';

class BreedsScreen extends StatefulWidget {
  const BreedsScreen({super.key});

  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  final _searchController = TextEditingController();
  PageResult<Breed> _result = PageResult.empty();
  final Set<int> _selected = {};
  bool _loading = true;
  int _page = 1;
  static const _size = 10;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<PersistentBreedRepository>();
    final result = await repo.find(_searchController.text, _page, _size);
    if (!mounted) return;
    setState(() {
      _result = result;
      _selected.clear();
      _loading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        content: Text('Будет удалено пород: ${_selected.length}'),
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
    final repo = context.read<PersistentBreedRepository>();
    await repo.deleteMany(_selected.toList());
    _selected.clear();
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
              Text('Породы', style: Theme.of(context).textTheme.headlineSmall),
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
                  await context.push('/breeds/new');
                  if (!mounted) return;
                  await _load();
                },
                icon: const Icon(Icons.add),
                label: const Text('Добавить'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Поиск по названию или группе',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (_) {
                _page = 1;
                _load();
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.accent),
                  )
                : _result.items.isEmpty
                ? const Center(
                    child: Text(
                      'Пород не найдено',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                : ListView.separated(
                    itemCount: _result.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final b = _result.items[index];
                      return GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selected.contains(b.id),
                              onChanged: (_) => _toggle(b.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Группа: ${b.group}',
                                    style: const TextStyle(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await context.push('/breeds/${b.id}/edit');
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
                          ],
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Всего: ${_result.total}',
                style: const TextStyle(color: AppTheme.textMuted),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: _result.hasPrevious
                    ? () {
                        _page = _result.page - 1;
                        _load();
                      }
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${_result.page} / ${_result.totalPages}',
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
              IconButton(
                onPressed: _result.hasNext
                    ? () {
                        _page = _result.page + 1;
                        _load();
                      }
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
