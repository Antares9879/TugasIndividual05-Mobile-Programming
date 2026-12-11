import '../models/task_model.dart';

sealed class TaskState {
  const TaskState();
}

final class TaskInitial extends TaskState {}

final class TaskLoading extends TaskState {}

final class TaskLoaded extends TaskState {
  const TaskLoaded({
    required this.visibleTasks,
    required this.filter,
    required this.totalCount,
    required this.completedCount,
    required this.progress,
  });

  final List<Task> visibleTasks;
  final TaskFilter filter;
  final int totalCount;
  final int completedCount;
  final double progress;
}

final class TaskError extends TaskState {
  const TaskError({required this.message});

  final String message;
}
