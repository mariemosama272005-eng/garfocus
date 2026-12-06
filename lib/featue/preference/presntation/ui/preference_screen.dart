import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/routes/app_routes.dart';
import 'package:focus_flow/core/shared_wedgits/costumButton_wedgit.dart';
import 'package:focus_flow/featue/preference/data/models/preference_question.dart';
import 'package:focus_flow/featue/preference/presntation/cubit/preference_cubit.dart';
import 'package:focus_flow/featue/preference/presntation/cubit/preference_state.dart';

class PreferenceScreen extends StatelessWidget {
  const PreferenceScreen({super.key});

  void _goToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.bottomNavbarScreen,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocBuilder<PreferenceCubit, PreferenceState>(
          builder: (context, state) {
            final cubit = context.read<PreferenceCubit>();
            final currentPage = state.currentPage;
            final isLastPage = currentPage == PreferenceCubit.totalPages - 1;
            final startIndex = currentPage * 2;
            final pageQuestions = preferenceQuestions.sublist(
              startIndex,
              (startIndex + 2).clamp(0, preferenceQuestions.length),
            );

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header: Step indicator + Skip for now
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step ${currentPage + 1} of ${PreferenceCubit.totalPages}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _goToHome(context),
                        child: Text(
                          'Skip for now',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  6.verticalSpace,

                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: LinearProgressIndicator(
                      value: (currentPage + 1) / PreferenceCubit.totalPages,
                      minHeight: 6.h,
                      backgroundColor: theme.dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  ),
                  14.verticalSpace,

                  // Questions List (2 per page, fills available height proportionally)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final useScroll = constraints.maxHeight < 460;
                        final cards = <Widget>[];

                        for (int qIdx = 0;
                            qIdx < pageQuestions.length;
                            qIdx++) {
                          final question = pageQuestions[qIdx];
                          final selectedSet =
                              state.selectedAnswers[question.id] ?? const {};
                          final rowCount = (question.options.length / 2).ceil();

                          final card = _QuestionCard(
                            question: question,
                            selectedSet: selectedSet,
                            useScroll: useScroll,
                            isLast: qIdx == pageQuestions.length - 1,
                            onToggle: (option) => cubit.toggleOption(
                              questionId: question.id,
                              option: option,
                              isMultiSelect: true,
                            ),
                          );

                          cards.add(
                            useScroll
                                ? card
                                : Expanded(
                                    flex: rowCount + 1,
                                    child: card,
                                  ),
                          );
                        }

                        if (useScroll) {
                          return SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: cards,
                            ),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: cards,
                        );
                      },
                    ),
                  ),

                  10.verticalSpace,

                  // Bottom Navigation: Back + Next / Finish
                  Row(
                    children: [
                      if (currentPage > 0) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: cubit.previousPage,
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              side: BorderSide(color: primaryColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: Text(
                              'Back',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                              ),
                            ),
                          ),
                        ),
                        12.horizontalSpace,
                      ],
                      Expanded(
                        flex: 2,
                        child: MainbuttonWedgit(
                          title: isLastPage ? 'Finish' : 'Next',
                          onTap: () async {
                            if (isLastPage) {
                              await cubit.savePreferences();
                              if (context.mounted) {
                                _goToHome(context);
                              }
                            } else {
                              cubit.nextPage();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final PreferenceQuestion question;
  final Set<String> selectedSet;
  final bool useScroll;
  final bool isLast;
  final ValueChanged<String> onToggle;

  const _QuestionCard({
    required this.question,
    required this.selectedSet,
    required this.useScroll,
    required this.isLast,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    Widget buildRow(int i) {
      final isCompact = question.id == 2;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _AnswerOptionCard(
              label: question.options[i],
              isSelected: selectedSet.contains(question.options[i]),
              isCompactText: isCompact,
              onTap: () => onToggle(question.options[i]),
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: i + 1 < question.options.length
                ? _AnswerOptionCard(
                    label: question.options[i + 1],
                    isSelected: selectedSet.contains(question.options[i + 1]),
                    isCompactText: isCompact,
                    onTap: () => onToggle(question.options[i + 1]),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: isLast ? 0 : 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 26.r,
                height: 26.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${question.id}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question.title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                        color: theme.textTheme.titleLarge?.color,
                      ),
                    ),
                    3.verticalSpace,
                    Text(
                      'Select one or more options',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          10.verticalSpace,
          if (useScroll)
            for (int i = 0; i < question.options.length; i += 2) ...[
              if (i > 0) 8.verticalSpace,
              IntrinsicHeight(child: buildRow(i)),
            ]
          else
            Expanded(
              child: Column(
                children: [
                  for (int i = 0; i < question.options.length; i += 2) ...[
                    if (i > 0) 8.verticalSpace,
                    Expanded(child: buildRow(i)),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AnswerOptionCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isCompactText;
  final VoidCallback onTap;

  const _AnswerOptionCard({
    required this.label,
    required this.isSelected,
    this.isCompactText = false,
    required this.onTap,
  });

  IconData _iconForOption(String option) {
    final lower = option.toLowerCase();
    // Question 9: Education / Work Level (unique icon per option)
    if (lower == 'high school student') return Icons.account_balance_outlined;
    if (lower == 'undergraduate student') return Icons.school_outlined;
    if (lower == 'graduate student') return Icons.workspace_premium_outlined;
    if (lower == 'full-time employee') return Icons.badge_outlined;
    if (lower == 'part-time employee') return Icons.work_history_outlined;
    if (lower == 'freelancer') return Icons.laptop_mac_outlined;
    if (lower == 'other') return Icons.category_outlined;

    if (lower.contains('study') || lower.contains('academic')) {
      return Icons.school_outlined;
    }
    if (lower.contains('career') || lower.contains('employee')) {
      return Icons.work_outline;
    }
    if (lower.contains('personal')) return Icons.self_improvement_outlined;
    if (lower.contains('health')) return Icons.favorite_outline;
    if (lower.contains('family')) return Icons.family_restroom_outlined;
    if (lower.contains('social')) return Icons.groups_outlined;
    if (lower.contains('hobbies')) return Icons.palette_outlined;
    if (lower.contains('visual')) return Icons.ondemand_video_outlined;
    if (lower.contains('reading')) return Icons.menu_book_outlined;
    if (lower.contains('listening')) return Icons.headphones_outlined;
    if (lower.contains('practical')) return Icons.build_outlined;
    if (lower.contains('combination')) return Icons.auto_awesome_outlined;
    if (lower.contains('computer') || lower.contains('coding')) {
      return Icons.code;
    }
    if (lower.contains('information')) return Icons.dns_outlined;
    if (lower.contains('engineering')) return Icons.engineering_outlined;
    if (lower.contains('business')) return Icons.business_center_outlined;
    if (lower.contains('medicine') || lower.contains('pharmacy')) {
      return Icons.medical_services_outlined;
    }
    if (lower.contains('morning')) return Icons.wb_sunny_outlined;
    if (lower.contains('afternoon')) return Icons.wb_twilight_outlined;
    if (lower.contains('evening') || lower.contains('night')) {
      return Icons.nights_stay_outlined;
    }
    if (lower.contains('writing')) return Icons.edit_note_outlined;
    if (lower.contains('research')) return Icons.science_outlined;
    if (lower.contains('problem')) return Icons.psychology_outlined;
    if (lower.contains('time')) return Icons.schedule_outlined;
    if (lower.contains('student')) return Icons.backpack_outlined;
    if (lower.contains('freelancer')) return Icons.laptop_mac_outlined;
    if (lower.contains('planner')) return Icons.event_note_outlined;
    if (lower.contains('flexible')) return Icons.all_inclusive;
    if (lower.contains('deadline')) return Icons.timer_outlined;
    if (lower.contains('mood')) return Icons.mood_outlined;
    return Icons.circle_outlined;
  }

  Color _iconColorForOption(String option, Color primaryColor) {
    final lower = option.toLowerCase();
    // Question 9: Education / Work Level (distinct color per option)
    if (lower == 'high school student') return const Color(0xFF3B82F6); // Soft blue
    if (lower == 'undergraduate student') return const Color(0xFF0D9488); // Teal
    if (lower == 'graduate student') return const Color(0xFF4338CA); // Deep indigo
    if (lower == 'full-time employee') return const Color(0xFF16A34A); // Green
    if (lower == 'part-time employee') return const Color(0xFFF97316); // Orange
    if (lower == 'freelancer') return const Color(0xFFF43F5E); // Coral
    if (lower == 'other') return const Color(0xFF64748B); // Neutral gray

    if (lower.contains('study') ||
        lower.contains('academic') ||
        lower.contains('reading') ||
        lower.contains('planner')) {
      return primaryColor; // Purple
    }
    if (lower.contains('career') ||
        lower.contains('coding') ||
        lower.contains('computer') ||
        lower.contains('employee')) {
      return const Color(0xFF2563EB); // Blue
    }
    if (lower.contains('engineering') ||
        lower.contains('information') ||
        lower.contains('listening')) {
      return const Color(0xFF0284C7); // Cyan-Blue
    }
    if (lower.contains('personal') ||
        lower.contains('research') ||
        lower.contains('practical')) {
      return const Color(0xFF0D9488); // Teal
    }
    if (lower.contains('health') ||
        lower.contains('medicine') ||
        lower.contains('pharmacy')) {
      return const Color(0xFF16A34A); // Green
    }
    if (lower.contains('family') || lower.contains('mood')) {
      return const Color(0xFFDB2777); // Pink
    }
    if (lower.contains('social') || lower.contains('writing')) {
      return const Color(0xFFF43F5E); // Coral
    }
    if (lower.contains('hobbies') || lower.contains('morning')) {
      return const Color(0xFFD97706); // Warm Amber
    }
    if (lower.contains('afternoon') || lower.contains('deadline')) {
      return const Color(0xFFF97316); // Orange
    }
    if (lower.contains('evening') || lower.contains('night')) {
      return const Color(0xFF4F46E5); // Indigo
    }
    if (lower.contains('visual') || lower.contains('problem')) {
      return const Color(0xFF9333EA); // Violet
    }
    if (lower.contains('time') || lower.contains('flexible')) {
      return const Color(0xFF0891B2); // Cyan
    }
    return const Color(0xFF6366F1); // Soft Indigo
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final iconColor = _iconColorForOption(label, primaryColor);

    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: isCompactText ? 8.w : 10.w,
          vertical: isCompactText ? 6.h : 8.h,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.1)
              : theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? primaryColor : theme.dividerColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 26.r,
              height: 26.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: isSelected ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                _iconForOption(label),
                size: 15.sp,
                color: iconColor,
              ),
            ),
            7.horizontalSpace,
            Expanded(
              child: Text(
                label,
                softWrap: true,
                style: TextStyle(
                  fontSize: isCompactText ? 11.sp : 12.sp,
                  height: 1.2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? primaryColor
                      : theme.textTheme.bodyLarge?.color,
                ),
              ),
            ),
            4.horizontalSpace,
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 18.r,
              height: 18.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(5.r),
                border: Border.all(
                  color: isSelected
                      ? primaryColor
                      : theme.dividerColor.withValues(alpha: 0.9),
                  width: 1.4,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 12.sp,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
