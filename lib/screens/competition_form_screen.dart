import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/competition.dart';
import '../repositories/persistent_repositories.dart';

class CompetitionFormScreen extends StatefulWidget {
  final int? id;
  const CompetitionFormScreen({super.key, this.id});

  @override
  State<CompetitionFormScreen> createState() => _CompetitionFormScreenState();
}

class _CompetitionFormScreenState extends State<CompetitionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _discipline = TextEditingController();
  DateTime _date = DateTime(2026, 12, 12);
  int? _venueId;
  List<int> _dogIds = [];
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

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
    final venueRepo = context.read<PersistentVenueRepository>();
    final venues = await venueRepo.all();
    _venues = [for (final v in venues) DropdownOption(v.id, v.name)];
    _dogs = [for (final d in seedDogs) DropdownOption(d.id, d.name)];

    if (widget.id != null) {
      final repo = context.read<PersistentCompetitionRepository>();
      final c = await repo.byId(widget.id!);
      if (c != null) {
        _title.text = c.title;
        _discipline.text = c.discipline;
        _date = c.date;
        _venueId = c.venueId;
        final entries = await repo.entries(widget.id!);
        _dogIds = entries.map((e) => e.dogId).toList();
      }
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _title.dispose();
    _discipline.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<PersistentCompetitionRepository>();
    final router = GoRouter.of(context);
    try {
      final comp = Competition(
        id: widget.id ?? 0,
        title: _title.text.trim(),
        date: _date,
        venueId: _venueId!,
        discipline: _discipline.text.trim(),
      );
      if (widget.id == null) {
        await repo.create(comp, _dogIds);
      } else {
        await repo.update(comp, _dogIds);
      }
      if (!mounted) return;
      _dirty = false;
      router.go('/competitions');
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
        child: CircularProgressIndicator(color: AppTheme.accent),
      );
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
          DynamicFormField(
            spec: const FieldSpec(
              key: 'title',
              label: 'Название',
              kind: FieldKind.text,
              maxLength: 80,
            ),
            initialText: _title.text,
            onChanged: (k, v) {
              _title.text = v as String? ?? '';
              _markDirty();
            },
          ),
          DynamicFormField(
            spec: const FieldSpec(
              key: 'discipline',
              label: 'Дисциплина',
              kind: FieldKind.text,
              maxLength: 60,
            ),
            initialText: _discipline.text,
            onChanged: (k, v) {
              _discipline.text = v as String? ?? '';
              _markDirty();
            },
          ),
          DynamicFormField(
            spec: const FieldSpec(
              key: 'date',
              label: 'Дата',
              kind: FieldKind.date,
            ),
            initialDate: _date,
            onChanged: (k, v) {
              setState(() {
                _date = v as DateTime? ?? _date;
                _dirty = true;
              });
            },
          ),
          DynamicFormField(
            spec: FieldSpec(
              key: 'venueId',
              label: 'Площадка',
              kind: FieldKind.dropdown,
              options: _venues,
            ),
            initialDropdown: _venueId,
            onChanged: (k, v) {
              setState(() {
                _venueId = v as int?;
                _dirty = true;
              });
            },
          ),
          // Многие-ко-многим: множество собак на соревнование
          DynamicFormField(
            spec: FieldSpec(
              key: 'dogIds',
              label: 'Собаки-участники',
              kind: FieldKind.multiSelect,
              options: _dogs,
              required: true,
            ),
            initialMulti: _dogIds,
            onChanged: (k, v) {
              setState(() {
                _dogIds = (v as List<int>?) ?? const [];
                _dirty = true;
              });
            },
          ),
        ],
      ),
    );
  }
}
