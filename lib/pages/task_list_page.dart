import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../models/task_model.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        return switch (state) {
          TaskInitial() => const Center(child: Text('Menyiapkan tugas...')),
          TaskLoading() => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Memuat tugas...'),
              ],
            ),
          ),
          TaskLoaded(
            visibleTasks: final visibleTasks,
            filter: final filter,
          ) =>
            _buildLoaded(context, visibleTasks, filter),
          TaskError(:final message) => _buildError(context, message),
        };
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    List<Task> visibleTasks,
    TaskFilter filter,
  ) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final option in TaskFilter.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(option.label),
                    selected: option == filter,
                    onSelected: (selected) {
                      if (selected) {
                        context.read<TaskCubit>().filterByStatus(option);
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: visibleTasks.isEmpty
              ? _buildEmptyState(filter)
              : ListView.builder(
                  itemCount: visibleTasks.length,
                  itemBuilder: (context, index) {
                    final task = visibleTasks[index];
                    return ListTile(
                      leading: Checkbox(
                        value: task.isDone,
                        onChanged: (_) {
                          context.read<TaskCubit>().toggleTaskStatus(task.id);
                        },
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(task.priority.label),
                      trailing: IconButton(
                        tooltip: 'Hapus tugas',
                        onPressed: () {
                          context.read<TaskCubit>().deleteTask(task.id);
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(TaskFilter filter) {
    final message = switch (filter) {
      TaskFilter.all => 'Belum ada tugas',
      TaskFilter.active => 'Tidak ada tugas aktif',
      TaskFilter.completed => 'Belum ada tugas yang selesai',
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.assignment_outlined, size: 72),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.read<TaskCubit>().loadInitialTasks(),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
