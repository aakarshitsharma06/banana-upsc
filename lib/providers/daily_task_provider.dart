import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/app_models.dart';
import 'providers.dart';
import 'roadmap_provider.dart';

final dailyTasksProvider = FutureProvider<List<DailyTaskModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];

  final repo = ref.watch(dailyTaskRepositoryProvider);
  final existing = await repo.getTodaysTasks(user.id);

  if (existing.isNotEmpty) return existing;

  // Generate from roadmap if none exist
  final roadmap = await ref.watch(roadmapProvider.future);
  if (roadmap == null) return [];

  return repo.generateTodaysTasks(userId: user.id, roadmap: roadmap);
});

class DailyTaskNotifier extends StateNotifier<AsyncValue<List<DailyTaskModel>>> {
  final Ref _ref;
  DailyTaskNotifier(this._ref) : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final tasks = await _ref.read(dailyTasksProvider.future);
      state = AsyncValue.data(tasks);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> completeTask(String taskId, int xpValue) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;

    await _ref.read(dailyTaskRepositoryProvider).completeTask(taskId);
    await _ref.read(xpRepositoryProvider).addXp(user.id, xpValue);

    // Refresh tasks state
    final currentTasks = state.value ?? [];
    state = AsyncValue.data(currentTasks.map((t) {
      if (t.id == taskId) return t.copyWith(completed: true);
      return t;
    }).toList());

    // Invalidate XP provider to refresh
    _ref.invalidate(xpProvider);
  }
}

final dailyTaskNotifierProvider = StateNotifierProvider<DailyTaskNotifier, AsyncValue<List<DailyTaskModel>>>(
  (ref) => DailyTaskNotifier(ref),
);
