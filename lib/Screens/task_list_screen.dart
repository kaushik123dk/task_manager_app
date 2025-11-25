import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:animate_do/animate_do.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_state.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List _localTasks = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(65),
        child: FadeInDown(
          duration: const Duration(milliseconds: 500),
          child: AppBar(
            title: const Text("Task Manager", style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => context.read<TaskCubit>().fetchTasks(),
              )
            ],
          ),
        ),
      ),
      body: BlocConsumer<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state is TaskLoaded) _syncLocalWith(state.tasks);
        },
        builder: (context, state) {
          if (state is TaskLoading) return const Center(child: CircularProgressIndicator());
          if (_localTasks.isEmpty) {
            return FadeIn(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.hourglass_empty, size: 80, color: Colors.grey),
                    SizedBox(height: 10),
                    Text("No Tasks Yet", style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            );
          }
          return AnimatedList(
            key: _listKey,
            initialItemCount: _localTasks.length,
            padding: const EdgeInsets.only(top: 10, bottom: 80),
            itemBuilder: (context, index, animation) {
              final t = _localTasks[index];
              return SizeTransition(
                sizeFactor: animation,
                child: FadeInUp(
                  duration: const Duration(milliseconds: 350),
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditTaskScreen(task: t))),
                    child: Card(
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      child: ListTile(
                        leading: Hero(
                          tag: "title-${t.id}",
                          child: CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.deepPurpleAccent,
                            child: Text(t.title[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        subtitle: Text(t.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () {
                            final removedTask = _localTasks.removeAt(index);
                            _listKey.currentState?.removeItem(
                              index,
                                  (context, animation) => SizeTransition(
                                sizeFactor: animation,
                                child: FadeOutRight(
                                  duration: const Duration(milliseconds: 430),
                                  child: Card(
                                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    child: ListTile(
                                      title: Text(removedTask.title),
                                      subtitle: const Text("Deleting..."),
                                    ),
                                  ),
                                ),
                              ),
                            );
                            context.read<TaskCubit>().deleteTask(removedTask.id);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: BounceInUp(
        duration: const Duration(milliseconds: 600),
        child: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text("Add Task"),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTaskScreen()));
            context.read<TaskCubit>().fetchTasks();
          },
        ),
      ),
    );
  }

  void _syncLocalWith(List tasks) {
    _localTasks = List.from(tasks);
    setState(() {});
  }
}
