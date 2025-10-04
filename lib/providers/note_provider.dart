import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';
import '../services/database_service.dart';

part 'note_provider.g.dart';

@riverpod
class NoteList extends _$NoteList {
  final DatabaseService _db = DatabaseService();

  @override
  Future<List<Note>> build() async {
    return await _db.getAllNotes();
  }

  // Add a new note
  Future<void> addNote(String title, String content) async {
    final now = DateTime.now();
    final note = Note(
      id: const Uuid().v4(),
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );

    await _db.createNote(note);
    
    // Refresh the list
    ref.invalidateSelf();
  }

  // Update an existing note
  Future<void> updateNote(Note note, String title, String content) async {
    final updatedNote = note.copyWith(
      title: title,
      content: content,
      updatedAt: DateTime.now(),
    );

    await _db.updateNote(updatedNote);
    
    // Refresh the list
    ref.invalidateSelf();
  }

  // Delete a note
  Future<void> deleteNote(String id) async {
    await _db.deleteNote(id);
    
    // Refresh the list
    ref.invalidateSelf();
  }

  // Get a single note by ID
  Future<Note?> getNoteById(String id) async {
    return await _db.getNoteById(id);
  }
}