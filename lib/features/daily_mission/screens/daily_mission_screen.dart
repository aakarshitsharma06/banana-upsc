import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/app_models.dart';
import '../../../providers/daily_task_provider.dart';
import '../../../providers/xp_provider.dart';
import '../../../providers/providers.dart';
import '../../../providers/profile_provider.dart';

class DailyMissionScreen extends ConsumerWidget {
  const DailyMissionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(dailyTaskNotifierProvider);
    final xpAsync = ref.watch(xpProvider);
    final profileAsync = ref.watch(profileProvider);

    final name = profileAsync.value?.name.split(' ').first ?? 'Aspirant';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_greeting(), style: Theme.of(context).textTheme.bodyMedium),
                            Text(name, style: Theme.of(context).textTheme.displayMedium),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('🍌', style: TextStyle(fontSize: 24)),
                        ),
                      ],
                    ).animate().fadeIn(delay: 100.ms),
                    const Gap(20),

                    // XP / Streak row
                    xpAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (xp) => _XpStreakRow(xp: xp),
                    ).animate().fadeIn(delay: 180.ms),

                    const Gap(24),
                    Text('Today\'s Missions', style: Theme.of(context).textTheme.headlineMedium).animate().fadeIn(delay: 220.ms),
                    const Gap(4),
                    Text(AppUtils.formatDate(DateTime.now()), style: Theme.of(context).textTheme.bodyMedium).animate().fadeIn(delay: 260.ms),
                    const Gap(16),
                  ],
                ),
              ),
            ),

            // Tasks
            tasksAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: Center(child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)),
                )),
              ),
              error: (e, _) => SliverToBoxAdapter(child: Center(child: Text('$e'))),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const SliverToBoxAdapter(child: _EmptyMissionsView());
                }
                final completed = tasks.where((t) => t.completed).length;
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _ProgressRow(completed: completed, total: tasks.length),
                      const Gap(16),
                      ...tasks.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TaskCard(task: e.value, index: e.key)
                            .animate().fadeIn(delay: (e.key * 80).ms).slideY(begin: 0.05),
                      )),
                      const Gap(20),
                      if (completed == tasks.length) _AllDoneCard().animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
                      const Gap(40),
                    ]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

class _XpStreakRow extends StatelessWidget {
  final UserXpModel? xp;
  const _XpStreakRow({required this.xp});

  @override
  Widget build(BuildContext context) {
    final totalXp = xp?.totalXp ?? 0;
    final level = xp?.level ?? 1;
    final streak = xp?.streakDays ?? 0;
    final progress = AppUtils.levelProgress(totalXp);

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('⚡', style: TextStyle(fontSize: 14)),
                  const Gap(4),
                  Text('Level $level', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.levelPurple)),
                ]),
                const Gap(6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation(AppColors.levelPurple),
                    minHeight: 6,
                  ),
                ),
                const Gap(4),
                Text('$totalXp XP', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
        ),
        const Gap(12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Column(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 24)),
              Text('$streak', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.streakOrange)),
              const Text('day streak', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final int completed;
  final int total;
  const _ProgressRow({required this.completed, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total > 0 ? completed / total : 0,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation(AppColors.success),
              minHeight: 8,
            ),
          ),
        ),
        const Gap(12),
        Text('$completed/$total done', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final DailyTaskModel task;
  final int index;
  const _TaskCard({required this.task, required this.index});

  IconData get _typeIcon {
    switch (task.taskType) {
      case 'revision': return Icons.refresh_outlined;
      case 'pyq': return Icons.quiz_outlined;
      default: return Icons.menu_book_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: task.completed ? null : () {
        ref.read(dailyTaskNotifierProvider.notifier).completeTask(task.id, task.xpValue);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: task.completed ? AppColors.success.withOpacity(0.06) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.completed ? AppColors.success.withOpacity(0.3) : Colors.transparent,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: task.completed ? AppColors.success.withOpacity(0.15) : AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                task.completed ? Icons.check_circle : _typeIcon,
                color: task.completed ? AppColors.success : AppColors.primary,
                size: 22,
              ),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppUtils.subjectEmoji(task.subject)} ${task.subject}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                  ),
                  const Gap(3),
                  Text(
                    task.taskTitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: task.completed ? AppColors.textMuted : AppColors.textPrimary,
                      decoration: task.completed ? TextDecoration.lineThrough : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Gap(10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.xpGold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('+${task.xpValue} XP', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB8860B))),
                ),
                const Gap(4),
                _TaskTypeBadge(type: task.taskType),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTypeBadge extends StatelessWidget {
  final String type;
  const _TaskTypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final labels = {'study': 'Study', 'revision': 'Revise', 'pyq': 'PYQ'};
    final colors = {'study': AppColors.primary, 'revision': AppColors.info, 'pyq': AppColors.accent};
    final color = colors[type] ?? AppColors.primary;
    return Text(labels[type] ?? type, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600));
  }
}

class _AllDoneCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A6B5C), Color(0xFF2A9D8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 36)),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('All done for today!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                const Gap(4),
                const Text('Great consistency. Come back tomorrow!', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMissionsView extends StatelessWidget {
  const _EmptyMissionsView();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          const Text('📋', style: TextStyle(fontSize: 48)),
          const Gap(16),
          Text('No missions yet', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
          const Gap(8),
          Text('Complete onboarding to generate your daily missions.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
