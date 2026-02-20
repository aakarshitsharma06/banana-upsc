// analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../providers/providers.dart';
import '../../../providers/xp_provider.dart';
import '../../../providers/profile_provider.dart';

final _analyticsDataProvider = FutureProvider((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final client = ref.watch(supabaseClientProvider);
  final diagnostics = await client
      .from('diagnostics')
      .select()
      .eq('user_id', user.id);

  final weeklyStats = await ref.watch(dailyTaskRepositoryProvider)
      .getWeeklyCompletionStats(user.id);

  return (diagnostics: diagnostics as List, weeklyStats: weeklyStats);
});

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xpAsync = ref.watch(xpProvider);
    final analyticsAsync = ref.watch(_analyticsDataProvider);
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Analytics')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // XP & Level Card
            xpAsync.when(
              loading: () => const _LoadingCard(),
              error: (_, __) => const SizedBox.shrink(),
              data: (xp) => _XpLevelCard(xp: xp).animate().fadeIn(delay: 100.ms),
            ),
            const Gap(16),

            // Subject Accuracy Chart
            analyticsAsync.when(
              loading: () => const _LoadingCard(),
              error: (_, __) => const SizedBox.shrink(),
              data: (data) {
                if (data == null || (data.diagnostics as List).isEmpty) {
                  return const _EmptyCard(label: 'No diagnostic data yet');
                }
                // Parse subject accuracy
                final Map<String, double> acc = {};
                for (final d in (data.diagnostics as List)) {
                  final sub = d['subject'] as String;
                  final a = (d['accuracy'] as num).toDouble();
                  if (!acc.containsKey(sub) || acc[sub]! < a) {
                    acc[sub] = a;
                  }
                }
                return Column(
                  children: [
                    _SubjectAccuracyCard(accuracies: acc).animate().fadeIn(delay: 200.ms),
                    const Gap(16),
                    _WeakestSubjectCard(accuracies: acc).animate().fadeIn(delay: 280.ms),
                    const Gap(16),
                    _WeeklyConsistencyCard(stats: data.weeklyStats).animate().fadeIn(delay: 360.ms),
                  ],
                );
              },
            ),

            const Gap(16),

            // Streak & Badges
            xpAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (xp) => _BadgesCard(xp: xp).animate().fadeIn(delay: 440.ms),
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }
}

class _XpLevelCard extends StatelessWidget {
  final dynamic xp;
  const _XpLevelCard({required this.xp});

  @override
  Widget build(BuildContext context) {
    final totalXp = xp?.totalXp ?? 0;
    final level = xp?.level ?? 1;
    final streak = xp?.streakDays ?? 0;
    final progress = AppUtils.levelProgress(totalXp);
    final title = AppUtils.levelTitle(level);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: primaryGradientDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Level $level', style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              _InfoChip(icon: '🔥', label: '$streak day streak'),
            ],
          ),
          const Gap(16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 8,
            ),
          ),
          const Gap(6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$totalXp XP', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Text('Next: ${AppUtils.xpForNextLevel(totalXp)} XP', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const Gap(4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SubjectAccuracyCard extends StatelessWidget {
  final Map<String, double> accuracies;
  const _SubjectAccuracyCard({required this.accuracies});

  Color _color(String subject) {
    const map = {
      'Polity': AppColors.polity,
      'History': AppColors.history,
      'Economy': AppColors.economy,
      'Geography': AppColors.geography,
      'Environment': AppColors.environment,
    };
    return map[subject] ?? AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Subject Accuracy', style: Theme.of(context).textTheme.headlineMedium),
          const Gap(20),
          ...accuracies.entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${AppUtils.subjectEmoji(e.key)} ${e.key}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    Text('${e.value.toStringAsFixed(0)}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _color(e.key))),
                  ],
                ),
                const Gap(6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: e.value / 100,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation(_color(e.key)),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _WeakestSubjectCard extends StatelessWidget {
  final Map<String, double> accuracies;
  const _WeakestSubjectCard({required this.accuracies});

  @override
  Widget build(BuildContext context) {
    if (accuracies.isEmpty) return const SizedBox.shrink();
    final weakest = accuracies.entries.reduce((a, b) => a.value < b.value ? a : b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 24)),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Focus Area', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.error)),
                Text('${weakest.key} needs more attention (${weakest.value.toStringAsFixed(0)}% accuracy)',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyConsistencyCard extends StatelessWidget {
  final Map<String, int> stats;
  const _WeeklyConsistencyCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      return MapEntry(key, stats[key] ?? 0);
    });

    final maxVal = days.map((e) => e.value).fold(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly Consistency', style: Theme.of(context).textTheme.headlineMedium),
          const Gap(20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days.asMap().entries.map((e) {
              final date = DateTime.parse(e.value.key);
              final count = e.value.value;
              final barH = maxVal > 0 ? (count / maxVal) * 80 : 0.0;
              final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
              final dayLabel = labels[date.weekday - 1];
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: 28,
                    height: barH + 8,
                    decoration: BoxDecoration(
                      color: count > 0 ? AppColors.primary : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const Gap(6),
                  Text(dayLabel, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _BadgesCard extends StatelessWidget {
  final dynamic xp;
  const _BadgesCard({required this.xp});

  @override
  Widget build(BuildContext context) {
    final badges = xp?.badges ?? [];
    final streak = xp?.streakDays ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Badges', style: Theme.of(context).textTheme.headlineMedium),
          const Gap(16),
          Row(
            children: [
              _BadgeTile(
                emoji: '🔥',
                label: '7-Day Streak',
                unlocked: badges.contains('week_warrior') || streak >= 7,
              ),
              const Gap(12),
              _BadgeTile(
                emoji: '📅',
                label: '30-Day Streak',
                unlocked: badges.contains('month_master') || streak >= 30,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final String emoji;
  final String label;
  final bool unlocked;
  const _BadgeTile({required this.emoji, required this.label, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unlocked ? AppColors.xpGold.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: unlocked ? AppColors.xpGold : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(unlocked ? emoji : '🔒', style: const TextStyle(fontSize: 28)),
            const Gap(6),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: unlocked ? AppColors.textPrimary : AppColors.textMuted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary))),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String label;
  const _EmptyCard({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Center(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
    );
  }
}
