import 'package:sembast_web/sembast_web.dart';
import 'package:sembast/sembast.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;
  final _chatsStore = intMapStoreFactory.store('chats');
  final _messagesStore = intMapStoreFactory.store('messages');

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    return await databaseFactoryWeb.openDatabase('chat_app.db');
  }

  // Create a new chat
  Future<int> createChat(String title) async {
    final db = await database;
    return await _chatsStore.add(db, {
      'title': title,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // Get all chats
  Future<List<Map<String, dynamic>>> getAllChats() async {
    final db = await database;
    final records = await _chatsStore.find(db);
    return records.map((record) {
      return {
        'id': record.key,
        ...record.value,
      };
    }).toList();
  }

  // Add message to a chat
  Future<void> addMessage(int chatId, String role, String content) async {
    final db = await database;
    await _messagesStore.add(db, {
      'chatId': chatId,
      'role': role,
      'content': content,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // Get messages for a chat
  Future<List<Map<String, dynamic>>> getMessages(int chatId) async {
    final db = await database;
    final finder = Finder(
      filter: Filter.equals('chatId', chatId),
      sortOrders: [SortOrder('timestamp')],
    );
    final records = await _messagesStore.find(db, finder: finder);
    return records.map((record) {
      return {
        'id': record.key,
        ...record.value,
      };
    }).toList();
  }

  // Update chat title
  Future<void> updateChatTitle(int chatId, String title) async {
    final db = await database;
    await _chatsStore.record(chatId).update(db, {'title': title});
  }

  // Delete a chat and its messages
  Future<void> deleteChat(int chatId) async {
    final db = await database;
    await _chatsStore.record(chatId).delete(db);
    final finder = Finder(filter: Filter.equals('chatId', chatId));
    await _messagesStore.delete(db, finder: finder);
  }
}