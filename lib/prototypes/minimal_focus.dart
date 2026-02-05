import 'package:flutter/material.dart';

class MinimalFocusPrototype extends StatefulWidget {
  const MinimalFocusPrototype({super.key});

  @override
  State<MinimalFocusPrototype> createState() => _MinimalFocusPrototypeState();
}

class _MinimalFocusPrototypeState extends State<MinimalFocusPrototype> {
  final List<String> _tasks = [
    'Buy groceries',
    'Walk the dog',
    'Finish the report',
    'Call mom',
    'Plan weekend trip',
  ];

  void _addTask(String task) {
    setState(() {
      _tasks.add(task);
    });
  }

  void _editTask(int index) {
    String editedTask = _tasks[index];
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: TextField(
            autofocus: true,
            controller: TextEditingController(text: editedTask),
            onChanged: (value) => editedTask = value,
            decoration: const InputDecoration(hintText: 'Task name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (editedTask.isNotEmpty) {
                  setState(() {
                    _tasks[index] = editedTask;
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _smartSort() {
    // Mock AI sorting: sorts by length as a proxy for "complexity/urgency"
    setState(() {
      _tasks.sort((a, b) => a.length.compareTo(b.length));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI has prioritized your tasks for focus.')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Soft grey background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'FOCUS',
          style: TextStyle(
            color: Colors.black87,
            letterSpacing: 4.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: Colors.deepPurple),
            onPressed: _smartSort,
            tooltip: 'AI Smart Sort',
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return Dismissible(
            key: UniqueKey(), // Use UniqueKey to avoid issues when same string appears twice
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 20),
              color: Colors.green[200],
              child: const Icon(Icons.check, color: Colors.white),
            ),
            secondaryBackground: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              color: Colors.red[200],
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (direction) {
              final deletedTask = _tasks[index];
              setState(() {
                _tasks.removeAt(index);
              });
              
              // Show Undo Snack bar
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(direction == DismissDirection.startToEnd ? 'Task completed' : 'Task deleted'),
                  action: SnackBarAction(
                    label: 'UNDO',
                    onPressed: () {
                      setState(() {
                        _tasks.insert(index, deletedTask);
                      });
                    },
                  ),
                ),
              );
            },
            child: GestureDetector(
              onTap: () => _editTask(index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  task,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
            // Quick add dialog
            showDialog(
              context: context,
              builder: (context) {
                String newTask = '';
                return AlertDialog(
                  title: const Text('New Focus'),
                  content: TextField(
                    autofocus: true,
                    onChanged: (value) => newTask = value,
                    decoration: const InputDecoration(hintText: 'What needs doing?'),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        if (newTask.isNotEmpty) {
                          _addTask(newTask);
                          Navigator.pop(context);
                        }
                      },
                      child: const Text('Add'),
                    ),
                  ],
                );
              },
            );
        },
        backgroundColor: Colors.black87,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
