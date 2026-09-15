import 'package:flutter/material.dart';
import 'package:todo/src/routes.dart';
import 'package:todo/src/ui/views_models/home_view_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _viewModel = HomeViewModel();

  void _updateTaskStatus(String taskId) {
    setState(() {
      _viewModel.updateTaskStatus(taskId);
    });
  }

  void _removeTask(String taskId) {
    setState(() {
      _viewModel.removeTask(taskId);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: Duration(seconds: 5),
        content: const Text("Tarefa removida"),
        action: SnackBarAction(
          label: "Desfazer",
          onPressed: () {
            setState(() {
              _viewModel.undoRemoveTask();
            });
          },
        ),
      ),
    );
  }

  Future<void> _navigateToNewTaskScreen(BuildContext context) async {
    String? newTaskDescription =
        await Navigator.pushNamed(context, Routes.newTaskPage) as String?;

    if (!context.mounted) return;

    if (newTaskDescription != null && newTaskDescription.isNotEmpty) {
      setState(() {
        _viewModel.addTask(newTaskDescription);
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Tarefa adicionada")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tarefas")),
      body: _viewModel.tasks.isEmpty
          ? const Center(
              child: Text("Nenhum tarefa pendente. Adicione uma nova!"),
            )
          : ListView.builder(
              itemCount: _viewModel.tasks.length,
              itemBuilder: (context, index) {
                final task = _viewModel.tasks[index];

                return Dismissible(
                  key: Key(task.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),

                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.black,
                          ),
                          onPressed: () => _removeTask(task.id),
                        ),

                        leading: Transform.scale(
                          scale: 1.2,
                          child: Checkbox(
                            shape: const CircleBorder(),
                            activeColor: Colors.black,
                            value: task.isCompleted,
                            onChanged: (bool? value) =>
                                _updateTaskStatus(task.id),
                          ),
                        ),

                        title: Text(
                          task.description,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: task.isCompleted
                                ? FontWeight.w400
                                : FontWeight.w500,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.isCompleted
                                ? Colors.grey
                                : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onDismissed: (direction) {
                    _removeTask(task.id);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToNewTaskScreen(context),
        tooltip: 'Nova tarefa',
        child: const Icon(Icons.add),
      ),
    );
  }
}
