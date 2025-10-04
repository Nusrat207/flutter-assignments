import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';
import '../models/note.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;
  final _store = stringMapStoreFactory.store('notes');

  // Initialize database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // For web, sembast_web uses IndexedDB
    return await databaseFactoryWeb.openDatabase('notes_app.db');
  }

  // Create a new note
  Future<String> createNote(Note note) async {
    final db = await database;
    await _store.record(note.id).put(db, note.toMap());
    return note.id;
  }

  // Get all notes
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final records = await _store.find(db);
    return records.map((record) {
      return Note.fromMap(record.value);
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)); // Sort by most recent
  }

  // Get a single note by ID
  Future<Note?> getNoteById(String id) async {
    final db = await database;
    final record = await _store.record(id).get(db);
    if (record == null) return null;
    return Note.fromMap(record);
  }

  // Update a note
  Future<void> updateNote(Note note) async {
    final db = await database;
    await _store.record(note.id).put(db, note.toMap());
  }

  // Delete a note
  Future<void> deleteNote(String id) async {
    final db = await database;
    await _store.record(id).delete(db);
  }

  // Delete all notes (optional, for testing)
  Future<void> deleteAllNotes() async {
    final db = await database;
    await _store.delete(db);
  }
}