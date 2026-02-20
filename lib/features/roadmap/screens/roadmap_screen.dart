import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/roadmap_model.dart';
import '../../../providers/roadmap_provider.dart';
import '../../../providers/xp_provider.dart';

class RoadmapScreen extends ConsumerWidget {
  const RoadmapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roadmapAsync = ref.watch(roadmapProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Your Roadmap'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.map_outlined, color: AppColors.primary),
          ),
        ],
      ),
      body: roadmapAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary))),
        error: (e, _) => _ErrorView(message: e.toString()),
        data: (roadmap) {
          if (roadmap == null) return const _NoRoadmapView();
          return _RoadmapContent(roadmap: roadmap);
        },
      ),
    );
  }
}

class _RoadmapContent extends StatelessWidget {
  final RoadmapModel roadmap;
  const _RoadmapContent({required this.roadmap});

  @override
  Widget build(BuildContext context) {
    final weeks = roadmap.sortedWeekKeys;
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: weeks.length + 1,
      separatorBuilder: (_, __) => const Gap(12),
      itemBuilder: (context, i) {
        if (i == 0) {
          return _RoadmapHeader(roadmap: roadmap);
        }
        final key = weeks[i - 1];
        final tasks = roadmap.weeks[key]!;
        return _WeekCard(weekKey: key, tasks: tasks, index: i - 1)
            .animate().fadeIn(delay: (i * 60).ms).slideY(begin: 0.05);
      },
    );
  }
}

class _RoadmapHeader extends StatelessWidget {
  final RoadmapModel roadmap;
  const _RoadmapHeader({required this.roadmap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: primaryGradientDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🗺️', style: TextStyle(fontSize: 32)),
          const Gap(12),
          Text('12-Week UPSC Plan', style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white)),
          const Gap(6),
          Text(
            'Generated ${AppUtils.formatDate(roadmap.generatedAt)}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const Gap(16),
          Row(children: [
            _StatChip(label: '${roadmap.weeks.length} Weeks', icon: Icons.calendar_today_outlined),
            const Gap(8),
            _StatChip(label: '${roadmap.weeks.values.expand((t) => t).length} Tasks', icon: Icons.task_outlined),
          ]),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _StatChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const Gap(6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _WeekCard extends StatefulWidget {
  final String weekKey;
  final List<RoadmapTask> tasks;
  final int index;
  const _WeekCard({required this.weekKey, required this.tasks, required this.index});

  @override
  State<_WeekCard> createState() => _WeekCardState();
}

class _WeekCardState extends State<_WeekCard> {
  bool _expanded = false;

  String get _weekLabel {
    final num = widget.weekKey.replaceAll(RegExp(r'[^0-9]'), '');
    return 'Week $num';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(child: Text(
                      widget.weekKey.replaceAll(RegExp(r'[^0-9]'), ''),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 16),
                    )),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_weekLabel, style: Theme.of(context).textTheme.titleLarge),
                        Text('${widget.tasks.length} tasks', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  Icon(_expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: AppColors.textMuted),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: widget.tasks.map((t) => _TaskRow(task: t)).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final RoadmapTask task;
  const _TaskRow({required this.task});

  @override
  Widget build(BuildContext context) {
    final emoji = AppUtils.subjectEmoji(task.subject);
    final diffColor = task.difficulty == 'Hard' ? AppColors.error
        : task.difficulty == 'Medium' ? AppColors.warning
        : AppColors.success;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const Gap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.subject, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                const Gap(2),
                Text(task.task, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: diffColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(task.difficulty, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: diffColor)),
          ),
        ],
      ),
    );
  }
}

class _NoRoadmapView extends StatelessWidget {
  const _NoRoadmapView();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🗺️', style: TextStyle(fontSize: 64)),
            const Gap(16),
            Text('No roadmap yet', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const Gap(8),
            Text('Complete the diagnostic test to generate your personalized roadmap.',
                style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Error: $message', style: const TextStyle(color: AppColors.error)));
  }
}
