import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/form_fields.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';

class CompetitionFormScreen extends StatefulWidget {
  final String? id;
  const CompetitionFormScreen({super.key, this.id});

  @override
  State<CompetitionFormScreen> createState() => _CompetitionFormScreenState();
}

class _CompetitionFormScreenState extends State<CompetitionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _discipline = TextEditingController();
  DateTime _date = DateTime.now();
  String? _venueId;
  List<String> _dogIds = [];
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};

  List<DropdownOption> _venues = [];
  List<DropdownOption> _dogs = [];

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _title.addListener(_markDirty);
    _discipline.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _bootstrap() async {
    try {
      final venues = await pb.collection('venues').getFullList(sort: 'name');
      final dogs = await pb.collection('dogs').getFullList(sort: 'name');
      _venues = [
        for (final v in venues) DropdownOption(v.id, v.getStringValue('name')),
      ];
      _dogs = [
        for (final d in dogs) DropdownOption(d.id, d.getStringValue('name')),
      ];

      if (widget.id != null) {
        final c = await pb.collection('competitions').getOne(widget.id!);
        _title.text = c.getStringValue('title');
        _discipline.text = c.getStringValue('discipline');
        _date = c.get<DateTime>('date').toLocal();
        _venueId = c.getStringValue('venue');
        final entries = await pb
            .collection('competition_entries')
            .getFullList(filter: 'competition = "${widget.id}"');
        _dogIds = entries.map((e) => e.getStringValue('dog')).toList();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось загрузить форму: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _discipline.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    if (_venueId == null) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final body = {
        'title': _title.text.trim(),
        'discipline': _discipline.text.trim(),
        'date': _date.toIso8601String(),
        'venue': _venueId,
      };
      String compId;
      if (widget.id == null) {
        final r = await pb.collection('competitions').create(body: body);
        compId = r.id;
      } else {
        await pb.collection('competitions').update(widget.id!, body: body);
        compId = widget.id!;
      }

      final old = await pb
          .collection('competition_entries')
          .getFullList(filter: 'competition = "$compId"');
      for (final e in old) {
        if (!_dogIds.contains(e.getStringValue('dog'))) {
          await pb.collection('competition_entries').delete(e.id);
        }
      }
      for (final dogId in _dogIds) {
        final exists = old.any((e) => e.getStringValue('dog') == dogId);
        if (!exists) {
          await pb.collection('competition_entries').create(body: {
            'competition': compId,
            'dog': dogId,
            'status': 'pending',
          });
        }
      }

      if (!mounted) return;
      _dirty = false;
      router.go('/competitions');
    } on Exception catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Ошибка сохранения: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _confirmLeave() async {
    if (!_dirty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Несохранённые изменения'),
        content: const Text('Уйти без сохранения?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Остаться'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Уйти'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppTheme.accent));
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        final ok = await _confirmLeave();
        if (!mounted) return;
        if (ok) router.go('/competitions');
      },
      child: EntityFormScaffold(
        title: widget.id == null ? 'Новое соревнование' : 'Редактирование',
        formKey: _formKey,
        saving: _saving,
        onSave: _save,
        onCancel: () async {
          final router = GoRouter.of(context);
          final ok = await _confirmLeave();
          if (!mounted) return;
          if (ok) router.go('/competitions');
        },
        fields: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) {
              if (_serverErrors.containsKey('title')) {
                return _serverErrors['title'];
              }
              return v == null || v.trim().isEmpty ? 'Введите название' : null;
            },
          ),
          TextFormField(
            controller: _discipline,
            decoration: const InputDecoration(labelText: 'Дисциплина'),
            validator: (v) {
              if (_serverErrors.containsKey('discipline')) {
                return _serverErrors['discipline'];
              }
              return v == null || v.trim().isEmpty
                  ? 'Введите дисциплину'
                  : null;
            },
          ),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                if (!mounted) return;
                setState(() {
                  _date = picked;
                  _dirty = true;
                });
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Дата'),
              child: Text(
                  '${_date.day.toString().padLeft(2, '0')}.'
                  '${_date.month.toString().padLeft(2, '0')}.'
                  '${_date.year}'),
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: _venueId,
            decoration: const InputDecoration(labelText: 'Площадка'),
            items: [
              for (final v in _venues)
                DropdownMenuItem(value: v.value, child: Text(v.label)),
            ],
            validator: (v) => v == null ? 'Выберите площадку' : null,
            onChanged: (v) => setState(() {
              _venueId = v;
              _dirty = true;
            }),
          ),
          MultiSelectField(
            label: 'Собаки-участники',
            options: _dogs,
            value: _dogIds,
            onChanged: (v) => setState(() {
              _dogIds = v;
              _dirty = true;
            }),
            validator: (v) => v.isEmpty ? 'Выберите хотя бы одну собаку' : null,
          ),
        ],
      ),
    );
  }
}