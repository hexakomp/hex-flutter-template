import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chat_message.dart';
import 'chat_repository.dart';

/// Provider controlling whether the AI Chat Right Sidebar is open or closed
final chatSidebarOpenProvider = StateProvider<bool>((ref) => true);

/// Provider for ChatRepository
final chatRepositoryProvider = Provider<IChatRepository>((ref) => const LocalChatRepository());

/// Main AI Chat Messages Notifier
final aiChatMessagesProvider =
    StateNotifierProvider<AiChatNotifier, List<ChatMessage>>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return AiChatNotifier(chatRepository: repository);
});

class AiChatNotifier extends StateNotifier<List<ChatMessage>> {
  final IChatRepository _chatRepository;

  AiChatNotifier({IChatRepository? chatRepository})
      : _chatRepository = chatRepository ?? const LocalChatRepository(),
        super([]);

  /// Sends a message and generates a clear, simple AI assistant response
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      role: MessageRole.user,
      content: text.trim(),
      timestamp: DateTime.now(),
    );

    state = [...state, userMessage];

    // Temporary typing indicator
    final tempThinkingId = 'thinking_${DateTime.now().millisecondsSinceEpoch}';
    final thinkingMessage = ChatMessage(
      id: tempThinkingId,
      role: MessageRole.assistant,
      content: 'Typing...',
      timestamp: DateTime.now(),
      isThinking: true,
    );

    state = [...state, thinkingMessage];

    // Simulate response delay
    await Future.delayed(const Duration(milliseconds: 600));

    final replyContent = await _chatRepository.generateReply(text.trim());

    final assistantMessage = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      role: MessageRole.assistant,
      content: replyContent,
      timestamp: DateTime.now(),
      isThinking: false,
    );

    // Replace typing indicator with actual response
    state = [
      for (final msg in state)
        if (msg.id == tempThinkingId) assistantMessage else msg
    ];
  }

  void clearHistory() {
    state = [];
  }
}
