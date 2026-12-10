import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/api_exceptions.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/instructor.dart';
import '../repositories/api_repositories.dart';

class InstructorFormScreen extends StatefulWidget {
  final int? id;
  const InstructorFormScreen({super.key, this.id});

  @override
  State<InstructorFormScreen> createState() => _InstructorFormScreenState();
}

class _InstructorFormScreenState extends State<InstructorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _specialization = TextEditingController();
  final _experience = TextEditingController();
  int? _userId;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};
  List<DropdownOption> _userOptions = [];

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _specialization.addListener(_markDirty);
    _experience.addListener(_markDirty);
  }

  void _markDirty() { if (!_dirty) setState(() => _dirty = true); }

  Future<void> _bootstrap() async {
    try {
      final repo = context.read<ApiInstructorRepository>();
      final existing = await repo.all();
      final taken = existing.where((i) => i.id != widget.id).map((i) => i.userId).toSet();
      
      final available = seedUsers.where((u) => !taken.contains(u.id)).toList();
      _userOptions = [for (final u in available) DropdownOption(u.id, u.fullName)];

      if (widget.id != null) {
        final inst = await repo.byId(widget.id!);
        if (inst != null) {
          _specialization.text = inst.specialization;
          _experience.text = '${inst.experienceYears}';
          _userId = inst.userId;
        }
      } else if (_userOptions.isNotEmpty) {
        _userId = _userOptions.first.value;
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _specialization.dispose();
    _experience.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    if (_userId == null) return;
    setState(() => _saving = true);
    final repo = context.read<ApiInstructorRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final inst = Instructor(
        id: widget.id ?? 0,
        userId: _userId!,
        specialization: _specialization.text.trim(),
        experienceYears: int.tryParse(_experience.text.trim()) ?? 0,
      );
      if (widget.id == null) {
        await repo.create(inst);
      } else {
        await repo.update(inst);
      }
      if (!mounted) return;
      _dirty = false;
      router.pop();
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
    if (_userOptions.isEmpty && widget.id == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Нет свободных пользователей для привязки к инструктору.', style: TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => context.pop(), child: const Text('Назад')),
          ],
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
          DropdownButtonFormField<int>(
            initialValue: _userId,
            decoration: const InputDecoration(labelText: 'Пользователь'),
            items: [
              for (final u in _userOptions)
                DropdownMenuItem(value: u.value, child: Text(u.label)),
            ],
            validator: (v) {
              if (_serverErrors.containsKey('userId')) return _serverErrors['userId'];
              return v == null ? 'Выберите пользователя' : null;
            },
            onChanged: (v) => setState(() { _userId = v; _dirty = true; }),
          ),
          TextFormField(
            controller: _specialization,
            decoration: const InputDecoration(labelText: 'Специализация'),
            validator: (v) {
              if (_serverErrors.containsKey('specialization')) return _serverErrors['specialization'];
              return v == null || v.trim().isEmpty ? 'Введите специализацию' : null;
            },
          ),
          TextFormField(
            controller: _experience,
            decoration: const InputDecoration(labelText: 'Стаж, лет'),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (_serverErrors.containsKey('experienceYears')) return _serverErrors['experienceYears'];
              final n = int.tryParse(v ?? '');
              if (n == null || n < 0 || n > 60) return 'Стаж от 0 до 60 лет';
              return null;
            },
          ),
        ],
      ),
    );
  }
}