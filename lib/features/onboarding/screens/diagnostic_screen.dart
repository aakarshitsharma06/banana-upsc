import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gap/gap.dart';
import '../../../core/constants/diagnostic_questions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/diagnostic_model.dart';
import '../../../providers/providers.dart';

class DiagnosticScreen extends ConsumerStatefulWidget {
  const DiagnosticScreen({super.key});

  @override
  ConsumerState<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends ConsumerState<DiagnosticScreen> {
  int _currentIndex = 0;
  int? _selectedAnswer;
  bool _answered = false;
  final Map<String, _QuestionResult> _results = {};
  final _startTime = DateTime.now();
  bool _isGenerating = false;

  List<Map<String, dynamic>> get _questions => DiagnosticQuestions.questions;
  Map<String, dynamic> get _currentQuestion => _questions[_currentIndex];

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
    });

    final id = _currentQuestion['id'] as String;
    final subject = _currentQuestion['subject'] as String;
    final correct = _currentQuestion['correctIndex'] as int;
    _results[subject] ??= _QuestionResult(subject: subject);
    _results[subject]!.total++;
    if (index == correct) _results[subject]!.correct++;
  }

  Future<void> _nextQuestion() async {
    if (!_answered) return;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      await _finishDiagnostic();
    }
  }

  Future<void> _finishDiagnostic() async {
    setState(() => _isGenerating = true);
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final totalTime = DateTime.now().difference(_startTime).inSeconds;
    final timePerQuestion = totalTime ~/ _questions.length;

    // Save diagnostics
    final diagnosticResults = _results.entries.map((e) => DiagnosticResult(
      userId: user.id,
      subject: e.key,
      accuracy: e.value.total > 0 ? (e.value.correct / e.value.total) * 100 : 0,
      timeTaken: timePerQuestion,
    )).toList();

    await ref.read(diagnosticRepositoryProvider).saveResults(diagnosticResults);

    // Get profile for roadmap generation
    final profile = await ref.read(authRepositoryProvider).getProfile(user.id);
    final diagnosticModels = diagnosticResults.map((r) => DiagnosticModel(
      subject: r.subject,
      accuracy: r.accuracy,
      timeTaken: r.timeTaken,
      createdAt: DateTime.now(),
    )).toList();

    // Mark onboarding complete
    if (profile != null) {
      await ref.read(authRepositoryProvider).upsertProfile(
        profile.copyWith(onboardingComplete: true),
      );
    }

    // Generate roadmap via Gemini
    await ref.read(geminiRepositoryProvider).generateRoadmap(
      userId: user.id,
      graduation: profile?.graduationBackground ?? 'Other',
      optional: profile?.optionalSubject ?? 'None',
      stage: profile?.attemptStage ?? 'Beginner',
      diagnostics: diagnosticModels,
    );

    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;
    final options = question['options'] as List<String>;
    final correctIndex = question['correctIndex'] as int;
    final subject = question['subject'] as String;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isGenerating
            ? _GeneratingView()
            : Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_currentIndex + 1} / ${_questions.length}',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textSecondary),
                            ),
                            _SubjectBadge(subject: subject),
                          ],
                        ),
                        const Gap(12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_currentIndex + 1) / _questions.length,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Gap(16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 2))],
                            ),
                            child: Text(
                              question['question'] as String,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(height: 1.5),
                            ),
                          ).animate(key: ValueKey(_currentIndex)).fadeIn().slideY(begin: 0.05),

                          const Gap(20),
                          ...List.generate(options.length, (i) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _OptionTile(
                              label: options[i],
                              index: i,
                              selected: _selectedAnswer == i,
                              answered: _answered,
                              isCorrect: i == correctIndex,
                              onTap: () => _selectAnswer(i),
                            ),
                          )).animate(key: ValueKey('opts_$_currentIndex')).fadeIn(delay: 100.ms),

                          const Gap(24),

                          if (_answered)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _nextQuestion,
                                child: Text(
                                  _currentIndex < _questions.length - 1 ? 'Next Question →' : 'See Results →',
                                ),
                              ),
                            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                          const Gap(24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _QuestionResult {
  final String subject;
  int correct = 0;
  int total = 0;
  _QuestionResult({required this.subject});
}

class _SubjectBadge extends StatelessWidget {
  final String subject;
  const _SubjectBadge({required this.subject});

  Color get color {
    switch (subject) {
      case 'Polity': return AppColors.polity;
      case 'History': return AppColors.history;
      case 'Economy': return AppColors.economy;
      case 'Geography': return AppColors.geography;
      default: return AppColors.environment;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(subject, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final int index;
  final bool selected;
  final bool answered;
  final bool isCorrect;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.index,
    required this.selected,
    required this.answered,
    required this.isCorrect,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor = AppColors.surface;
    Color borderColor = Colors.grey.shade200;
    Color textColor = AppColors.textPrimary;

    if (answered) {
      if (isCorrect) {
        bgColor = AppColors.success.withOpacity(0.1);
        borderColor = AppColors.success;
        textColor = AppColors.success;
      } else if (selected && !isCorrect) {
        bgColor = AppColors.error.withOpacity(0.1);
        borderColor = AppColors.error;
        textColor = AppColors.error;
      }
    } else if (selected) {
      bgColor = AppColors.primary.withOpacity(0.08);
      borderColor = AppColors.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: borderColor.withOpacity(0.15),
                border: Border.all(color: borderColor),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: borderColor),
                ),
              ),
            ),
            const Gap(12),
            Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: textColor, fontWeight: FontWeight.w500))),
            if (answered && isCorrect) const Icon(Icons.check_circle, color: AppColors.success, size: 18),
            if (answered && selected && !isCorrect) const Icon(Icons.cancel, color: AppColors.error, size: 18),
          ],
        ),
      ),
    );
  }
}

class _GeneratingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧠', style: TextStyle(fontSize: 64)).animate(onPlay: (c) => c.repeat()).rotate(duration: 2.seconds),
            const Gap(24),
            Text('Building your roadmap...', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const Gap(12),
            Text(
              'Our AI is analyzing your performance and creating a personalized 12-week UPSC plan.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(32),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
