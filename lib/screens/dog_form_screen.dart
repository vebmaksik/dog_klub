import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/theme.dart';
import '../models/dog.dart';
import '../repositories/persistent_repositories.dart';
import '../state/dog_list_notifier.dart';

class DogFormScreen extends StatefulWidget {
  final int? dogId;
  const DogFormScreen({super.key, this.dogId});

  @override
  State<DogFormScreen> createState() => _DogFormScreenState();
}

class _DogFormScreenState extends State<DogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _notes = TextEditingController();
  int? _breedId;
  int? _ownerId;
  DateTime? _birthDate;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  List<DropdownOption> _allBreeds = [];
  List<DropdownOption> _filteredOwners = [];
  List<DropdownOption> _allOwners = [];

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _name.addListener(_markDirty);
    _notes.addListener(_markDirty);
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _bootstrap() async {
    final breedRepo = context.read<PersistentBreedRepository>();
    final ownerRepo = context.read<PersistentOwnerRepository>();
    final dogRepo = context.read<PersistentDogRepository>();

    final breeds = await breedRepo.all();
    final owners = await ownerRepo.all();
    _allBreeds = [for (final b in breeds) DropdownOption(b.id, b.name)];
    _allOwners = [for (final u in owners) DropdownOption(u.id, u.fullName)];

    if (widget.dogId != null) {
      final dog = await dogRepo.findById(widget.dogId!);
      if (dog != null) {
        _name.text = dog.name;
        _notes.text = dog.notes ?? '';
        _breedId = dog.breedId;
        _ownerId = dog.ownerId;
        _birthDate = dog.birthDate;
        await _applyCascade(dog.breedId);
      }
    } else {
      _filteredOwners = [..._allOwners];
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _applyCascade(int breedId) async {
    final dogRepo = context.read<PersistentDogRepository>();
    final allowed = await dogRepo.ownersWithBreed(breedId);
    if (!mounted) return;
    setState(() {
      if (allowed.isEmpty) {
        _filteredOwners = [..._allOwners];
      } else {
        _filteredOwners = _allOwners
            .where((o) => allowed.contains(o.value))
            .toList();
        if (!_filteredOwners.any((o) => o.value == _ownerId)) {
          _ownerId = _filteredOwners.first.value;
        }
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<PersistentDogRepository>();
    final notifier = context.read<DogListNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      if (widget.dogId == null) {
        await repo.create(
          Dog(
            id: 0,
            name: _name.text.trim(),
            breedId: _breedId!,
            birthDate: _birthDate!,
            ownerId: _ownerId!,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ),
        );
      } else {
        final existing = await repo.findById(widget.dogId!);
        if (existing != null) {
          await repo.update(
            existing.copyWith(
              name: _name.text.trim(),
              breedId: _breedId,
              birthDate: _birthDate,
              ownerId: _ownerId,
              notes: _notes.text.trim(),
            ),
          );
        }
      }
      await notifier.refresh();
      if (!mounted) return;
      _dirty = false;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.dogId == null ? 'Собака добавлена' : 'Изменения сохранены',
          ),
          backgroundColor: AppTheme.surfaceAlt,
          behavior: SnackBarBehavior.floating,
        ),
      );
      router.go('/dogs');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text('Ошибка сохранения: $e')));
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
        if (ok) router.go('/dogs');
      },
      child: EntityFormScaffold(
        title: widget.dogId == null ? 'Новая собака' : 'Редактирование',
        formKey: _formKey,
        saving: _saving,
        onSave: _save,
        onCancel: () async {
          final router = GoRouter.of(context);
          final ok = await _confirmLeave();
          if (!mounted) return;
          if (ok) router.go('/dogs');
        },
        fields: [
          DynamicFormField(
            spec: const FieldSpec(
              key: 'name',
              label: 'Кличка',
              kind: FieldKind.text,
              maxLength: 40,
            ),
            initialText: _name.text,
            onChanged: (k, v) {
              _name.text = v as String? ?? '';
              _markDirty();
            },
          ),
          DynamicFormField(
            spec: FieldSpec(
              key: 'breedId',
              label: 'Порода',
              kind: FieldKind.dropdown,
              options: _allBreeds,
            ),
            initialDropdown: _breedId,
            onChanged: (k, v) async {
              setState(() {
                _breedId = v as int?;
                _dirty = true;
              });
              if (_breedId != null) await _applyCascade(_breedId!);
            },
          ),
          DynamicFormField(
            spec: FieldSpec(
              key: 'ownerId',
              label: 'Владелец',
              kind: FieldKind.dropdown,
              options: _filteredOwners,
            ),
            initialDropdown: _ownerId,
            onChanged: (k, v) {
              setState(() {
                _ownerId = v as int?;
                _dirty = true;
              });
            },
          ),
          DynamicFormField(
            spec: const FieldSpec(
              key: 'birthDate',
              label: 'Дата рождения',
              kind: FieldKind.date,
            ),
            initialDate: _birthDate,
            onChanged: (k, v) {
              setState(() {
                _birthDate = v as DateTime?;
                _dirty = true;
              });
            },
            extraValidator: (v) {
              if (v == null) return 'Выберите дату';
              if ((v as DateTime).isAfter(DateTime.now())) {
                return 'Дата не может быть в будущем';
              }
              return null;
            },
          ),
          DynamicFormField(
            spec: const FieldSpec(
              key: 'notes',
              label: 'Заметки',
              kind: FieldKind.text,
              required: false,
              maxLength: 300,
            ),
            initialText: _notes.text,
            onChanged: (k, v) {
              _notes.text = v as String? ?? '';
              _markDirty();
            },
          ),
        ],
      ),
    );
  }
}
