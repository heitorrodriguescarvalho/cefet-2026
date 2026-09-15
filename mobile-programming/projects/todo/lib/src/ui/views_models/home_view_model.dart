import 'package:todo/src/models/task.dart';

class HomeViewModel {
  final List<Task> tasks = [];

  Task? removedTask;
  int? removedTaskIndex;

  HomeViewModel() {
    tasks.add(Task(id: "1", description: 'Task 1'));
    tasks.add(Task(id: "2", description: 'Task 2'));
    tasks.add(Task(id: "3", description: 'Task 3'));
  }

  void updateTaskStatus(String taskId) {
    int index = tasks.indexWhere((task) => task.id == taskId);

    tasks[index].isCompleted = !tasks[index].isCompleted;
  }

  void removeTask(String taskId) {
    int removedTaskIndex = tasks.indexWhere((task) => task.id == taskId);

    final removedTask = tasks.removeAt(removedTaskIndex);

    this.removedTask = removedTask;
    this.removedTaskIndex = removedTaskIndex;
  }

  void undoRemoveTask() {
    if (removedTask == null || removedTaskIndex == null) {
      return;
    }

    tasks.insert(removedTaskIndex!, removedTask!);
  }

  void addTask(String description) {
    Task task = Task(id: DateTime.now().toString(), description: description);

    tasks.add(task);
  }
}
