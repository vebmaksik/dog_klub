import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../data/seed_data.dart';
import '../models/training_group.dart';
import '../repositories/persistent_repositories.dart';

class GroupFormScreen extends StatefulWidget {
  final int? id;
  const GroupFormScreen({super.key, this.id});

  @override
  State<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends State<GroupFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _maxDogs = TextEditingController();
  String _level = 'Начальный';
  int? _venueId;
  int? _instructorId;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  List<DropdownOption> _venues = [];
  List<DropdownOption> _instructors = [];
  int _venueLoad = 0;

  static const _levels = ['Начальный', 'Средний', 'Продвинутый'];

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _name.addListener(_markDirty);
    _maxDogs.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _bootstrap() async {
    final venueRepo = context.read<PersistentVenueRepository>();
    final venues = await venueRepo.all();
    _venues = [for (final v in venues) DropdownOption(v.id, v.name)];
    _instructors = [
      for (final i in seedInstructors)
        DropdownOption(
          i.id,
          seedUsers.firstWhere((u) => u.id == i.userId).fullName,
        ),
    ];

    if (widget.id != null) {
      final repo = context.read<PersistentGroupRepository>();
      final g = await repo.byId(widget.id!);
      if (g != null) {
        _name.text = g.name;
        _maxDogs.text = '${g.maxDogs}';
        _level = g.level;
        _venueId = g.venueId;
        _instructorId = g.instructorId;
        await _refreshVenueLoad(g.venueId);
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _refreshVenueLoad(int venueId) async {
    final repo = context.read<PersistentGroupRepository>();
    final groups = await repo.byVenue(venueId);
    if (!mounted) return;
    setState(() => _venueLoad = groups.length);
  }

  @override
  void dispose() {
    _name.dispose();
    _maxDogs.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<PersistentGroupRepository>();
    try {
      if (widget.id == null) {
        await repo.create(
          TrainingGroup(
            id: 0,
            name: _name.text.trim(),
            instructorId: _instructorId!,
            venueId: _venueId!,
            level: _level,
            maxDogs: int.parse(_maxDogs.text.trim()),
          ),
        );
      } else {
        final existing = await repo.byId(widget.id!);
        if (existing != null) {
          await repo.update(
            existing.copyWith(
              name: _name.text.trim(),
              instructorId: _instructorId,
              venueId: _venueId,
              level: _level,
              maxDogs: int.parse(_maxDogs.text.trim()),
            ),
          );
        }
      }
      if (!mounted) return;
      _dirty = false;
      context.pop();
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
        final ok = await _confirmLeave();
        if (!mounted) return;
        if (ok) context.pop();
      },
      child: EntityFormScaffold(
        title: widget.id == null ? 'Новая группа' : 'Редактирование',
        formKey: _formKey,
        saving: _saving,
        onSave: _save,
        onCancel: () async {
          final ok = await _confirmLeave();
          if (!mounted) return;
          if (ok) context.pop();
        },
        fields: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название группы'),
            validator: (v) => Validators.combine([
              () => Validators.required(v, message: 'Введите название'),
              () => Validators.maxLength(v, 60),
            ]),
          ),
          DropdownButtonFormField<int>(
            initialValue: _venueId,
            decoration: InputDecoration(
              labelText: 'Площадка',
              helperText: _venueId == null
                  ? null
                  : 'На этой площадке уже $_venueLoad групп',
            ),
            items: [
              for (final v in _venues)
                DropdownMenuItem(value: v.value, child: Text(v.label)),
            ],
            validator: (v) => v == null ? 'Выберите площадку' : null,
            onChanged: (v) async {
              setState(() {
                _venueId = v;
                _dirty = true;
              });
              if (v != null) await _refreshVenueLoad(v);
            },
          ),
          DropdownButtonFormField<int>(
            initialValue: _instructorId,
            decoration: const InputDecoration(labelText: 'Инструктор'),
            items: [
              for (final i in _instructors)
                DropdownMenuItem(value: i.value, child: Text(i.label)),
            ],
            validator: (v) => v == null ? 'Выберите инструктора' : null,
            onChanged: (v) => setState(() {
              _instructorId = v;
              _dirty = true;
            }),
          ),
          DropdownButtonFormField<String>(
            initialValue: _level,
            decoration: const InputDecoration(labelText: 'Уровень'),
            items: [
              for (final l in _levels)
                DropdownMenuItem(value: l, child: Text(l)),
            ],
            onChanged: (v) => setState(() {
              _level = v ?? 'Начальный';
              _dirty = true;
            }),
          ),
          TextFormField(
            controller: _maxDogs,
            decoration: const InputDecoration(labelText: 'Максимум собак'),
            keyboardType: TextInputType.number,
            validator: (v) =>
                Validators.intInRange(v, 1, 50, label: 'Максимум собак'),
          ),
        ],
      ),
    );
  }
}
