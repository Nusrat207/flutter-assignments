import 'package:sembast/sembast.dart';
import 'package:sembast_web/sembast_web.dart';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  Database? _db; // make nullable

  factory LocalDatabase() => _instance;

  LocalDatabase._internal();

  Future<Database> get database async {
    // just check if already opened
    if (_db != null) return _db!;
    final factory = databaseFactoryWeb;
    _db = await factory.openDatabase('hacker_news.db');
    return _db!;
  }

  final _store = intMapStoreFactory.store('stories');

  Future<void> saveStories(List<Map<String, dynamic>> stories) async {
    final db = await database;
    await _store.delete(db); // clear previous cache
    await _store.addAll(db, stories);
  }

  Future<List<Map<String, dynamic>>> getStories() async {
    final db = await database;
    final records = await _store.find(db);
    return records.map((e) => e.value).toList();
  }

  Future<void> clear() async {
    final db = await database;
    await _store.delete(db);
  }
}
