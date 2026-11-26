import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/cubit/notes_cubit.dart';

void main() {
  group('NotesCubit', () {
    late NotesCubit cubit;

    setUp(() {
      cubit = NotesCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('starts with an empty list', () {
      expect(cubit.state.notes, isEmpty);
    });

    test('adds a trimmed note', () {
      cubit.addNote('  Первая заметка  ');

      expect(cubit.state.notes, hasLength(1));
      expect(cubit.state.notes.single.text, 'Первая заметка');
    });

    test('ignores an empty note', () {
      cubit.addNote('   ');

      expect(cubit.state.notes, isEmpty);
    });

    test('updates an existing note', () {
      cubit.addNote('Старый текст');
      final id = cubit.state.notes.single.id;

      cubit.updateNote(id, '  Новый текст  ');

      expect(cubit.state.notes.single.text, 'Новый текст');
    });

    test('deletes only the selected note', () {
      cubit
        ..addNote('Первая')
        ..addNote('Вторая');
      final id = cubit.state.notes.first.id;

      cubit.deleteNote(id);

      expect(cubit.state.notes, hasLength(1));
      expect(cubit.state.notes.single.text, 'Первая');
    });

    test('toggles important status', () {
      cubit.addNote('Важная');
      final id = cubit.state.notes.single.id;

      cubit.toggleImportant(id);
      expect(cubit.state.notes.single.isImportant, isTrue);

      cubit.toggleImportant(id);
      expect(cubit.state.notes.single.isImportant, isFalse);
    });

    test('restores normal status', () {
      cubit.addNote('Важная');
      final id = cubit.state.notes.single.id;
      cubit.toggleImportant(id);

      cubit.setImportant(id, false);

      expect(cubit.state.notes.single.isImportant, isFalse);
    });
  });
}
