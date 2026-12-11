import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kennel_club/core/form_fields.dart';
import 'package:kennel_club/core/theme.dart';

void main() {
  testWidgets('EntityFormScaffold renders fields and save button',
      (tester) async {
    final key = GlobalKey<FormState>();
    var saved = false;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: EntityFormScaffold(
          title: 'Тест',
          formKey: key,
          fields: const [Text('Поле')],
          saving: false,
          onSave: () => saved = true,
          onCancel: () {},
        ),
      ),
    ));
    expect(find.text('Тест'), findsOneWidget);
    expect(find.text('Поле'), findsOneWidget);
    await tester.tap(find.text('Сохранить'));
    expect(saved, isTrue);
  });

  testWidgets('MultiSelectField toggles chips', (tester) async {
    var value = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => MultiSelectField(
            label: 'Собаки',
            options: const [
              DropdownOption('d1', 'Рекс'),
              DropdownOption('d2', 'Белла'),
            ],
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    ));
    expect(find.text('Рекс'), findsOneWidget);
    await tester.tap(find.text('Рекс'));
    await tester.pump();
    expect(value, ['d1']);
  });
}