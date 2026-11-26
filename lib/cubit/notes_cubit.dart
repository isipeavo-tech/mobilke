import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/note.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit() : super(const NotesState());

  int _nextId = 0;

  void addNote(String text) {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      return;
    }

    final note = Note(
      id: (_nextId++).toString(),
      text: trimmedText,
      createdAt: DateTime.now(),
    );

    emit(NotesState(notes: List<Note>.unmodifiable([note, ...state.notes])));
  }

  void updateNote(String id, String text) {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      return;
    }

    emit(
      NotesState(
        notes: List<Note>.unmodifiable([
          for (final note in state.notes)
            if (note.id == id) note.copyWith(text: trimmedText) else note,
        ]),
      ),
    );
  }

  void deleteNote(String id) {
    emit(
      NotesState(
        notes: List<Note>.unmodifiable(
          state.notes.where((note) => note.id != id),
        ),
      ),
    );
  }

  void toggleImportant(String id) {
    emit(
      NotesState(
        notes: List<Note>.unmodifiable([
          for (final note in state.notes)
            if (note.id == id)
              note.copyWith(isImportant: !note.isImportant)
            else
              note,
        ]),
      ),
    );
  }

  void setImportant(String id, bool isImportant) {
    emit(
      NotesState(
        notes: List<Note>.unmodifiable([
          for (final note in state.notes)
            if (note.id == id) note.copyWith(isImportant: isImportant) else note,
        ]),
      ),
    );
  }
}
