import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/themes/app_textStyle.dart';

class TalkToFlowTaskListHeader extends StatelessWidget {
  final int taskCount;
  final VoidCallback onClearAll;

  const TalkToFlowTaskListHeader({
    super.key,
    required this.taskCount,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Your Tasks ($taskCount)',
          style: AppTextstyle.h2(context).copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (taskCount > 0)
          InkWell(
            onTap: onClearAll,
            borderRadius: BorderRadius.circular(6.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              child: Text(
                'Clear all',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
