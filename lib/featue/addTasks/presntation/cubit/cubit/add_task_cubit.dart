import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_flow/featue/tasks/Data/models/task_model.dart';
import 'package:focus_flow/featue/tasks/presentation/cubit/cubit/task_cubit_cubit.dart';

part 'add_task_state.dart';

class AddTaskCubit extends Cubit<AddTaskState> {
  final TaskCubitCubit taskCubit;
  final TaskModel? oldTask;

  AddTaskCubit(this.taskCubit, this.oldTask) : super(AddTaskInitial()) {
    _initializeData();
  }

  String category = 'Personal';
  TaskPriority priority = TaskPriority.medium;

  DateTime? deadlineDate;
  TimeOfDay? deadlineTime;

  
  void _initializeData() {
    if (oldTask != null) {
      category = oldTask!.category;
      priority = oldTask!.priority;
      deadlineDate = oldTask!.deadlineDate;

      if (oldTask!.deadlineMinutes != null) {
        final minutes = oldTask!.deadlineMinutes!;
        deadlineTime = TimeOfDay(
          hour: minutes ~/ 60,
          minute: minutes % 60,
        );
      }
    }
  }

  void setCategory(String value) {
    category = value;
    emit(AddTaskUpdated());
  }

  void setPriority(TaskPriority value) {
    priority = value;
    emit(AddTaskUpdated());
  }

  void setDeadline(DateTime date, TimeOfDay time) {
    deadlineDate = date;
    deadlineTime = time;
    emit(AddTaskUpdated());
  }

  Future<bool> saveTask({
    required String title,
    required String details,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return false;
    }

    try {
      final task = _buildTask(trimmedTitle, details.trim());
      return oldTask == null
          ? await taskCubit.addTask(task)
          : await taskCubit.updateTask(task);
    } catch (_) {
      return false;
    }
  }

  TaskModel _buildTask(String title, String details) {
    final deadlineMinutes = deadlineTime != null
        ? deadlineTime!.hour * 60 + deadlineTime!.minute
        : null;

    final task = oldTask ??
        TaskModel(
          title: title,
          details: details,
          category: category,
          priority: priority,
        );

    return task
      ..title = title
      ..details = details
      ..category = category
      ..priority = priority
      ..deadlineDate = deadlineDate
      ..deadlineMinutes = deadlineMinutes;
  }
}