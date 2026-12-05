import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/core/themes/app_textStyle.dart';

class TalkToFlowTaskDraftTile extends StatelessWidget {
  final int index;
  final String title;
  final VoidCallback onRemove;

  const TalkToFlowTaskDraftTile({
    super.key,
    required this.index,
    required this.title,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 26.w,
            height: 26.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$index',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Text(
              title,
              style: AppTextstyle.subTitle(context),
            ),
          ),
          8.horizontalSpace,
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(20.r),
            child: Icon(
              Icons.close_rounded,
              size: 20.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
