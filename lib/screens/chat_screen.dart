import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/chat_provider.dart';
import '../providers/theme_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSidebarCollapsed = false;
  int _sidebarKey = 0; // Key to trigger sidebar animation
  int _chatKey = 0; // Key to trigger chat messages animation

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 768;
    final chatState = ref.watch(chatProvider);
    final themeMode = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    
    // Auto-collapse on small screens
    if (isSmallScreen && !_isSidebarCollapsed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isSidebarCollapsed = true;
          });
        }
      });
    }

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _isSidebarCollapsed ? 70 : 280,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                ],
              ),
              border: Border(
                right: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                // Header with gradient
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                        Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.2),
                      ],
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Menu toggle button
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () {
                            setState(() {
                              _isSidebarCollapsed = !_isSidebarCollapsed;
                              _sidebarKey++;
                            });
                          },
                          icon: Icon(
                            _isSidebarCollapsed ? Icons.menu_rounded : Icons.menu_open_rounded,
                            size: 24,
                          ),
                          tooltip: _isSidebarCollapsed ? 'Expand' : 'Collapse',
                        ),
                      ),
                      // Theme toggle (only show when expanded)
                      if (!_isSidebarCollapsed)
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () {
                              themeNotifier.toggleTheme();
                            },
                            icon: Icon(
                              themeNotifier.isDarkMode 
                                  ? Icons.light_mode_rounded 
                                  : Icons.dark_mode_rounded,
                              size: 22,
                            ),
                            tooltip: themeNotifier.isDarkMode 
                                ? 'Light Mode' 
                                : 'Dark Mode',
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Theme toggle for collapsed state
                if (_isSidebarCollapsed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: () {
                          themeNotifier.toggleTheme();
                        },
                        icon: Icon(
                          themeNotifier.isDarkMode 
                              ? Icons.light_mode_rounded 
                              : Icons.dark_mode_rounded,
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 8),
                
                // New Chat Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _isSidebarCollapsed
                      ? Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.secondary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () {
                              ref.read(chatProvider.notifier).createNewChat();
                            },
                            icon: const Icon(Icons.add_rounded, size: 24),
                            tooltip: 'New Chat',
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.secondary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ref.read(chatProvider.notifier).createNewChat();
                            },
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'New Chat',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                              shadowColor: Colors.transparent,
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 12),
                if (!_isSidebarCollapsed)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Recent Chats',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 4),
                // Chat list
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (_isSidebarCollapsed) {
                        // Collapsed view - show only icons
                        return ListView.builder(
                          key: ValueKey('collapsed_$_sidebarKey'),
                          itemCount: chatState.chats.length,
                          itemBuilder: (context, index) {
                            final chat = chatState.chats[index];
                            final isSelected = chat['id'] == chatState.currentChatId;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 4.0,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primaryContainer
                                      : Theme.of(context).colorScheme.surfaceContainer.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: IconButton(
                                  onPressed: () {
                                    ref.read(chatProvider.notifier).selectChat(chat['id']);
                                    setState(() {
                                      _chatKey++;
                                    });
                                  },
                                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                                  tooltip: chat['title'],
                                ),
                              ),
                            )
                                .animate(key: ValueKey('icon_${chat['id']}_$_sidebarKey'))
                                .fadeIn(
                                  duration: 300.ms,
                                  delay: (50 * index).ms,
                                )
                                .slideX(
                                  begin: -0.3,
                                  end: 0,
                                  duration: 400.ms,
                                  delay: (50 * index).ms,
                                  curve: Curves.easeOut,
                                )
                                .scale(
                                  begin: const Offset(0.8, 0.8),
                                  end: const Offset(1, 1),
                                  duration: 400.ms,
                                  delay: (50 * index).ms,
                                );
                          },
                        );
                      } else {
                        // Expanded view - show full chat list
                        return ListView.builder(
                          key: ValueKey('expanded_$_sidebarKey'),
                          itemCount: chatState.chats.length,
                          itemBuilder: (context, index) {
                            final chat = chatState.chats[index];
                            final isSelected = chat['id'] == chatState.currentChatId;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 4.0,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? LinearGradient(
                                          colors: [
                                            Theme.of(context).colorScheme.primaryContainer,
                                            Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
                                          ],
                                        )
                                      : null,
                                  color: isSelected ? null : Theme.of(context).colorScheme.surfaceContainer.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  leading: Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 20,
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                                  title: Text(
                                    chat['title'],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                      fontSize: 14,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Theme.of(context).colorScheme.error.withOpacity(0.7),
                                    ),
                                    onPressed: () {
                                      ref.read(chatProvider.notifier).deleteChat(chat['id']);
                                    },
                                  ),
                                  onTap: () {
                                    ref.read(chatProvider.notifier).selectChat(chat['id']);
                                    setState(() {
                                      _chatKey++;
                                    });
                                  },
                                ),
                              ),
                            )
                                .animate(key: ValueKey('tile_${chat['id']}_$_sidebarKey'))
                                .fadeIn(
                                  duration: 300.ms,
                                  delay: (50 * index).ms,
                                )
                                .slideX(
                                  begin: -0.5,
                                  end: 0,
                                  duration: 400.ms,
                                  delay: (50 * index).ms,
                                  curve: Curves.easeOutCubic,
                                )
                                .shimmer(
                                  delay: (400 + 50 * index).ms,
                                  duration: 600.ms,
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                );
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          // Chat Area
          Expanded(
            child: Builder(
              builder: (context) {
                if (chatState.currentChatId == null) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.surface,
                          Theme.of(context).colorScheme.surfaceContainerLow,
                        ],
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primaryContainer,
                                  Theme.of(context).colorScheme.secondaryContainer,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 64,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Start a Conversation',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Select a chat or create a new one',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                return Column(
                  children: [
                    // Chat header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                            Theme.of(context).colorScheme.surface,
                          ],
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.chat_bubble_rounded,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              chatState.chats
                                  .firstWhere(
                                    (chat) => chat['id'] == chatState.currentChatId,
                                    orElse: () => {'title': 'Chat'},
                                  )['title'],
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Messages
                    Expanded(
                      child: ListView.builder(
                        key: ValueKey('messages_$_chatKey'),
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: chatState.messages.length + 
                            (chatState.streamingMessage.isNotEmpty ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Show streaming message as the last item
                          if (index == chatState.messages.length && 
                              chatState.streamingMessage.isNotEmpty) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.of(context).size.width * 0.7,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: MarkdownBody(
                                  data: chatState.streamingMessage,
                                  selectable: true,
                                  styleSheet: MarkdownStyleSheet(
                                    p: TextStyle(
                                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                                    ),
                                    code: TextStyle(
                                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                    codeblockDecoration: BoxDecoration(
                                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 300.ms)
                                .slideX(
                                  begin: -0.2,
                                  end: 0,
                                  duration: 400.ms,
                                  curve: Curves.easeOut,
                                );
                          }
                          
                          final message = chatState.messages[index];
                          final isUser = message['role'] == 'user';
                          
                          return Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.7,
                              ),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? Theme.of(context).colorScheme.primaryContainer
                                    : Theme.of(context).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: isUser
                                  ? Text(
                                      message['content'],
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                                      ),
                                    )
                                  : MarkdownBody(
                                      data: message['content'],
                                      selectable: true,
                                      styleSheet: MarkdownStyleSheet(
                                        p: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                        ),
                                        strong: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        em: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                          fontStyle: FontStyle.italic,
                                        ),
                                        code: TextStyle(
                                          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                          color: Theme.of(context).colorScheme.onSurface,
                                          fontFamily: 'monospace',
                                        ),
                                        codeblockDecoration: BoxDecoration(
                                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        codeblockPadding: const EdgeInsets.all(12),
                                        blockquote: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer.withOpacity(0.8),
                                        ),
                                        blockquoteDecoration: BoxDecoration(
                                          border: Border(
                                            left: BorderSide(
                                              color: Theme.of(context).colorScheme.primary,
                                              width: 4,
                                            ),
                                          ),
                                        ),
                                        h1: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        h2: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        h3: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        listBullet: TextStyle(
                                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                                        ),
                                      ),
                                    ),
                            ),
                          )
                              .animate(key: ValueKey('msg_${message['id']}_$_chatKey'))
                              .fadeIn(
                                duration: 500.ms,
                                delay: (40 * index).ms,
                              )
                              .slideX(
                                begin: isUser ? 0.4 : -0.4,
                                end: 0,
                                duration: 600.ms,
                                delay: (40 * index).ms,
                                curve: Curves.easeOutCubic,
                              )
                              .scale(
                                begin: const Offset(0.85, 0.85),
                                end: const Offset(1, 1),
                                duration: 600.ms,
                                delay: (40 * index).ms,
                                curve: Curves.easeOutBack,
                              );
                        },
                      ),
                    ),
                    // Loading indicator
                    if (chatState.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(),
                      ),
                    // Input
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5),
                                  width: 1,
                                ),
                              ),
                              child: TextField(
                                controller: _messageController,
                                decoration: InputDecoration(
                                  hintText: 'Type your message...',
                                  hintStyle: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                                maxLines: null,
                                textCapitalization: TextCapitalization.sentences,
                                onSubmitted: (value) {
                                  if (value.trim().isNotEmpty) {
                                    ref.read(chatProvider.notifier).sendMessage(value.trim());
                                    _messageController.clear();
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Theme.of(context).colorScheme.primary,
                                  Theme.of(context).colorScheme.secondary,
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: IconButton(
                              onPressed: chatState.isLoading
                                  ? null
                                  : () {
                                      if (_messageController.text.trim().isNotEmpty) {
                                        ref.read(chatProvider.notifier).sendMessage(_messageController.text.trim());
                                        _messageController.clear();
                                      }
                                    },
                              icon: Icon(
                                Icons.send_rounded,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}