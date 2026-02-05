import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class KanbanView extends StatelessWidget {
  const KanbanView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    
    // Group tasks
    final todoTasks = provider.tasks.where((t) => t.status == TaskStatus.todo).toList();
    final inProgressTasks = provider.tasks.where((t) => t.status == TaskStatus.inProgress).toList();
    final doneTasks = provider.tasks.where((t) => t.status == TaskStatus.done).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFE9EEF0),
      body: SafeArea(
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(16),
          children: [
            _buildColumn(context, 'To Do', todoTasks, TaskStatus.todo, provider),
            _buildColumn(context, 'In Progress', inProgressTasks, TaskStatus.inProgress, provider),
            _buildColumn(context, 'Done', doneTasks, TaskStatus.done, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildColumn(BuildContext context, String title, List<Task> tasks, TaskStatus status, TaskProvider provider) {
    return DragTarget<Task>(
      onAccept: (task) {
        if (task.status != status) {
          provider.moveTask(task.id, status);
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 300,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty ? Colors.white : Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
            border: candidateData.isNotEmpty ? Border.all(color: Colors.blueAccent, width: 2) : null,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                      child: Text('${tasks.length}'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return Draggable<Task>(
                      data: task,
                      feedback: SizedBox(width: 280, child: _buildCard(task, isDragging: true)),
                      childWhenDragging: Opacity(opacity: 0.5, child: _buildCard(task)),
                      child: _buildCard(task),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(Task task, {bool isDragging = false}) {
    return Card(
      elevation: isDragging ? 8 : 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: task.tagColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                task.tag,
                style: TextStyle(fontSize: 10, color: task.tagColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
