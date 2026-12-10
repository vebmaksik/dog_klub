import 'package:flutter/material.dart';

enum FieldKind { text, email, integer, date, dropdown, multiSelect }

class FieldSpec {
  final String key;
  final String label;
  final FieldKind kind;
  final bool required;
  final int? maxLength;
  final int? minInt;
  final int? maxInt;
  final String? hint;
  final List<DropdownOption> options;

  const FieldSpec({
    required this.key,
    required this.label,
    required this.kind,
    this.required = true,
    this.maxLength,
    this.minInt,
    this.maxInt,
    this.hint,
    this.options = const [],
  });
}

class DropdownOption {
  final int value;
  final String label;
  const DropdownOption(this.value, this.label);
}

class EntityFormScaffold extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> fields;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  const EntityFormScaffold({
    super.key,
    required this.title,
    required this.formKey,
    required this.fields,
    required this.saving,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCols = constraints.maxWidth >= 600;
                    if (!twoCols) {
                      return Column(
                        children: [
                          for (final f in fields) ...[
                            f,
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }
                    final half = (constraints.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final f in fields) SizedBox(width: half, child: f),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: saving ? null : onCancel,
                      child: const Text('Отмена'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: saving ? null : onSave,
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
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
    );
  }
}

/// Универсальное поле формы, построенное по [FieldSpec].
/// Позволяет описать форму списком спецификаций.
class DynamicFormField extends StatelessWidget {
  final FieldSpec spec;
  final String? initialText;
  final int? initialDropdown;
  final List<int> initialMulti;
  final DateTime? initialDate;
  final void Function(String key, dynamic value) onChanged;
  final String? Function(dynamic value)? extraValidator;

  const DynamicFormField({
    super.key,
    required this.spec,
    required this.onChanged,
    this.initialText,
    this.initialDropdown,
    this.initialMulti = const [],
    this.initialDate,
    this.extraValidator,
  });

  @override
  Widget build(BuildContext context) {
    return switch (spec.kind) {
      FieldKind.text || FieldKind.email || FieldKind.integer => TextFormField(
        initialValue: initialText,
        keyboardType: spec.kind == FieldKind.integer
            ? TextInputType.number
            : (spec.kind == FieldKind.email
                  ? TextInputType.emailAddress
                  : TextInputType.text),
        decoration: InputDecoration(labelText: spec.label, hintText: spec.hint),
        onChanged: (v) => onChanged(spec.key, v),
        validator: (v) {
          final base = _validateText(v);
          if (base != null) return base;
          return extraValidator?.call(v);
        },
      ),
      FieldKind.date => _DateField(
        spec: spec,
        initial: initialDate,
        onChanged: (d) => onChanged(spec.key, d),
        validator: extraValidator,
      ),
      FieldKind.dropdown => DropdownButtonFormField<int>(
        initialValue: initialDropdown,
        decoration: InputDecoration(labelText: spec.label),
        items: [
          for (final o in spec.options)
            DropdownMenuItem(value: o.value, child: Text(o.label)),
        ],
        validator: (v) {
          if (spec.required && v == null) {
            return 'Выберите ${spec.label.toLowerCase()}';
          }
          return extraValidator?.call(v);
        },
        onChanged: (v) {
          onChanged(spec.key, v);
        },
      ),
      FieldKind.multiSelect => MultiSelectField(
        label: spec.label,
        options: spec.options,
        value: initialMulti,
        onChanged: (v) => onChanged(spec.key, v),
        validator: (v) {
          if (spec.required && v.isEmpty) {
            return 'Выберите хотя бы один элемент';
          }
          return extraValidator?.call(v);
        },
      ),
    };
  }

  String? _validateText(String? v) {
    if (spec.required && (v == null || v.trim().isEmpty)) {
      return 'Введите ${spec.label.toLowerCase()}';
    }
    if (spec.maxLength != null && v != null && v.length > spec.maxLength!) {
      return 'Не более ${spec.maxLength} символов';
    }
    if (spec.kind == FieldKind.email) {
      final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
      if (v != null && v.isNotEmpty && !re.hasMatch(v.trim())) {
        return 'Некорректный адрес почты';
      }
    }
    if (spec.kind == FieldKind.integer && v != null && v.isNotEmpty) {
      final n = int.tryParse(v.trim());
      if (n == null) return 'Должно быть целым числом';
      if (spec.minInt != null && n < spec.minInt!) {
        return 'Не меньше ${spec.minInt}';
      }
      if (spec.maxInt != null && n > spec.maxInt!) {
        return 'Не больше ${spec.maxInt}';
      }
    }
    return null;
  }
}

class _DateField extends StatefulWidget {
  final FieldSpec spec;
  final DateTime? initial;
  final ValueChanged<DateTime> onChanged;
  final String? Function(dynamic value)? validator;

  const _DateField({
    required this.spec,
    required this.initial,
    required this.onChanged,
    this.validator,
  });

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  DateTime? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      initialValue: _value,
      validator: (v) {
        if (widget.spec.required && v == null) {
          return 'Выберите ${widget.spec.label.toLowerCase()}';
        }
        return widget.validator?.call(v);
      },
      builder: (field) {
        return InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _value ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              setState(() => _value = picked);
              field.didChange(picked);
              widget.onChanged(picked);
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: widget.spec.label,
              errorText: field.errorText,
            ),
            child: Text(
              _value == null
                  ? 'Не выбрана'
                  : '${_value!.day.toString().padLeft(2, '0')}.'
                        '${_value!.month.toString().padLeft(2, '0')}.'
                        '${_value!.year}',
            ),
          ),
        );
      },
    );
  }
}

class MultiSelectField extends StatelessWidget {
  final String label;
  final List<DropdownOption> options;
  final List<int> value;
  final ValueChanged<List<int>> onChanged;
  final String? Function(List<int>)? validator;

  const MultiSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<List<int>>(
      initialValue: value,
      validator: (v) => validator?.call(v ?? const []),
      builder: (field) {
        return InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            errorText: field.errorText,
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                FilterChip(
                  label: Text(o.label),
                  selected: (field.value ?? const []).contains(o.value),
                  onSelected: (_) {
                    final next = [...(field.value ?? const <int>[])];
                    next.contains(o.value)
                        ? next.remove(o.value)
                        : next.add(o.value);
                    field.didChange(next);
                    onChanged(next);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
