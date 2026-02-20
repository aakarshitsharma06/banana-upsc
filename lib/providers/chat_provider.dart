import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/app_models.dart';
import '../data/repositories/gemini_repository.dart';
import 'providers.dart';

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final int todayMessageCount;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.todayMessageCount = 0,
    this.error,
  });

  bool get isAtLimit => todayMessageCount >= 10;
  int get remaining => 10 - todayMessageCount;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    int? todayMessageCount,
    String? error,
  }) => ChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    todayMessageCount: todayMessageCount ?? this.todayMessageCount,
    error: error,
  );
}

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;

  ChatNotifier(this._ref) : super(const ChatState()) {
    _init();
  }

  Future<void> _init() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;

    final repo = _ref.read(chatRepositoryProvider);
    final history = await repo.getRecentHistory(user.id);
    final count = await repo.getTodayMessageCount(user.id);

    state = state.copyWith(messages: history, todayMessageCount: count);
  }

  Future<void> sendMessage(String text) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    if (state.isAtLimit) return;

    final chatRepo = _ref.read(chatRepositoryProvider);
    final geminiRepo = _ref.read(geminiRepositoryProvider);

    // Save user message
    final userMsg = await chatRepo.saveMessage(
      userId: user.id,
      role: 'user',
      content: text,
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      todayMessageCount: state.todayMessageCount + 1,
    );

    try {
      // Build context from recent history
      final history = state.messages
          .take(state.messages.length - 1)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final xp = await _ref.read(xpProvider.future);
      final userContext = '''
XP: ${xp?.totalXp ?? 0}, Level: ${xp?.level ?? 1}, Streak: ${xp?.streakDays ?? 0} days
''';

      final reply = await geminiRepo.sendMentorMessage(
        message: text,
        userContext: userContext,
        history: history,
      );

      final modelMsg = await chatRepo.saveMessage(
        userId: user.id,
        role: 'model',
        content: reply,
      );

      state = state.copyWith(
        messages: [...state.messages, modelMsg],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to get response. Please try again.',
      );
    }
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>(
  (ref) => ChatNotifier(ref),
);
