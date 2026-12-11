import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/form_fields.dart';
import '../core/pb_client.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../models/dog.dart';
import '../repositories/dog_repository.dart';
import '../state/dog_list_notifier.dart';

class DogFormScreen extends StatefulWidget {
  final String? dogId;
  const DogFormScreen({super.key, this.dogId});

  @override
  State<DogFormScreen> createState() => _DogFormScreenState();
}

class _DogFormScreenState extends State<DogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _notes = TextEditingController();
  String? _breedId;
  String? _ownerId;
  DateTime? _birthDate;
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  Map<String, String> _serverErrors = {};

  List<DropdownOption> _breeds = [];
  List<DropdownOption> _owners = [];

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
    try {
      final breedRecords =
          await pb.collection('breeds').getFullList(sort: 'name');
      final ownerRecords =
          await pb.collection('owners').getFullList(sort: 'fullName');
      _breeds = [
        for (final b in breedRecords)
          DropdownOption(b.id, b.getStringValue('name')),
      ];
      _owners = [
        for (final o in ownerRecords)
          DropdownOption(o.id, o.getStringValue('fullName')),
      ];

      if (widget.dogId != null) {
        final dog = await context.read<DogRepository>().findById(widget.dogId!);
        if (dog != null) {
          _name.text = dog.name;
          _notes.text = dog.notes ?? '';
          _breedId = dog.breedId;
          _ownerId = dog.ownerId;
          _birthDate = dog.birthDate;
        }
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
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _serverErrors = {});
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = context.read<DogRepository>();
    final notifier = context.read<DogListNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      final dog = Dog(
        id: widget.dogId ?? '',
        name: _name.text.trim(),
        breedId: _breedId!,
        birthDate: _birthDate!,
        ownerId: _ownerId!,
        notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      );
      if (widget.dogId == null) {
        await repo.create(dog);
      } else {
        await repo.update(dog);
      }
      await notifier.refresh();
      if (!mounted) return;
      _dirty = false;
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.dogId == null
              ? 'Собака добавлена'
              : 'Изменения сохранены'),
          backgroundColor: AppTheme.surfaceAlt,
          behavior: SnackBarBehavior.floating,
        ),
      );
      router.go('/dogs');
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _serverErrors = _mapPbErrors(e.toString());
      });
      _formKey.currentState!.validate();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Map<String, String> _mapPbErrors(String raw) {
    // PocketBase возвращает JSON с полем data, но для простоты
    // показываем общую ошибку, если не удалось распарсить.
    final map = <String, String>{};
    final re = RegExp(r'"([a-zA-Z0-9_]+)"\s*:\s*\{[^}]*"message"\s*:\s*"([^"]+)"');
    for (final m in re.allMatches(raw)) {
      map[m.group(1)!] = m.group(2)!;
    }
    if (map.isEmpty) map['_'] = raw;
    return map;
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
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Кличка'),
            validator: (v) {
              if (_serverErrors.containsKey('name')) {
                return _serverErrors['name'];
              }
              return Validators.combine([
                () => Validators.required(v, message: 'Введите кличку'),
                () => Validators.maxLength(v, 40),
              ]);
            },
          ),
          DropdownButtonFormField<String>(
            initialValue: _breedId,
            decoration: const InputDecoration(labelText: 'Порода'),
            items: [
              for (final b in _breeds)
                DropdownMenuItem(value: b.value, child: Text(b.label)),
            ],
            validator: (v) {
              if (_serverErrors.containsKey('breed')) {
                return _serverErrors['breed'];
              }
              return v == null ? 'Выберите породу' : null;
            },
            onChanged: (v) => setState(() {
              _breedId = v;
              _dirty = true;
            }),
          ),
          DropdownButtonFormField<String>(
            initialValue: _ownerId,
            decoration: const InputDecoration(labelText: 'Владелец'),
            items: [
              for (final o in _owners)
                DropdownMenuItem(value: o.value, child: Text(o.label)),
            ],
            validator: (v) {
              if (_serverErrors.containsKey('owner')) {
                return _serverErrors['owner'];
              }
              return v == null ? 'Выберите владельца' : null;
            },
            onChanged: (v) => setState(() {
              _ownerId = v;
              _dirty = true;
            }),
          ),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _birthDate ?? DateTime(2022, 1, 1),
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                if (!mounted) return;
                setState(() {
                  _birthDate = picked;
                  _dirty = true;
                });
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Дата рождения',
                errorText: _serverErrors['birthDate'] ??
                    (_birthDate == null ? 'Выберите дату' : null),
              ),
              child: Text(
                _birthDate == null
                    ? 'Не выбрана'
                    : '${_birthDate!.day.toString().padLeft(2, '0')}.'
                        '${_birthDate!.month.toString().padLeft(2, '0')}.'
                        '${_birthDate!.year}',
              ),
            ),
          ),
          TextFormField(
            controller: _notes,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Заметки'),
            validator: (v) => Validators.maxLength(v, 300),
          ),
        ],
      ),
    );
  }
}