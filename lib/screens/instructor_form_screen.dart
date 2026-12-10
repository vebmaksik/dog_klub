import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/instructor.dart';
import '../repositories/persistent_repositories.dart';

class InstructorFormScreen extends StatefulWidget {
  final int? id;
  const InstructorFormScreen({super.key, this.id});

  @override
  State<InstructorFormScreen> createState() => _InstructorFormScreenState();
}

class _InstructorFormScreenState extends State<InstructorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _values = {};
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  List<DropdownOption> _userOptions = [];

  static const _specs = [
    FieldSpec(
      key: 'specialization',
      label: 'Специализация',
      kind: FieldKind.text,
      maxLength: 60,
    ),
    FieldSpec(
      key: 'experienceYears',
      label: 'Стаж, лет',
      kind: FieldKind.integer,
      minInt: 0,
      maxInt: 60,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final instructorRepo = context.read<PersistentInstructorRepository>();
      final existing = await instructorRepo.all();

      // Все пользователи, которые ещё не привязаны к инструктору,
      // кроме текущего (при редактировании).
      final takenUserIds = existing
          .where((i) => i.id != widget.id)
          .map((i) => i.userId)
          .toSet();

      // Не ограничиваемся ролью instructor: в seed может не быть
      // достаточного числа свободных пользователей с этой ролью.
      // Разрешаем любого, кто ещё не привязан.
      final available = seedUsers
          .where((u) => !takenUserIds.contains(u.id))
          .toList();

      _userOptions = [
        for (final u in available) DropdownOption(u.id, u.fullName),
      ];

      if (widget.id != null) {
        final inst = await instructorRepo.byId(widget.id!);
        if (inst != null) {
          _values['specialization'] = inst.specialization;
          _values['experienceYears'] = '${inst.experienceYears}';
          _values['userId'] = inst.userId;
        }
      } else if (_userOptions.isNotEmpty) {
        _values['userId'] = _userOptions.first.value;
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = _values['userId'] as int?;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Нет доступного пользователя для связи')),
      );
      return;
    }
    setState(() => _saving = true);
    final repo = context.read<PersistentInstructorRepository>();
    final router = GoRouter.of(context);
    try {
      if (widget.id == null) {
        await repo.create(Instructor(
          id: 0,
          userId: userId,
          specialization: (_values['specialization'] as String? ?? '').trim(),
          experienceYears:
              int.tryParse(_values['experienceYears'] as String? ?? '0') ?? 0,
        ));
      } else {
        final existing = await repo.byId(widget.id!);
        if (existing != null) {
          await repo.update(existing.copyWith(
            userId: userId,
            specialization:
                (_values['specialization'] as String? ?? '').trim(),
            experienceYears:
                int.tryParse(_values['experienceYears'] as String? ?? '0') ?? 0,
          ));
        }
      }
      if (!mounted) return;
      _dirty = false;
      router.pop();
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

    if (_userOptions.isEmpty && widget.id == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline,
                  size: 48, color: AppTheme.accent),
              const SizedBox(height: 16),
              const Text(
                'Нет свободных пользователей для привязки к инструктору.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.pop(),
                child: const Text('Назад'),
              ),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final router = GoRouter.of(context);
        final ok = await _confirmLeave();
        if (!mounted) return;
        if (ok) router.pop();
      },
      child: EntityFormScaffold(
        title: widget.id == null ? 'Новый инструктор' : 'Редактирование',
        formKey: _formKey,
        saving: _saving,
        onSave: _save,
        onCancel: () async {
          final router = GoRouter.of(context);
          final ok = await _confirmLeave();
          if (!mounted) return;
          if (ok) router.pop();
        },
        fields: [
          DynamicFormField(
            spec: FieldSpec(
              key: 'userId',
              label: 'Пользователь',
              kind: FieldKind.dropdown,
              options: _userOptions, // <-- передаём опции в спецификацию
            ),
            initialDropdown: _values['userId'] as int?,
            onChanged: (k, v) {
              setState(() {
                _values[k] = v;
                _dirty = true;
              });
            },
            extraValidator: (v) {
              if (v == null) return 'Выберите пользователя';
              return null;
            },
          ),
          for (final spec in _specs)
            DynamicFormField(
              spec: spec,
              initialText: _values[spec.key] as String?,
              onChanged: (k, v) {
                setState(() {
                  _values[k] = v;
                  _dirty = true;
                });
              },
            ),
        ],
      ),
    );
  }
}