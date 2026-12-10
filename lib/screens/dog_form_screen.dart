import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../data/seed_data.dart';
import '../models/dog.dart';
import '../models/user.dart';
import '../repositories/dog_repository.dart';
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
  int _breedId = seedBreeds.first.id;
  int _ownerId = seedUsers.first.id;
  DateTime _birthDate = DateTime(2022, 1, 1);
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.dogId != null) _loadExisting();
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final repo = context.read<DogRepository>();
    final dog = await repo.findById(widget.dogId!);
    if (dog != null && mounted) {
      setState(() {
        _name.text = dog.name;
        _notes.text = dog.notes ?? '';
        _breedId = dog.breedId;
        _ownerId = dog.ownerId;
        _birthDate = dog.birthDate;
        _loading = false;
      });
    } else if (mounted) {
      setState(() => _loading = false);
    }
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

    final repo = context.read<DogRepository>();
    final listNotifier = context.read<DogListNotifier>();

    try {
      if (widget.dogId == null) {
        await repo.create(
          Dog(
            id: 0,
            name: _name.text.trim(),
            breedId: _breedId,
            birthDate: _birthDate,
            ownerId: _ownerId,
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

      await listNotifier.refresh();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.dogId == null ? 'Собака добавлена' : 'Изменения сохранены',
          ),
          backgroundColor: AppTheme.surfaceAlt,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/dogs');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка сохранения: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.accent),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: GlassCard(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.dogId == null ? 'Новая собака' : 'Редактирование',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final twoCols = constraints.maxWidth >= 600;
                      final half = (constraints.maxWidth - 12) / 2;

                      final nameField = TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Кличка'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Введите кличку'
                            : null,
                      );
                      final breedField = DropdownButtonFormField<int>(
                        initialValue: _breedId,
                        decoration: const InputDecoration(labelText: 'Порода'),
                        items: [
                          for (final b in seedBreeds)
                            DropdownMenuItem(value: b.id, child: Text(b.name)),
                        ],
                        onChanged: (v) =>
                            setState(() => _breedId = v ?? _breedId),
                      );
                      final ownerField = DropdownButtonFormField<int>(
                        initialValue: _ownerId,
                        decoration: const InputDecoration(
                          labelText: 'Владелец',
                        ),
                        items: [
                          for (final u in seedUsers.where(
                            (u) => u.role == UserRole.owner,
                          ))
                            DropdownMenuItem(
                              value: u.id,
                              child: Text(u.fullName),
                            ),
                        ],
                        onChanged: (v) =>
                            setState(() => _ownerId = v ?? _ownerId),
                      );
                      final birthField = InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _birthDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => _birthDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Дата рождения',
                          ),
                          child: Text(
                            '${_birthDate.day.toString().padLeft(2, '0')}.'
                            '${_birthDate.month.toString().padLeft(2, '0')}.'
                            '${_birthDate.year}',
                          ),
                        ),
                      );

                      if (!twoCols) {
                        return Column(
                          children: [
                            nameField,
                            const SizedBox(height: 12),
                            breedField,
                            const SizedBox(height: 12),
                            ownerField,
                            const SizedBox(height: 12),
                            birthField,
                          ],
                        );
                      }

                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(width: half, child: nameField),
                          SizedBox(width: half, child: breedField),
                          SizedBox(width: half, child: ownerField),
                          SizedBox(width: half, child: birthField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Заметки'),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: _saving ? null : () => context.go('/dogs'),
                        child: const Text('Отмена'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.bg,
                                ),
                              )
                            : const Text('Сохранить'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
