import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/shared_wedgits/textForm_wedgit.dart';

class TalkToFlowInputSection extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onAddTap;
  final VoidCallback onMicTap;
  final bool isListening;

  const TalkToFlowInputSection({
    super.key,
    required this.controller,
    required this.onAddTap,
    required this.onMicTap,
    required this.isListening,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextformWedgit(
                controller: controller,
                hintT: isListening
                    ? 'Listening... speak your tasks'
                    : 'Write a task or paste a list...',
                isPass: false,
                minLines: 1,
                maxLines: 4,
              ),
            ),
            8.horizontalSpace,
            InkWell(
              onTap: onMicTap,
              borderRadius: BorderRadius.circular(8.r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 54.h,
                width: 54.h,
                decoration: BoxDecoration(
                  color: isListening
                      ? colorScheme.error.withValues(alpha: 0.14)
                      : colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isListening
                        ? colorScheme.error
                        : colorScheme.primary.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  color: isListening ? colorScheme.error : colorScheme.primary,
                  size: 24.sp,
                ),
              ),
            ),
            8.horizontalSpace,
            InkWell(
              onTap: onAddTap,
              borderRadius: BorderRadius.circular(8.r),
              child: Container(
                height: 54.h,
                width: 54.h,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.add_rounded,
                  color: colorScheme.onPrimary,
                  size: 26.sp,
                ),
              ),
            ),
          ],
        ),
        if (isListening) ...[
          8.verticalSpace,
          Row(
            children: [
              Icon(
                Icons.graphic_eq_rounded,
                size: 16.sp,
                color: colorScheme.error,
              ),
              6.horizontalSpace,
              Text(
                'Listening... tap stop when finished',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
