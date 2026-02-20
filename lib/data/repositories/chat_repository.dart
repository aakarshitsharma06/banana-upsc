import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/app_utils.dart';
import '../models/app_models.dart';

class ChatRepository {
  final SupabaseClient _client;
  final _uuid = const Uuid();
  static const int dailyMessageLimit = 10;

  ChatRepository(this._client);

  Future<List<ChatMessage>> getRecentHistory(String userId, {int limit = 20}) async {
    final data = await _client
        .from('chat_messages')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true)
        .limit(limit);
    return (data as List)
        .map((j) => ChatMessage.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<int> getTodayMessageCount(String userId) async {
    final today = AppUtils.todayString();
    final data = await _client
        .from('chat_messages')
        .select('id')
        .eq('user_id', userId)
        .eq('role', 'user')
        .gte('created_at', '${today}T00:00:00');
    return (data as List).length;
  }

  Future<ChatMessage> saveMessage({
    required String userId,
    required String role,
    required String content,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    await _client.from('chat_messages').insert({
      'id': id,
      'user_id': userId,
      'role': role,
      'content': content,
      'created_at': now.toIso8601String(),
    });
    return ChatMessage(
      id: id,
      userId: userId,
      role: role,
      content: content,
      createdAt: now,
    );
  }

  bool isWithinDailyLimit(int todayCount) => todayCount < dailyMessageLimit;
}
