import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/breakpoints.dart';
import '../core/form_fields.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';
import '../models/dog.dart';
import '../models/queries.dart';
import '../models/user.dart';
import '../state/auth_notifier.dart';
import '../state/dog_list_notifier.dart';

class DogsScreen extends StatefulWidget {
  final DogQuery initialQuery;
  const DogsScreen({super.key, required this.initialQuery});

  @override
  State<DogsScreen> createState() => _DogsScreenState();
}

class _DogsScreenState extends State<DogsScreen> {
  List<DropdownOption> _breedOptions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = context.read<DogListNotifier>();
      if (!_sameQuery(notifier.query, widget.initialQuery)) {
        notifier.applyQuery(widget.initialQuery);
      }
    });
    _loadBreeds();
  }

  Future<void> _loadBreeds() async {
    try {
      final records = await pb.collection('breeds').getFullList(sort: 'name');
      if (!mounted) return;
      setState(() {
        _breedOptions = [
          for (final r in records)
            DropdownOption(r.id, r.getStringValue('name')),
        ];
      });
    } catch (_) {
      // без пород фильтр просто пуст
    }
  }

  bool _sameQuery(DogQuery a, DogQuery b) {
    return a.search == b.search &&
        a.breedId == b.breedId &&
        a.ownerId == b.ownerId &&
        a.includeDeleted == b.includeDeleted &&
        a.sortField == b.sortField &&
        a.sortAscending == b.sortAscending &&
        a.page == b.page &&
        a.size == b.size;
  }

  void _pushQuery(DogQuery next) {
    final notifier = context.read<DogListNotifier>();
    notifier.applyQuery(next);
    final params = next.toQueryParameters();
    final uri = Uri(
      path: '/dogs',
      queryParameters: params.isEmpty ? null : params,
    );
    context.go(uri.toString());
  }

  Future<void> _deleteSelected() async {
    final notifier = context.read<DogListNotifier>();
    final ids = notifier.selected.toList();
    if (ids.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить выбранные?'),
        content: Text('Будет удалено собак: ${ids.length}'),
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
    await notifier.deleteSelected();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<DogListNotifier>();
    final auth = context.watch<AuthNotifier>();
    final canEdit = auth.has(UserRole.librarian);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            notifier: notifier,
            canEdit: canEdit,
            onDeleteSelected: _deleteSelected,
          ),
          const SizedBox(height: 16),
          _Filters(
            notifier: notifier,
            breedOptions: _breedOptions,
            onQueryChanged: _pushQuery,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: switch (notifier.status) {
              LoadStatus.loading => const Center(
                  child: CircularProgressIndicator(color: AppTheme.accent),
                ),
              LoadStatus.error => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        notifier.error ?? 'Ошибка',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.danger),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => notifier.load(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Повторить'),
                      ),
                    ],
                  ),
                ),
              _ => notifier.result.items.isEmpty
                  ? const Center(
                      child: Text('Собаки не найдены',
                          style: TextStyle(color: AppTheme.textMuted)),
                    )
                  : byScreen(
                      context,
                      compact: _DogCards(notifier: notifier, canEdit: canEdit),
                      medium: _DogTable(notifier: notifier, canEdit: canEdit),
                      expanded: _DogTable(notifier: notifier, canEdit: canEdit),
                    ),
            },
          ),
          const SizedBox(height: 12),
          _Pager(notifier: notifier, onQueryChanged: _pushQuery),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DogListNotifier notifier;
  final bool canEdit;
  final VoidCallback onDeleteSelected;
  const _Header({
    required this.notifier,
    required this.canEdit,
    required this.onDeleteSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Собаки', style: Theme.of(context).textTheme.headlineSmall),
        const Spacer(),
        if (canEdit && notifier.hasSelection)
          OutlinedButton.icon(
            onPressed: onDeleteSelected,
            icon: const Icon(Icons.delete_sweep, color: AppTheme.danger),
            label: Text('Удалить выбранные (${notifier.selected.length})',
                style: const TextStyle(color: AppTheme.danger)),
          ),
        if (canEdit) ...[
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () => context.go('/dogs/new'),
            icon: const Icon(Icons.add),
            label: const Text('Добавить'),
          ),
        ],
      ],
    );
  }
}

