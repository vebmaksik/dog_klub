import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/api_exceptions.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/competition.dart';
import '../repositories/api_repositories.dart';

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

  void _markDirty() { if (!_dirty) setState(() => _dirty = true); }

  Future<void> _bootstrap() async {
    try {
      final venueRepo = context.read<ApiVenueRepository>();
      final venues = await venueRepo.all();
      _venues = [for (final v in venues) DropdownOption(v.id, v.name)];
      _dogs = [for (final d in seedDogs) DropdownOption(d.id, d.name)];

      if (widget.id != null) {
        final repo = context.read<ApiCompetitionRepository>();
        final c = await repo.byId(widget.id!);
        if (c != null) {
          _title.text = c.title;
          _discipline.text = c.discipline;
          _date = c.date;
          _venueId = c.venueId;
          final entries = await repo.entries(widget.id!);
          _dogIds = entries.map((e) => e['dogId'] as int).toList();
        }
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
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
    final repo = context.read<ApiCompetitionRepository>();
    final messenger = ScaffoldMessenger.of(context);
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
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() => _serverErrors = e.errors);
      _formKey.currentState!.validate();
    } on ConflictException catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } on ApiException catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(e.message)));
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
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Остаться')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Уйти')),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppTheme.accent));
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
              if (_serverErrors.containsKey('title')) return _serverErrors['title'];
              return v == null || v.trim().isEmpty ? 'Введите название' : null;
            },
          ),
          TextFormField(
            controller: _discipline,
            decoration: const InputDecoration(labelText: 'Дисциплина'),
            validator: (v) {
              if (_serverErrors.containsKey('discipline')) return _serverErrors['discipline'];
              return v == null || v.trim().isEmpty ? 'Введите дисциплину' : null;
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
                setState(() { _date = picked; _dirty = true; });
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Дата'),
              child: Text('${_date.day.toString().padLeft(2, '0')}.${_date.month.toString().padLeft(2, '0')}.${_date.year}'),
            ),
          ),
          DropdownButtonFormField<int>(
            initialValue: _venueId,
            decoration: const InputDecoration(labelText: 'Площадка'),
            items: [
              for (final v in _venues)
                DropdownMenuItem(value: v.value, child: Text(v.label)),
            ],
            validator: (v) {
              if (_serverErrors.containsKey('venueId')) return _serverErrors['venueId'];
              return v == null ? 'Выберите площадку' : null;
            },
            onChanged: (v) => setState(() { _venueId = v; _dirty = true; }),
          ),
          MultiSelectField(
            label: 'Собаки-участники',
            options: _dogs,
            value: _dogIds,
            onChanged: (v) => setState(() { _dogIds = v; _dirty = true; }),
            validator: (v) {
              if (_serverErrors.containsKey('dogIds')) return _serverErrors['dogIds'];
              return v.isEmpty ? 'Выберите хотя бы одну собаку' : null;
            },
          ),
        ],
      ),
    );
  }
}