import 'package:flutter/material.dart';

class KanbanBoardPrototype extends StatefulWidget {
  const KanbanBoardPrototype({super.key});

  @override
  State<KanbanBoardPrototype> createState() => _KanbanBoardPrototypeState();
}

class _KanbanBoardPrototypeState extends State<KanbanBoardPrototype> {
  // We use a simplified model: Map for columns, but we need a unique ID for drag data.
  // Structure: 'ColumnName': [ {task data}, ... ]
  final Map<String, List<Map<String, dynamic>>> _columns = {
    'To Do': [
      {'id': '1', 'title': 'Research Flutter', 'tag': 'Dev', 'color': Colors.blue},
      {'id': '2', 'title': 'Sketch UI', 'tag': 'Design', 'color': Colors.purple},
    ],
    'In Progress': [
      {'id': '3', 'title': 'Prototype App', 'tag': 'Dev', 'color': Colors.orange},
    ],
    'Done': [
      {'id': '4', 'title': 'Setup Project', 'tag': 'Admin', 'color': Colors.grey},
    ],
  };

  void _suggestTags() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI Analysis: "Sketch UI" tagged as #Design')),
    );
  }

  void _moveTask(Map<String, dynamic> task, String fromColumn, String toColumn) {
    setState(() {
      _columns[fromColumn]?.removeWhere((t) => t['id'] == task['id']);
      _columns[toColumn]?.add(task);
    });
  }

  void _addTask(String column) {
    showDialog(
      context: context,
      builder: (context) {
        String newTitle = '';
        return AlertDialog(
          title: Text('Add to $column'),
          content: TextField(
            autofocus: true,
            onChanged: (val) => newTitle = val,
            decoration: const InputDecoration(hintText: 'Task name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (newTitle.isNotEmpty) {
                  setState(() {
                    _columns[column]?.add({
                      'id': DateTime.now().toString(),
                      'title': newTitle,
                      'tag': 'General',
                      'color': Colors.grey,
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE9EEF0),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Board View', style: TextStyle(color: Colors.black87)),
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          TextButton.icon(
            onPressed: _suggestTags,
            icon: const Icon(Icons.label_important_outline),
            label: const Text('Auto-Tag'),
          )
        ],
      ),
      body: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        itemCount: _columns.keys.length,
        itemBuilder: (context, index) {
          final status = _columns.keys.elementAt(index);
          final tasks = _columns[status]!;
          return _buildKanbanColumn(status, tasks);
        },
      ),
    );
  }

  Widget _buildKanbanColumn(String status, List<Map<String, dynamic>> tasks) {
    return DragTarget<Map<String, dynamic>>(
      onWillAccept: (data) => data != null, // Accept any task
      onAccept: (data) {
        final fromStatus = data['fromStatus'];
        final taskData = data['task'];
        if (fromStatus != status) {
          _moveTask(taskData, fromStatus, status);
        }
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 300,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty 
                ? Colors.blue.withOpacity(0.1) // Highlight when hovering
                : Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: candidateData.isNotEmpty 
                ? Border.all(color: Colors.blue, width: 2) 
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      status.toUpperCase(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('${tasks.length}'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: tasks.length,
                  itemBuilder: (context, taskIndex) {
                    final task = tasks[taskIndex];
                    return LongPressDraggable<Map<String, dynamic>>(
                      data: {'task': task, 'fromStatus': status},
                      feedback: SizedBox(
                        width: 280,
                        child: _buildTaskCard(task, isDragging: true),
                      ),
                      childWhenDragging: Opacity(
                        opacity: 0.5,
                        child: _buildTaskCard(task),
                      ),
                      child: _buildTaskCard(task),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton.icon(
                  onPressed: () => _addTask(status),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Card'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task, {bool isDragging = false}) {
    return Card(
      elevation: isDragging ? 8 : 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task['title'],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (task['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                task['tag'],
                style: TextStyle(
                  fontSize: 12,
                  color: task['color'],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
