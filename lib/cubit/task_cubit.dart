import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/task_model.dart';
import '../repository/task_repository.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository repo;
  TaskCubit(this.repo) : super(TaskInitial());

  Future<void> fetchTasks() async {
    emit(TaskLoading());
    try {
      final tasks = await repo.getTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> addTask(String title, String description) async {
    await repo.addTask(TaskModel(id: '', title: title, description: description));
    await fetchTasks();
  }

  Future<void> updateTask(TaskModel task) async {
    await repo.updateTask(task);
    await fetchTasks();
  }

  Future<void> deleteTask(String id) async {
    await repo.deleteTask(id);
    await fetchTasks();
  }
}
