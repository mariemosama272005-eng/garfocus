import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/optinValue.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/option_widget.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/titleOption_widget.dart';

class TaskOptionWidget extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final List<String> options;
  final ValueChanged<String> onSelected;

  const TaskOptionWidget({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.options,
    required this.onSelected,
  });

  static const Map<String, IconData> _optionIcons = {
    'study': Icons.school_outlined,
    'work': Icons.work_outline,
    'personal': Icons.person_outline,
    'health': Icons.favorite_border,
    'social': Icons.people_outline,
    'admin': Icons.admin_panel_settings_outlined,
    'household': Icons.home_outlined,
    'other': Icons.category_outlined,
    'high': Icons.error_outline,
    'critical': Icons.fire_extinguisher,
    'medium': Icons.warning_amber_rounded,
    'low': Icons.check_circle_outline,
  };

  Color _getItemColor(BuildContext context, String itemValue) {
    final normalized = itemValue.toLowerCase();

    if (title == 'Category') {
      return switch (normalized) {
        'study' => Colors.indigo.shade600,
        'work' => Colors.blue.shade700,
        'personal' => Colors.purple.shade600,
        'health' => Colors.red.shade600,
        'social' => Colors.teal.shade600,
        'admin' => Colors.orange.shade700,
        'household' => Colors.brown.shade600,
        'other' => Colors.blueGrey.shade600,
        _ => iconColor,
      };
    }

    if (title == 'Priority / Urgency') {
      return switch (normalized) {
        'critical' => Colors.red.shade700,
        'high' => Colors.red,
        'medium' => Colors.blue,
        'low' => Colors.green,
        _ => iconColor,
      };
    }

    return iconColor;
  }

  IconData _getOptionIcon(String option) {
    return _optionIcons[option.toLowerCase()] ?? icon;
  }

  void _showOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20.r),
        ),
      ),
      builder: (sheetContext) => _TaskOptionsBottomSheet(
        options: options,
        selectedValue: value,
        iconResolver: _getOptionIcon,
        colorResolver: (option) => _getItemColor(sheetContext, option),
        onSelected: (option) {
          onSelected(option);
          Navigator.pop(sheetContext);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _getItemColor(context, value);
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: () => _showOptionsBottomSheet(context),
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
              icon: _getOptionIcon(value),
              color: currentColor,
            ),
            13.horizontalSpace,
            Expanded(
              child: OptionTitleWidget(title: title),
            ),
            8.horizontalSpace,
            OptionValueWidget(
              value: value,
              color: currentColor,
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

class _TaskOptionsBottomSheet extends StatelessWidget {
  final List<String> options;
  final String selectedValue;
  final IconData Function(String option) iconResolver;
  final Color Function(String option) colorResolver;
  final ValueChanged<String> onSelected;

  const _TaskOptionsBottomSheet({
    required this.options,
    required this.selectedValue,
    required this.iconResolver,
    required this.colorResolver,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options
              .map(
                (option) => _TaskOptionTile(
                  option: option,
                  isSelected: selectedValue == option,
                  icon: iconResolver(option),
                  color: colorResolver(option),
                  onTap: () => onSelected(option),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _TaskOptionTile extends StatelessWidget {
  final String option;
  final bool isSelected;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _TaskOptionTile({
    required this.option,
    required this.isSelected,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        option,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check,
              color: Theme.of(context).colorScheme.primary,
            )
          : null,
      onTap: onTap,
    );
  }
}
