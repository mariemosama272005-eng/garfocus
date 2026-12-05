import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_flow/featue/addTasks/presntation/ui/widgets/talk_to_flow_task_draft_tile.dart';

class TalkToFlowTaskDraftList extends StatelessWidget {
  final List<String> tasks;
  final ValueChanged<int> onRemove;

  const TalkToFlowTaskDraftList({
    super.key,
    required this.tasks,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: tasks.length,
      separatorBuilder: (_, __) => 10.verticalSpace,
      itemBuilder: (context, index) => TalkToFlowTaskDraftTile(
        index: index + 1,
        title: tasks[index],
        onRemove: () => onRemove(index),
      ),
    );
  }
}
