import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../models/note.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<NotesCubit>().addNote(text);
    _controller.clear();
  }

  void _viewNote(Note note) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note.isImportant ? 'Заметка ⭐️' : 'Заметка'),
        content: SingleChildScrollView(child: Text(note.text)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Закрыть')),
        ],
      ),
    );
  }

  Future<void> _editNote(Note note) async {
    final c = TextEditingController(text: note.text);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Редактировать заметку'),
        content: TextField(controller: c, autofocus: true, maxLines: null),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('Сохранить')),
        ],
      ),
    );
    if (!mounted || result == null || result.isEmpty) return;
    context.read<NotesCubit>().updateNote(note.id, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Новая заметка',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _addNote, child: const Text('Сохранить')),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<NotesCubit, NotesState>(
                builder: (context, state) {
                  if (state.notes.isEmpty) {
                    return const Center(child: Text('Заметок пока нет'));
                  }
                  return ListView.builder(
                    itemCount: state.notes.length,
                    itemBuilder: (context, index) {
                      final note = state.notes[index];
                      return Dismissible(
                        key: ValueKey(note.id),
                        background: Container(
                          color: Colors.green,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 16),
                          child: const Icon(Icons.undo, color: Colors.white),
                        ),
                        secondaryBackground: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            context.read<NotesCubit>().setImportant(note.id, false);
                            return false;
                          }
                          return true;
                        },
                        onDismissed: (_) => context.read<NotesCubit>().deleteNote(note.id),
                        child: Card(
                          color: note.isImportant ? Colors.yellow[200] : null,
                          child: InkWell(
                            onDoubleTap: () => context.read<NotesCubit>().toggleImportant(note.id),
                            child: ListTile(
                              title: Text(note.text),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (note.isImportant) const Text('⭐️'),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _editNote(note),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => context.read<NotesCubit>().deleteNote(note.id),
                                  ),
                                ],
                              ),
                              onTap: () => _viewNote(note),
                              onLongPress: () => _editNote(note),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
