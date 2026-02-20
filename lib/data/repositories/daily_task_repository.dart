import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/app_utils.dart';
import '../models/app_models.dart';
import '../models/roadmap_model.dart';

class DailyTaskRepository {
  final SupabaseClient _client;
  final _uuid = const Uuid();

  DailyTaskRepository(this._client);

  Future<List<DailyTaskModel>> getTodaysTasks(String userId) async {
    final today = AppUtils.todayString();
    final data = await _client
        .from('daily_tasks')
        .select()
        .eq('user_id', userId)
        .eq('date', today)
        .order('created_at');
    return (data as List)
        .map((j) => DailyTaskModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<DailyTaskModel>> generateTodaysTasks({
    required String userId,
    required RoadmapModel roadmap,
  }) async {
    final today = AppUtils.todayString();

    // Determine week number based on days since roadmap generation
    final daysSince = DateTime.now().difference(roadmap.generatedAt).inDays;
    final weekNumber = (daysSince / 7).floor() + 1;
    final weekKey = 'week_$weekNumber';

    final weekTasks = roadmap.weeks[weekKey] ?? roadmap.weeks.values.first;

    // Pick tasks by type
    final studyTasks = weekTasks.where((t) => t.type == 'study').toList();
    final revisionTasks = weekTasks.where((t) => t.type == 'revision').toList();
    final pyqTasks = weekTasks.where((t) => t.type == 'pyq').toList();

    final selected = <RoadmapTask>[];
    // 2 study + 1 revision + 1 pyq
    studyTasks.shuffle();
    revisionTasks.shuffle();
    pyqTasks.shuffle();

    selected.addAll(studyTasks.take(2));
    if (revisionTasks.isNotEmpty) selected.add(revisionTasks.first);
    if (pyqTasks.isNotEmpty) selected.add(pyqTasks.first);

    // Fallback: if not enough typed tasks, just take any 4
    if (selected.length < 4) {
      weekTasks.shuffle();
      selected.addAll(weekTasks.take(4 - selected.length));
    }

    final tasksToInsert = selected.map((t) => {
      'id': _uuid.v4(),
      'user_id': userId,
      'date': today,
      'task_title': t.task,
      'task_type': t.type,
      'subject': t.subject,
      'completed': false,
      'xp_value': t.difficulty == 'Hard' ? 20 : t.difficulty == 'Medium' ? 15 : 10,
      'created_at': DateTime.now().toIso8601String(),
    }).toList();

    await _client.from('daily_tasks').insert(tasksToInsert);
    return getTodaysTasks(userId);
  }

  Future<void> completeTask(String taskId) async {
    await _client
        .from('daily_tasks')
        .update({'completed': true})
        .eq('id', taskId);
  }

  Future<Map<String, int>> getWeeklyCompletionStats(String userId) async {
    final data = await _client
        .from('daily_tasks')
        .select('date, completed')
        .eq('user_id', userId)
        .gte('date', _sevenDaysAgo());

    final stats = <String, int>{};
    for (final row in (data as List)) {
      final date = row['date'] as String;
      if (row['completed'] == true) {
        stats[date] = (stats[date] ?? 0) + 1;
      }
    }
    return stats;
  }

  String _sevenDaysAgo() {
    final d = DateTime.now().subtract(const Duration(days: 7));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
