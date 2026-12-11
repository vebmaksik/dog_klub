import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';

class EntitiesScreen extends StatefulWidget {
  final String title;
  final String collection;
  final List<String> fieldKeys;
  final List<String> fieldLabels;

  const EntitiesScreen({
    super.key,
    required this.title,
    required this.collection,
    required this.fieldKeys,
    required this.fieldLabels,
  });

  @override
  State<EntitiesScreen> createState() => _EntitiesScreenState();
}

class _EntitiesScreenState extends State<EntitiesScreen> {
  bool _loading = true;
  String? _error;
  List<RecordModel> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final records = await pb.collection(widget.collection).getFullList(sort: 'created');
      if (!mounted) return;
      setState(() { _items = records; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _delete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить запись?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await pb.collection(widget.collection).delete(id);
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    }
  }

  void _openForm([RecordModel? record]) {
    showDialog(
      context: context,
      builder: (ctx) => _EntityFormDialog(
        collection: widget.collection,
        title: widget.title,
        fieldKeys: widget.fieldKeys,
        fieldLabels: widget.fieldLabels,
        record: record,
      ),
    ).then((_) => _load()); // Обновляем список после закрытия формы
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
              Text(widget.title, style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _openForm(),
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
                    ? Center(child: Text(_error!, style: const TextStyle(color: AppTheme.danger)))
                    : _items.isEmpty
                        ? const Center(child: Text('Записей нет', style: TextStyle(color: AppTheme.textMuted)))
                        : ListView.separated(
                            itemCount: _items.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final r = _items[index];
                              return GlassCard(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          for (int i = 0; i < widget.fieldKeys.length; i++)
                                            Padding(
                                              padding: const EdgeInsets.only(bottom: 4),
                                              child: Text(
                                                '${widget.fieldLabels[i]}: ${r.getStringValue(widget.fieldKeys[i])}',
                                                style: TextStyle(
                                                  fontWeight: i == 0 ? FontWeight.bold : FontWeight.normal,
                                                  color: i == 0 ? AppTheme.textPrimary : AppTheme.textMuted,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: AppTheme.accentSoft),
                                      onPressed: () => _openForm(r),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: AppTheme.danger),
                                      onPressed: () => _delete(r.id),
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

class _EntityFormDialog extends StatefulWidget {
  final String collection;
  final String title;
  final List<String> fieldKeys;
  final List<String> fieldLabels;
  final RecordModel? record;

  const _EntityFormDialog({
    required this.collection,
    required this.title,
    required this.fieldKeys,
    required this.fieldLabels,
    this.record,
  });

  @override
  State<_EntityFormDialog> createState() => _EntityFormDialogState();
}

class _EntityFormDialogState extends State<_EntityFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    for (final key in widget.fieldKeys) {
      _controllers[key] = TextEditingController(
        text: widget.record?.getStringValue(key) ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final body = <String, dynamic>{};
    for (final key in widget.fieldKeys) {
      body[key] = _controllers[key]!.text.trim();
    }

    try {
      if (widget.record == null) {
        await pb.collection(widget.collection).create(body: body);
      } else {
        await pb.collection(widget.collection).update(widget.record!.id, body: body);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surface,
      title: Text(widget.record == null ? 'Добавить' : 'Редактировать'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < widget.fieldKeys.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[widget.fieldKeys[i]],
                    decoration: InputDecoration(labelText: widget.fieldLabels[i]),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Заполните поле' : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Сохранить'),
        ),
      ],
    );
  }
}