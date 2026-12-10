import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../models/venue.dart';
import '../repositories/persistent_repositories.dart';

class VenueFormScreen extends StatefulWidget {
  final int? id;
  const VenueFormScreen({super.key, this.id});

  @override
  State<VenueFormScreen> createState() => _VenueFormScreenState();
}

class _VenueFormScreenState extends State<VenueFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _surface = TextEditingController();
  final _capacity = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _name.addListener(_markDirty);
    _address.addListener(_markDirty);
    _surface.addListener(_markDirty);
    _capacity.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _bootstrap() async {
    if (widget.id != null) {
      final repo = context.read<PersistentVenueRepository>();
      final v = await repo.byId(widget.id!);
      if (v != null) {
        _name.text = v.name;
        _address.text = v.address;
        _surface.text = v.surface;
        _capacity.text = '${v.capacity}';
      }
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _surface.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<PersistentVenueRepository>();
    try {
      if (widget.id == null) {
        await repo.create(
          Venue(
            id: 0,
            name: _name.text.trim(),
            address: _address.text.trim(),
            surface: _surface.text.trim(),
            capacity: int.parse(_capacity.text.trim()),
          ),
        );
      } else {
        final existing = await repo.byId(widget.id!);
        if (existing != null) {
          await repo.update(
            existing.copyWith(
              name: _name.text.trim(),
              address: _address.text.trim(),
              surface: _surface.text.trim(),
              capacity: int.parse(_capacity.text.trim()),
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
        title: widget.id == null ? 'Новая площадка' : 'Редактирование',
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
            decoration: const InputDecoration(labelText: 'Название'),
            validator: (v) => Validators.combine([
              () => Validators.required(v, message: 'Введите название'),
              () => Validators.maxLength(v, 60),
            ]),
          ),
          TextFormField(
            controller: _address,
            decoration: const InputDecoration(labelText: 'Адрес'),
            validator: (v) => Validators.combine([
              () => Validators.required(v, message: 'Введите адрес'),
              () => Validators.maxLength(v, 120),
            ]),
          ),
          TextFormField(
            controller: _surface,
            decoration: const InputDecoration(labelText: 'Покрытие'),
            validator: (v) =>
                Validators.required(v, message: 'Введите покрытие'),
          ),
          TextFormField(
            controller: _capacity,
            decoration: const InputDecoration(labelText: 'Вместимость, собак'),
            keyboardType: TextInputType.number,
            validator: (v) =>
                Validators.intInRange(v, 1, 200, label: 'Вместимость'),
          ),
        ],
      ),
    );
  }
}
