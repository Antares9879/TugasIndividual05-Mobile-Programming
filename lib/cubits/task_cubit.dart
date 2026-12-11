import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/task_model.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit() : super(TaskInitial());

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  bool _seeded = false;
  int _nextId = 0;

  Future<void> loadInitialTasks({bool simulateFailure = false}) async {
    // [INPUT] Menerima pilihan untuk menyimulasikan kegagalan pemuatan.
    // [PROSES] Tampilkan loading, tunggu, lalu siapkan data awal satu kali.
    emit(TaskLoading());
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (simulateFailure) {
        throw StateError('Simulasi gagal memuat tugas.');
      }

      if (!_seeded) {
        _tasks = [
          Task(
            id: 'task-${_nextId++}',
            title: 'Menyelesaikan laporan praktikum',
            priority: TaskPriority.high,
          ),
          Task(
            id: 'task-${_nextId++}',
            title: 'Membaca materi pemrograman',
            priority: TaskPriority.medium,
          ),
          Task(
            id: 'task-${_nextId++}',
            title: 'Mengumpulkan tugas matematika',
            priority: TaskPriority.high,
            isDone: true,
          ),
          Task(
            id: 'task-${_nextId++}',
            title: 'Mempersiapkan presentasi kelompok',
            priority: TaskPriority.low,
          ),
        ];
        _seeded = true;
      }

      _emitLoaded();
      // [OUTPUT] Menghasilkan state Loaded berisi tugas dan statistik terkini.
    } catch (_) {
      emit(
        const TaskError(
          message: 'Gagal memuat tugas. Silakan coba lagi.',
        ),
      );
    }
  }

  void addTask(String title, TaskPriority priority) {
    if (state is! TaskLoaded) return;

    final task = Task(
      id: 'task-${_nextId++}',
      title: title.trim(),
      priority: priority,
    );
    _tasks = [..._tasks, task];
    _emitLoaded();
  }

  void toggleTaskStatus(String id) {
    if (state is! TaskLoaded) return;

    _tasks = _tasks
        .map(
          (task) => task.id == id
              ? task.copyWith(isDone: !task.isDone)
              : task,
        )
        .toList();
    _emitLoaded();
  }

  void deleteTask(String id) {
    if (state is! TaskLoaded) return;

    _tasks = _tasks.where((task) => task.id != id).toList();
    _emitLoaded();
  }

  void filterByStatus(TaskFilter filter) {
    if (state is! TaskLoaded) return;

    _filter = filter;
    _emitLoaded();
  }

  void _emitLoaded() {
    final visibleTasks = switch (_filter) {
      TaskFilter.all => List<Task>.of(_tasks),
      TaskFilter.active =>
        _tasks.where((task) => !task.isDone).toList(),
      TaskFilter.completed =>
        _tasks.where((task) => task.isDone).toList(),
    };
    final totalCount = _tasks.length;
    final completedCount = _tasks.where((task) => task.isDone).length;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    emit(
      TaskLoaded(
        visibleTasks: List<Task>.unmodifiable(visibleTasks),
        filter: _filter,
        totalCount: totalCount,
        completedCount: completedCount,
        progress: progress,
      ),
    );
  }
}
