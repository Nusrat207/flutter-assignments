import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/database_service.dart';
import '../services/lm_studio_service.dart';

class ChatState {
  final List<Map<String, dynamic>> chats;
  final List<Map<String, dynamic>> messages;
  final int? currentChatId;
  final bool isLoading;
  final String streamingMessage;

  ChatState({
    required this.chats,
    required this.messages,
    this.currentChatId,
    required this.isLoading,
    required this.streamingMessage,
  });

  ChatState copyWith({
    List<Map<String, dynamic>>? chats,
    List<Map<String, dynamic>>? messages,
    int? currentChatId,
    bool? isLoading,
    String? streamingMessage,
  }) {
    return ChatState(
      chats: chats ?? this.chats,
      messages: messages ?? this.messages,
      currentChatId: currentChatId ?? this.currentChatId,
      isLoading: isLoading ?? this.isLoading,
      streamingMessage: streamingMessage ?? this.streamingMessage,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final DatabaseService _db = DatabaseService();
  final LMStudioService _lmStudio = LMStudioService();

  ChatNotifier()
      : super(ChatState(
          chats: [],
          messages: [],
          isLoading: false,
          streamingMessage: '',
        ));

  Future<void> loadChats() async {
    final chats = await _db.getAllChats();
    chats.sort((a, b) => b['createdAt'].compareTo(a['createdAt']));
    state = state.copyWith(chats: chats);
  }

  Future<void> createNewChat() async {
    final chatId = await _db.createChat('New Chat');
    await loadChats();
    await selectChat(chatId);
  }

  Future<void> selectChat(int chatId) async {
    final messages = await _db.getMessages(chatId);
    state = state.copyWith(
      currentChatId: chatId,
      messages: messages,
      streamingMessage: '',
    );
  }

  Future<void> sendMessage(String content) async {
    if (state.currentChatId == null) return;

    state = state.copyWith(isLoading: true, streamingMessage: '');

    // Add user message
    await _db.addMessage(state.currentChatId!, 'user', content);
    final messages = await _db.getMessages(state.currentChatId!);
    state = state.copyWith(messages: messages);

    // Generate title if this is the first user message
    final userMessages = messages.where((m) => m['role'] == 'user').toList();
    if (userMessages.length == 1) {
      _generateAndUpdateTitle(content);
    }

    try {
      // Prepare conversation history
      final conversationHistory = state.messages.map((msg) {
        return {
          'role': msg['role'] as String,
          'content': msg['content'] as String,
        };
      }).toList();

      // Get AI response stream
      final StringBuffer fullResponse = StringBuffer();

      await for (final chunk in _lmStudio.sendMessageStream(conversationHistory)) {
        fullResponse.write(chunk);
        state = state.copyWith(streamingMessage: fullResponse.toString());
      }

      // Save the complete assistant message
      await _db.addMessage(state.currentChatId!, 'assistant', fullResponse.toString());
      final updatedMessages = await _db.getMessages(state.currentChatId!);
      state = state.copyWith(messages: updatedMessages, streamingMessage: '');
    } catch (e) {
      // Add error message
      await _db.addMessage(state.currentChatId!, 'assistant', 'Error: $e');
      final updatedMessages = await _db.getMessages(state.currentChatId!);
      state = state.copyWith(messages: updatedMessages, streamingMessage: '');
    }

    state = state.copyWith(isLoading: false);
  }

  Future<void> _generateAndUpdateTitle(String firstMessage) async {
    if (state.currentChatId == null) return;

    try {
      final title = await _lmStudio.generateChatTitle(firstMessage);
      await _db.updateChatTitle(state.currentChatId!, title);
      await loadChats();
    } catch (e) {
      // If title generation fails, keep "New Chat"
    }
  }

  Future<void> deleteChat(int chatId) async {
    await _db.deleteChat(chatId);
    if (state.currentChatId == chatId) {
      state = state.copyWith(
        currentChatId: null,
        messages: [],
        streamingMessage: '',
      );
    }
    await loadChats();
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final notifier = ChatNotifier();
  notifier.loadChats();
  return notifier;
});