import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/page_result.dart';
import '../models/user.dart';
import '../repositories/persistent_repositories.dart';

class OwnersScreen extends StatefulWidget {
  const OwnersScreen({super.key});

  @override
  State<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends State<OwnersScreen> {
  final _searchController = TextEditingController();
  PageResult<User> _result = PageResult.empty();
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
    final repo = context.read<PersistentOwnerRepository>();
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
    final ownerRepo = context.read<PersistentOwnerRepository>();
    final blocked = <String>[];
    for (final id in _selected) {
      final owner = _result.items.firstWhere((u) => u.id == id);
      final dogs = await ownerRepo.countDogs(id);
      if (dogs > 0) blocked.add('${owner.fullName} ($dogs собак)');
    }
    if (!mounted) return;
    if (blocked.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Удаление невозможно'),
          content: Text(
            'Нельзя удалить владельцев со связанными собаками:\n'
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
        content: Text('Будет удалено владельцев: ${_selected.length}'),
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
    await ownerRepo.deleteMany(_selected.toList());
    _selected.clear();
    await _load();
  }

  Future<void> _delete(User u) async {
    final ownerRepo = context.read<PersistentOwnerRepository>();
    final dogsCount = await ownerRepo.countDogs(u.id);
    if (!mounted) return;
    if (dogsCount > 0) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Удаление невозможно'),
          content: Text(
            'У владельца ${u.fullName} есть $dogsCount '
            'связанных собак. Сначала удалите или переназначьте их.',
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
        title: const Text('Удалить владельца?'),
        content: Text('Владелец «${u.fullName}» будет удалён.'),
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
    await ownerRepo.delete(u.id);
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
                'Владельцы',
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
                  await context.push('/owners/new');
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
                labelText: 'Поиск по ФИО или почте',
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
                      'Владельцев не найдено',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                : ListView.separated(
                    itemCount: _result.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final u = _result.items[index];
                      return GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _selected.contains(u.id),
                              onChanged: (_) => _toggle(u.id),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    u.fullName,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    u.email,
                                    style: const TextStyle(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                await context.push('/owners/${u.id}/edit');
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
                              onPressed: () => _delete(u),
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
