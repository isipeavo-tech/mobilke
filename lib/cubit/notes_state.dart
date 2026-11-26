import '../models/note.dart';

class NotesState {
  const NotesState({this.notes = const <Note>[]});

  final List<Note> notes;
}
