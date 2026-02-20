import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/utils/app_utils.dart';
import '../models/app_models.dart';

class XpRepository {
  final SupabaseClient _client;
  XpRepository(this._client);

  Future<UserXpModel?> getUserXp(String userId) async {
    final data = await _client
        .from('user_xp')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    if (data == null) return null;
    return UserXpModel.fromJson(data as Map<String, dynamic>);
  }

  Future<UserXpModel> addXp(String userId, int amount) async {
    final current = await getUserXp(userId);
    final todayStr = AppUtils.todayString();

    if (current == null) {
      await _client.from('user_xp').insert({
        'user_id': userId,
        'total_xp': amount,
        'level': AppUtils.xpToLevel(amount),
        'streak_days': 1,
        'last_active_date': todayStr,
        'badges': [],
      });
    } else {
      final newXp = current.totalXp + amount;
      final newLevel = AppUtils.xpToLevel(newXp);
      final newStreak = _calculateStreak(current.lastActiveDate, todayStr, current.streakDays);
      final newBadges = _checkBadges(current.badges, newStreak);

      await _client.from('user_xp').update({
        'total_xp': newXp,
        'level': newLevel,
        'streak_days': newStreak,
        'last_active_date': todayStr,
        'badges': newBadges,
      }).eq('user_id', userId);
    }

    return (await getUserXp(userId))!;
  }

  int _calculateStreak(String? lastActive, String today, int currentStreak) {
    if (lastActive == null) return 1;
    if (lastActive == today) return currentStreak;

    final last = DateTime.parse(lastActive);
    final todayDate = DateTime.parse(today);
    final diff = todayDate.difference(last).inDays;

    if (diff == 1) return currentStreak + 1;
    return 1; // streak broken
  }

  List<String> _checkBadges(List<String> existing, int streak) {
    final badges = List<String>.from(existing);
    if (streak >= 7 && !badges.contains('week_warrior')) {
      badges.add('week_warrior');
    }
    if (streak >= 30 && !badges.contains('month_master')) {
      badges.add('month_master');
    }
    return badges;
  }

  Future<void> ensureUserXpExists(String userId) async {
    final existing = await getUserXp(userId);
    if (existing == null) {
      await _client.from('user_xp').insert({
        'user_id': userId,
        'total_xp': 0,
        'level': 1,
        'streak_days': 0,
        'last_active_date': null,
        'badges': [],
      });
    }
  }
}
