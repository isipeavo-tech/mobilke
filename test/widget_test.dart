import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/main.dart';

void main() {
  testWidgets('supports note gestures for grade 4 and 5', (tester) async {
    await tester.pumpWidget(const NotesApp());

    await tester.enterText(find.byType(TextField).first, 'Купить молоко');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    final noteFinder = find.text('Купить молоко');
    expect(noteFinder, findsOneWidget);

    await tester.tap(noteFinder);
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Закрыть'), findsOneWidget);
    await tester.tap(find.text('Закрыть'));
    await tester.pumpAndSettle();

    await tester.tap(noteFinder);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(noteFinder);
    await tester.pumpAndSettle();
    expect(find.text('⭐️'), findsOneWidget);

    await tester.longPress(noteFinder);
    await tester.pumpAndSettle();
    final dialogTextField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogTextField, 'Купить хлеб');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Сохранить'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Купить хлеб'), findsOneWidget);

    await tester.drag(find.text('Купить хлеб'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('⭐️'), findsNothing);

    await tester.drag(find.text('Купить хлеб'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Купить хлеб'), findsNothing);
    expect(find.text('Пока нет заметок'), findsOneWidget);
  });
}
