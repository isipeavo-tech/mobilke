class Note {
  const Note({
    required this.id,
    required this.text,
    required this.createdAt,
    this.isImportant = false,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final bool isImportant;

  Note copyWith({String? text, bool? isImportant}) {
    return Note(
      id: id,
      text: text ?? this.text,
      createdAt: createdAt,
      isImportant: isImportant ?? this.isImportant,
    );
  }
}
