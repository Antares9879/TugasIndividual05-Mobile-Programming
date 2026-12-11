import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/task_cubit.dart';
import '../cubits/task_state.dart';
import '../widgets/add_task_form.dart';
import 'statistics_page.dart';
import 'task_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskCubit, TaskState>(
      listenWhen: (_, state) => state is TaskError,
      listener: (context, state) {
        if (state is TaskError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TaskFlow'),
          actions: [
            IconButton(
              tooltip: 'Simulasi Gagal Muat',
              onPressed: () {
                context.read<TaskCubit>().loadInitialTasks(
                  simulateFailure: true,
                );
              },
              icon: const Icon(Icons.warning_amber),
            ),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: const [TaskListPage(), StatisticsPage()],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Tambah tugas',
          onPressed: () {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const AddTaskForm(),
            );
          },
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.task_alt),
              label: 'Tugas',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart),
              label: 'Statistik',
            ),
          ],
        ),
      ),
    );
  }
}
