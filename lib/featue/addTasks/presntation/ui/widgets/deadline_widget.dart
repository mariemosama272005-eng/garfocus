import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/optinValue.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/option_widget.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/titleOption_widget.dart';

class DeadlineOptionWidget extends StatelessWidget {
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final VoidCallback onTap;

  const DeadlineOptionWidget({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.onTap,
  });

  String _formatDeadline(BuildContext context) {
    final dateText = selectedDate == null
        ? 'Set deadline'
        : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}';

    if (selectedTime == null) {
      return dateText;
    }
    return '$dateText - ${selectedTime!.format(context)}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final valueColor = selectedDate != null
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outline),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            OptionIconWidget(
              icon: Icons.calendar_today_outlined,
              color: colorScheme.primary,
            ),
            13.horizontalSpace,
            const OptionTitleWidget(title: 'Deadline'),
            const Spacer(),
            OptionValueWidget(
              value: _formatDeadline(context),
              color: valueColor,
              maxLines: 1,
              textAlign: TextAlign.end,
            ),
            12.horizontalSpace,
            Icon(
              Icons.arrow_forward_ios,
              size: 15.sp,
              color: colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
