import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskCard extends StatefulWidget {
  final Task task;
  final TaskService taskService;

  const TaskCard({super.key, required this.task, required this.taskService});

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _expanded = false;
  final TextEditingController _subtaskController = TextEditingController();

  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'high':
        return Colors.red.shade400;
      case 'low':
        return Colors.green.shade400;
      default:
        return Colors.orange.shade400;
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${widget.task.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child:
                  const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.taskService.deleteTask(widget.task.id);
    }
  }

  void _addSubtask() async {
    final title = _subtaskController.text.trim();
    if (title.isEmpty) return;
    await widget.taskService.addSubtask(widget.task, title);
    _subtaskController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final priorityColor = _priorityColor(task.priority);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (_) => widget.taskService.toggleComplete(task),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration:
                    task.isCompleted ? TextDecoration.lineThrough : null,
                color: task.isCompleted ? Colors.grey : null,
              ),
            ),
            subtitle: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: priorityColor, width: 1),
                  ),
                  child: Text(
                    task.priority.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: priorityColor),
                  ),
                ),
                if (task.dueDate != null) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
                  const SizedBox(width: 2),
                  Text(
                    '${task.dueDate!.month}/${task.dueDate!.day}/${task.dueDate!.year}',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
                if (task.subtasks.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${task.subtasks.where((s) => s['isCompleted'] == true).length}/${task.subtasks.length} subtasks',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      size: 20),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  tooltip: 'Subtasks',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      size: 20, color: Colors.red),
                  onPressed: () => _confirmDelete(context),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),

          // Subtask expansion panel
          if (_expanded)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Existing subtasks
                  ...List.generate(task.subtasks.length, (i) {
                    final sub = task.subtasks[i];
                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(left: 16),
                      leading: Checkbox(
                        value: sub['isCompleted'] ?? false,
                        onChanged: (_) =>
                            widget.taskService.toggleSubtask(task, i),
                      ),
                      title: Text(
                        sub['title'] ?? '',
                        style: TextStyle(
                          fontSize: 14,
                          decoration: (sub['isCompleted'] ?? false)
                              ? TextDecoration.lineThrough
                              : null,
                          color: (sub['isCompleted'] ?? false)
                              ? Colors.grey
                              : null,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.close, size: 16),
                        onPressed: () =>
                            widget.taskService.deleteSubtask(task, i),
                      ),
                    );
                  }),

                  // Add subtask input
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subtaskController,
                          decoration: const InputDecoration(
                            hintText: 'Add subtask...',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _addSubtask(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addSubtask,
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8)),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
