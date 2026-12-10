import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/api_exceptions.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../models/breed.dart';
import '../repositories/api_repositories.dart';

class BreedFormScreen extends StatefulWidget {
  final int? id;
  const BreedFormScreen({super.key, this.id});

  @override
  State<BreedFormScreen> createState() => _BreedFormScreenState();
}

class _BreedFormScreenState extends State<BreedFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _group = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _name.addListener(_markDirty);
    _group.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _bootstrap() async {
    try {
      if (widget.id != null) {
        final repo = context.read<ApiBreedRepository>();
        final b = await repo.byId(widget.id!);
        if (b != null) {
          _name.text = b.name;
          _group.text = b.group;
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
    _name.dispose();
    _group.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<ApiBreedRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      if (widget.id == null) {
        await repo.create(Breed(id: 0, name: _name.text.trim(), group: _group.text.trim()));
      } else {
        await repo.update(Breed(id: widget.id!, name: _name.text.trim(), group: _group.text.trim()));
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
        title: widget.id == null ? 'Новая порода' : 'Редактирование',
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
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) {
              if (_serverErrors.containsKey('name')) return _serverErrors['name'];
              return Validators.combine([
                () => Validators.required(v, message: 'Введите название'),
                () => Validators.maxLength(v, 40),
              ]);
            },
          ),
          TextFormField(
            controller: _group,
            decoration: const InputDecoration(labelText: 'Группа пород'),
            validator: (v) {
              if (_serverErrors.containsKey('group')) return _serverErrors['group'];
              return Validators.combine([
                () => Validators.required(v, message: 'Введите группу'),
                () => Validators.maxLength(v, 40),
              ]);
            },
          ),
        ],
      ),
    );
  }
}