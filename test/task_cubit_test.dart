import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/cubits/task_cubit.dart';
import 'package:taskflow/cubits/task_state.dart';
import 'package:taskflow/models/task_model.dart';

void main() {
  test(
    'task operations update filtered tasks and overall statistics',
    () async {
      final cubit = TaskCubit();
      addTearDown(cubit.close);

      await cubit.loadInitialTasks();
      expect(cubit.state, isA<TaskLoaded>());

      final initial = cubit.state as TaskLoaded;
      expect(initial.totalCount, 4);
      expect(initial.completedCount, 1);

      cubit.addTask('  Tugas baru  ', TaskPriority.medium);
      final added = cubit.state as TaskLoaded;
      expect(added.visibleTasks.last.title, 'Tugas baru');
      expect(added.totalCount, 5);

      final newTaskId = added.visibleTasks.last.id;
      cubit.toggleTaskStatus(newTaskId);
      final toggled = cubit.state as TaskLoaded;
      expect(toggled.completedCount, 2);
      expect(toggled.progress, 0.4);

      cubit.filterByStatus(TaskFilter.completed);
      final filtered = cubit.state as TaskLoaded;
      expect(filtered.visibleTasks, hasLength(2));
      expect(filtered.totalCount, 5);

      cubit.deleteTask(newTaskId);
      final deleted = cubit.state as TaskLoaded;
      expect(deleted.totalCount, 4);
      expect(deleted.completedCount, 1);
    },
  );

  test('simulated load failure can retry without losing tasks', () async {
    final cubit = TaskCubit();
    addTearDown(cubit.close);

    await cubit.loadInitialTasks(simulateFailure: true);
    expect(cubit.state, isA<TaskError>());

    cubit.addTask('Tidak ditambahkan', TaskPriority.low);
    expect(cubit.state, isA<TaskError>());

    await cubit.loadInitialTasks();
    expect(cubit.state, isA<TaskLoaded>());

    cubit.addTask('Tugas tersimpan', TaskPriority.high);
    await cubit.loadInitialTasks(simulateFailure: true);
    expect(cubit.state, isA<TaskError>());

    await cubit.loadInitialTasks();
    final loaded = cubit.state as TaskLoaded;
    expect(loaded.totalCount, 5);
    expect(loaded.visibleTasks.last.title, 'Tugas tersimpan');
  });
}
