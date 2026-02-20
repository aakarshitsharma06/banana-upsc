import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../providers/providers.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/xp_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final xpAsync = ref.watch(xpProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary))),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (profile) => profile == null
            ? const Center(child: Text('Profile not found'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Avatar circle
                    Container(
                      width: 88, height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: Center(
                        child: Text(
                          profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                    ).animate().scale(delay: 100.ms),
                    const Gap(14),
                    Text(profile.name, style: Theme.of(context).textTheme.headlineLarge).animate().fadeIn(delay: 180.ms),
                    Text(profile.email, style: Theme.of(context).textTheme.bodyMedium).animate().fadeIn(delay: 220.ms),
                    const Gap(8),

                    // Level badge
                    xpAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (xp) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.levelPurple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${AppUtils.levelTitle(xp?.level ?? 1)} · Level ${xp?.level ?? 1}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.levelPurple),
                        ),
                      ).animate().fadeIn(delay: 260.ms),
                    ),
                    const Gap(28),

                    // Info cards
                    _InfoCard(
                      title: 'UPSC Journey',
                      items: [
                        _InfoItem('Attempt Stage', profile.attemptStage ?? 'Not set'),
                        _InfoItem('Target Year', profile.targetYear?.toString() ?? 'Not set'),
                        _InfoItem('Attempt #', profile.attemptNumber?.toString() ?? 'Not set'),
                      ],
                    ).animate().fadeIn(delay: 300.ms),
                    const Gap(14),
                    _InfoCard(
                      title: 'Academic Background',
                      items: [
                        _InfoItem('Graduation', profile.graduationBackground ?? 'Not set'),
                        _InfoItem('Optional Subject', profile.optionalSubject ?? 'Not set'),
                      ],
                    ).animate().fadeIn(delay: 360.ms),

                    const Gap(14),
                    xpAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (xp) => _InfoCard(
                        title: 'Progress Stats',
                        items: [
                          _InfoItem('Total XP', '${xp?.totalXp ?? 0} XP'),
                          _InfoItem('Current Level', '${xp?.level ?? 1}'),
                          _InfoItem('Day Streak', '${xp?.streakDays ?? 0} days 🔥'),
                          _InfoItem('Badges Earned', '${xp?.badges.length ?? 0}'),
                        ],
                      ).animate().fadeIn(delay: 420.ms),
                    ),

                    const Gap(28),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await ref.read(authRepositoryProvider).signOut();
                          if (context.mounted) context.go('/login');
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign Out'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error, width: 1.5)),
                      ),
                    ).animate().fadeIn(delay: 480.ms),
                    const Gap(32),
                  ],
                ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<_InfoItem> items;
  const _InfoCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const Gap(12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.label, style: Theme.of(context).textTheme.bodyMedium),
                Text(item.value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}
