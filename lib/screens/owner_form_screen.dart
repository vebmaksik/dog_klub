import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../models/user.dart';
import '../repositories/persistent_repositories.dart';

class OwnerFormScreen extends StatefulWidget {
  final int? id;
  const OwnerFormScreen({super.key, this.id});

  @override
  State<OwnerFormScreen> createState() => _OwnerFormScreenState();
}

class _OwnerFormScreenState extends State<OwnerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _name.addListener(_markDirty);
    _email.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _bootstrap() async {
    if (widget.id != null) {
      final repo = context.read<PersistentOwnerRepository>();
      final u = await repo.byId(widget.id!);
      if (u != null) {
        _name.text = u.fullName;
        _email.text = u.email;
      }
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<PersistentOwnerRepository>();
    try {
      final exists = await repo.emailExists(_email.text, excludeId: widget.id);
      if (!mounted) return;
      if (exists) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Владелец с такой почтой уже есть')),
        );
        return;
      }
      if (widget.id == null) {
        await repo.create(
          User(
            id: 0,
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            role: UserRole.owner,
          ),
        );
      } else {
        final existing = await repo.byId(widget.id!);
        if (existing != null) {
          await repo.update(
            existing.copyWith(
              fullName: _name.text.trim(),
              email: _email.text.trim(),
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
        title: widget.id == null ? 'Новый владелец' : 'Редактирование',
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
            decoration: const InputDecoration(labelText: 'ФИО'),
            validator: (v) => Validators.combine([
              () => Validators.required(v, message: 'Введите ФИО'),
              () => Validators.maxLength(v, 80),
            ]),
          ),
          TextFormField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Почта'),
            validator: Validators.email,
          ),
        ],
      ),
    );
  }
}
