import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/themes/app_textStyle.dart';

class TalkToFlowEmptyPlaceholder extends StatelessWidget {
  const TalkToFlowEmptyPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.checklist_rounded,
            size: 46.sp,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          12.verticalSpace,
          Text(
            'No tasks added yet',
            style: AppTextstyle.h2(context).copyWith(
              fontSize: 16.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          6.verticalSpace,
          Text(
            'Add your tasks above or tap the mic and tap Plan with AI',
            textAlign: TextAlign.center,
            style: AppTextstyle.subTitle(context).copyWith(
              fontSize: 13.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
