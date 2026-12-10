import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../models/instructor.dart';
import '../repositories/api_repositories.dart';

class InstructorsScreen extends StatefulWidget {
  const InstructorsScreen({super.key});

  @override
  State<InstructorsScreen> createState() => _InstructorsScreenState();
}

class _InstructorsScreenState extends State<InstructorsScreen> {
  List<Instructor> _items = [];
  final Set<int> _selected = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    final repo = context.read<ApiInstructorRepository>();
    try {
      final items = await repo.all();
      if (!mounted) return;
      setState(() {
        _items = items;
        _selected.removeWhere((id) => !_items.any((i) => i.id == id));
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggle(int id) { setState(() { _selected.contains(id) ? _selected.remove(id) : _selected.add(id); }); }

  Future<void> _deleteMany() async {
    if (_selected.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить выбранные?'),
        content: Text('Будет удалено инструкторов: ${_selected.length}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Удалить')),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = context.read<ApiInstructorRepository>();
    await repo.deleteMany(_selected.toList());
    _selected.clear();
    await _load();
  }

  Future<void> _delete(Instructor i) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить инструктора?'),
        content: const Text('Инструктор будет удалён.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Удалить')),
        ],
      ),
    );
    if (confirmed != true) return;
    final repo = context.read<ApiInstructorRepository>();
    await repo.delete(i.id);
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
              Text('Инструкторы', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              if (_selected.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: _deleteMany,
                  icon: const Icon(Icons.delete_sweep, color: AppTheme.danger),
                  label: Text('Удалить выбранные (${_selected.length})', style: const TextStyle(color: AppTheme.danger)),
                ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () async {
                  await context.push('/instructors/new');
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
                ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.danger)),
                            const SizedBox(height: 12),
                            FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Повторить')),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final i = _items[index];
                          return GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Checkbox(value: _selected.contains(i.id), onChanged: (_) => _toggle(i.id)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Пользователь #${i.userId}', style: Theme.of(context).textTheme.titleMedium),
                                      const SizedBox(height: 4),
                                      Text('${i.specialization} · стаж ${i.experienceYears} лет', style: const TextStyle(color: AppTheme.textMuted)),
                                    ],
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () async {
                                    await context.push('/instructors/${i.id}/edit');
                                    if (!mounted) return;
                                    await _load();
                                  },
                                  icon: const Icon(Icons.edit, size: 18, color: AppTheme.accentSoft),
                                  label: const Text('Изменить'),
                                ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  onPressed: () => _delete(i),
                                  icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.danger),
                                  label: const Text('Удалить', style: TextStyle(color: AppTheme.danger)),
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