class _Filters extends StatefulWidget {
  final DogListNotifier notifier;
  final List<DropdownOption> breedOptions;
  final ValueChanged<DogQuery> onQueryChanged;
  const _Filters({
    required this.notifier,
    required this.breedOptions,
    required this.onQueryChanged,
  });

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  late TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: widget.notifier.query.search);
  }

  @override
  void didUpdateWidget(covariant _Filters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_search.text != widget.notifier.query.search) {
      _search.text = widget.notifier.query.search;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.notifier.query;
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 240,
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                labelText: 'Поиск по кличке',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (v) => widget.onQueryChanged(q.copyWith(search: v)),
            ),
          ),
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<String?>(
              isExpanded: true,
              initialValue: q.breedId,
              decoration: const InputDecoration(labelText: 'Порода'),
              items: [
                const DropdownMenuItem(
                    value: null,
                    child: Text('Все породы', overflow: TextOverflow.ellipsis)),
                for (final b in widget.breedOptions)
                  DropdownMenuItem(
                      value: b.value,
                      child: Text(b.label, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => widget.onQueryChanged(q.copyWith(breedId: v)),
            ),
          ),
          SizedBox(
            width: 200,
            child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: q.sortField,
              decoration: const InputDecoration(labelText: 'Сортировка'),
              items: const [
                DropdownMenuItem(
                    value: 'name',
                    child: Text('По кличке', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(
                    value: 'age',
                    child: Text('По возрасту',
                        overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) =>
                  widget.onQueryChanged(q.copyWith(sortField: v ?? 'name')),
            ),
          ),
          IconButton(
            tooltip: 'Сбросить фильтры',
            onPressed: () {
              _search.clear();
              widget.onQueryChanged(const DogQuery());
            },
            icon: const Icon(Icons.filter_alt_off, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

class _DogTable extends StatelessWidget {
  final DogListNotifier notifier;
  final bool canEdit;
  const _DogTable({required this.notifier, required this.canEdit});

  @override
  Widget build(BuildContext context) {
    final allSelected =
        notifier.result.items.every((d) => notifier.selected.contains(d.id));

    return GlassCard(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columnSpacing: 24,
                  columns: [
                    if (canEdit)
                      DataColumn(
                        label: Checkbox(
                          value: allSelected,
                          onChanged: (v) {
                            if (v == true) {
                              for (final d in notifier.result.items) {
                                if (!notifier.selected.contains(d.id)) {
                                  notifier.toggleSelection(d.id);
                                }
                              }
                            } else {
                              notifier.clearSelection();
                            }
                          },
                        ),
                      ),
                    const DataColumn(label: Text('Кличка')),
                    const DataColumn(label: Text('Порода')),
                    const DataColumn(
                        label: Text('Возраст, мес.'), numeric: true),
                    const DataColumn(label: Text('Заметки')),
                    if (canEdit) const DataColumn(label: Text('Действия')),
                  ],
                  rows: [
                    for (final d in notifier.result.items)
                      DataRow(
                        selected: notifier.selected.contains(d.id),
                        cells: [
                          if (canEdit)
                            DataCell(Checkbox(
                              value: notifier.selected.contains(d.id),
                              onChanged: (_) => notifier.toggleSelection(d.id),
                            )),
                          DataCell(Text(d.name,
                              style: const TextStyle(
                                  color: AppTheme.textPrimary))),
                          DataCell(Text(
                              d.breedName.isEmpty ? '—' : d.breedName)),
                          DataCell(Text('${d.ageMonths}')),
                          DataCell(SizedBox(
                            width: 220,
                            child: Text(
                              d.notes ?? '—',
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(color: AppTheme.textMuted),
                            ),
                          )),
                          if (canEdit)
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Редактировать',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.edit,
                                      size: 20, color: AppTheme.accentSoft),
                                  onPressed: () =>
                                      context.go('/dogs/${d.id}/edit'),
                                ),
                                IconButton(
                                  tooltip: 'Удалить',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(Icons.delete_outline,
                                      size: 20, color: AppTheme.danger),
                                  onPressed: () => notifier.deleteDog(d.id),
                                ),
                              ],
                            )),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DogCards extends StatelessWidget {
  final DogListNotifier notifier;
  final bool canEdit;
  const _DogCards({required this.notifier, required this.canEdit});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: notifier.result.items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final Dog d = notifier.result.items[index];
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (canEdit)
                      Checkbox(
                        value: notifier.selected.contains(d.id),
                        onChanged: (_) => notifier.toggleSelection(d.id),
                      ),
                    Expanded(
                      child: Text(d.name,
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    Text('${d.ageMonths} мес.',
                        style: const TextStyle(color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(d.breedName.isEmpty ? '—' : d.breedName,
                    style: const TextStyle(color: AppTheme.textMuted)),
                if (d.notes != null && d.notes!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(d.notes!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.textMuted)),
                ],
                if (canEdit) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: () => context.go('/dogs/${d.id}/edit'),
                        icon: const Icon(Icons.edit,
                            size: 18, color: AppTheme.accentSoft),
                        label: const Text('Изменить'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => notifier.deleteDog(d.id),
                        icon: const Icon(Icons.delete_outline,
                            size: 18, color: AppTheme.danger),
                        label: const Text('Удалить',
                            style: TextStyle(color: AppTheme.danger)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Pager extends StatelessWidget {
  final DogListNotifier notifier;
  final ValueChanged<DogQuery> onQueryChanged;
  const _Pager({required this.notifier, required this.onQueryChanged});

  @override
  Widget build(BuildContext context) {
    final r = notifier.result;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text('Всего: ${r.total}',
            style: const TextStyle(color: AppTheme.textMuted)),
        const SizedBox(width: 16),
        IconButton(
          tooltip: 'Предыдущая',
          onPressed: r.hasPrevious
              ? () => onQueryChanged(notifier.query.copyWith(page: r.page - 1))
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('${r.page} / ${r.totalPages}',
            style: const TextStyle(color: AppTheme.textPrimary)),
        IconButton(
          tooltip: 'Следующая',
          onPressed: r.hasNext
              ? () => onQueryChanged(notifier.query.copyWith(page: r.page + 1))
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}