import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskService {
  final CollectionReference _tasksCollection =
      FirebaseFirestore.instance.collection('tasks');

  // Stream all tasks ordered by creation date
  Stream<List<Task>> streamTasks() {
    return _tasksCollection
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Task.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Create a new task
  Future<void> addTask(String title, {String priority = 'medium', DateTime? dueDate}) async {
    if (title.trim().isEmpty) return;
    await _tasksCollection.add(Task(
      id: '',
      title: title.trim(),
      createdAt: DateTime.now(),
      priority: priority,
      dueDate: dueDate,
    ).toMap());
  }

  // Toggle isCompleted
  Future<void> updateTask(Task task) async {
    await _tasksCollection.doc(task.id).update(task.toMap());
  }

  // Toggle completion shorthand
  Future<void> toggleComplete(Task task) async {
    await _tasksCollection
        .doc(task.id)
        .update({'isCompleted': !task.isCompleted});
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    await _tasksCollection.doc(taskId).delete();
  }

  // Add a subtask to an existing task
  Future<void> addSubtask(Task task, String subtaskTitle) async {
    if (subtaskTitle.trim().isEmpty) return;
    final updatedSubtasks = [
      ...task.subtasks,
      {'title': subtaskTitle.trim(), 'isCompleted': false},
    ];
    await _tasksCollection
        .doc(task.id)
        .update({'subtasks': updatedSubtasks});
  }

  // Toggle a subtask's completion
  Future<void> toggleSubtask(Task task, int index) async {
    final updatedSubtasks =
        List<Map<String, dynamic>>.from(task.subtasks);
    updatedSubtasks[index] = {
      ...updatedSubtasks[index],
      'isCompleted': !(updatedSubtasks[index]['isCompleted'] ?? false),
    };
    await _tasksCollection
        .doc(task.id)
        .update({'subtasks': updatedSubtasks});
  }

  // Delete a subtask
  Future<void> deleteSubtask(Task task, int index) async {
    final updatedSubtasks =
        List<Map<String, dynamic>>.from(task.subtasks);
    updatedSubtasks.removeAt(index);
    await _tasksCollection
        .doc(task.id)
        .update({'subtasks': updatedSubtasks});
  }
}
