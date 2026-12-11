import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        return switch (state) {
          TaskInitial() => const Center(child: Text('Menyiapkan statistik...')),
          TaskLoading() => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Memuat statistik...'),
              ],
            ),
          ),
          TaskLoaded(
            progress: final progress,
            completedCount: final completedCount,
            totalCount: final totalCount,
          ) =>
            _buildStatistics(
              context,
              progress,
              completedCount,
              totalCount,
            ),
          TaskError(:final message) => _buildError(context, message),
        };
      },
    );
  }

  Widget _buildStatistics(
    BuildContext context,
    double progress,
    int completedCount,
    int totalCount,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${(progress * 100).round()}%',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 20),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 20),
            Text(
              'Selesai: $completedCount dari $totalCount tugas',
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
