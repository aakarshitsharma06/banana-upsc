import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/profile_model.dart';
import '../../../providers/providers.dart';
import '../../../providers/profile_provider.dart';

class BasicInfoScreen extends ConsumerStatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  ConsumerState<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends ConsumerState<BasicInfoScreen> {
  static const _graduations = ['Engineering', 'Medical', 'Arts/Humanities', 'Commerce', 'Science', 'Law', 'Other'];
  static const _optionals = ['PSIR', 'History', 'Geography', 'Sociology', 'Public Administration', 'Economics', 'Philosophy', 'Hindi Literature', 'None/Undecided'];
  static const _stages = ['Beginner (1st attempt)', 'Gave Prelims', 'Gave Mains'];

  String? _graduation;
  String? _optional;
  String? _stage;
  int? _targetYear;
  int? _attemptNumber;
  bool _isLoading = false;
  final _targetYearCtrl = TextEditingController(text: '2026');
  final _attemptNumCtrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _targetYearCtrl.dispose();
    _attemptNumCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_graduation == null || _stage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) return;
      final repo = ref.read(authRepositoryProvider);
      final profile = await repo.getProfile(user.id);
      if (profile == null) return;
      await repo.upsertProfile(profile.copyWith(
        graduationBackground: _graduation,
        optionalSubject: _optional,
        attemptStage: _stage?.split(' ').first,
        targetYear: int.tryParse(_targetYearCtrl.text),
        attemptNumber: int.tryParse(_attemptNumCtrl.text),
      ));
      if (mounted) context.go('/onboarding/diagnostic');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator
              _StepIndicator(currentStep: 1, totalSteps: 2),
              const Gap(32),
              Text('Tell us about you', style: Theme.of(context).textTheme.displayMedium)
                  .animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),
              const Gap(6),
              Text('We\'ll personalize your roadmap based on your background', style: Theme.of(context).textTheme.bodyMedium)
                  .animate().fadeIn(delay: 200.ms),
              const Gap(32),

              _SectionLabel('Educational Background *'),
              const Gap(10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _graduations.map((g) => _ChoiceChip(
                  label: g,
                  selected: _graduation == g,
                  onTap: () => setState(() => _graduation = g),
                )).toList(),
              ).animate().fadeIn(delay: 250.ms),

              const Gap(24),
              _SectionLabel('Optional Subject'),
              const Gap(10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _optionals.map((o) => _ChoiceChip(
                  label: o,
                  selected: _optional == o,
                  onTap: () => setState(() => _optional = o),
                )).toList(),
              ).animate().fadeIn(delay: 300.ms),

              const Gap(24),
              _SectionLabel('Attempt Stage *'),
              const Gap(10),
              Column(
                children: _stages.map((s) => _StageCard(
                  label: s,
                  selected: _stage == s,
                  onTap: () => setState(() => _stage = s),
                )).toList(),
              ).animate().fadeIn(delay: 350.ms),

              const Gap(24),
              Row(children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('Target Year'),
                    const Gap(8),
                    TextFormField(
                      controller: _targetYearCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '2026'),
                    ),
                  ],
                )),
                const Gap(16),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('Attempt #'),
                    const Gap(8),
                    TextFormField(
                      controller: _attemptNumCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '1'),
                    ),
                  ],
                )),
              ]).animate().fadeIn(delay: 400.ms),

              const Gap(36),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _continue,
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Continue to Mini Test →'),
                ),
              ).animate().fadeIn(delay: 450.ms),
              const Gap(24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  const _StepIndicator({required this.currentStep, required this.totalSteps});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Step $currentStep of $totalSteps', style: Theme.of(context).textTheme.bodyMedium),
        const Gap(8),
        Row(children: List.generate(totalSteps, (i) => Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i < totalSteps - 1 ? 4 : 0),
            decoration: BoxDecoration(
              color: i < currentStep ? AppColors.primary : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ))),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary));
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _StageCard({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? AppColors.primary : AppColors.textMuted,
              size: 20,
            ),
            const Gap(12),
            Text(label, style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppColors.primary : AppColors.textPrimary,
            )),
          ],
        ),
      ),
    );
  }
}
