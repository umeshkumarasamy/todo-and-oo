import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:ai_edge_sdk/ai_edge_sdk.dart';

enum TaskStatus { todo, inProgress, done }

class Task {
  final String id;
  String title;
  TaskStatus status;
  String tag;
  DateTime? dueDate;
  Color tagColor;

  Task({
    required this.id,
    required this.title,
    this.status = TaskStatus.todo,
    this.tag = 'General',
    this.dueDate,
    this.tagColor = Colors.grey,
  });
}

class TaskProvider extends ChangeNotifier {
  final List<Task> _tasks = [
    Task(id: '1', title: 'Research Flutter', status: TaskStatus.todo, tag: 'Dev', tagColor: Colors.blue),
    Task(id: '2', title: 'Sketch UI', status: TaskStatus.todo, tag: 'Design', tagColor: Colors.purple),
    Task(id: '3', title: 'Setup Project', status: TaskStatus.done, tag: 'Admin', tagColor: Colors.grey),
  ];

  List<Task> get tasks => _tasks;

  // AI Configuration
  String? _apiKey;
  AiEdgeSdk? _nanoSdk;
  bool _isNanoSupported = false;

  TaskProvider() {
    _initNano();
  }

  void setApiKey(String key) {
    _apiKey = key;
    notifyListeners();
  }

  Future<void> _initNano() async {
    try {
      _nanoSdk = AiEdgeSdk();
      // Check device support
      _isNanoSupported = await _nanoSdk!.isSupported(); 
      if (_isNanoSupported) {
        await _nanoSdk!.initialize();
      }
    } catch (e) {
      debugPrint('Nano init failed: $e');
      _isNanoSupported = false;
    }
  }

  void addTask(Task task) {
    _tasks.add(task);
    notifyListeners();
  }

  void updateTask(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  void moveTask(String taskId, TaskStatus newStatus) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index].status = newStatus;
      notifyListeners();
    }
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    notifyListeners();
  }

  // Magic AI Action
  Future<bool> performMagicAction(String userQuery) async {
    // 1. Tagging & Parsing Prompt
    const systemPrompt = '''
    Analyze the user input. Return JSON only.
    Schema:
    {
      "action": "create" | "update" | "delete",
      "task_title": "Cleaned task title",
      "tag": "Suggested Category (Dev, Design, Personal, Health, Finance)",
      "due_date": "YYYY-MM-DD" or null,
      "priority": "high" | "medium" | "low"
    }
    ''';

    String? jsonResponse;

    // Try Nano first
    if (_isNanoSupported && _nanoSdk != null) {
      try {
        final result = await _nanoSdk!.generateContent('$systemPrompt\nInput: "$userQuery"');
        jsonResponse = result.content;
      } catch (e) {
        debugPrint('Nano generation failed: $e');
      }
    }

    // Try Cloud
    if (jsonResponse == null && _apiKey != null) {
      try {
        final model = GenerativeModel(model: 'gemini-pro', apiKey: _apiKey!);
        final content = [Content.text('$systemPrompt\nInput: "$userQuery"')];
        final response = await model.generateContent(content);
        jsonResponse = response.text;
      } catch (e) {
        debugPrint('Cloud AI failed: $e');
      }
    }

    // Fallback Mock AI if no key/nano (for demo purposes)
    jsonResponse ??= _mockLocalAI(userQuery);

    try {
      final cleanJson = jsonResponse!.replaceAll('```json', '').replaceAll('```', '').trim();
      final data = json.decode(cleanJson);

      if (data['action'] == 'create') {
        final newTask = Task(
          id: const Uuid().v4(),
          title: data['task_title'],
          status: TaskStatus.todo,
          tag: data['tag'] ?? 'General',
          tagColor: _getColorForTag(data['tag']),
        );
        addTask(newTask);
        return true;
      }
    } catch (e) {
      debugPrint('Parsing failed: $e');
    }
    return false;
  }

  String _mockLocalAI(String query) {
    String tag = 'General';
    if (query.toLowerCase().contains('buy')) tag = 'Shopping';
    if (query.toLowerCase().contains('design')) tag = 'Design';
    if (query.toLowerCase().contains('fix')) tag = 'Dev';
    
    return '''
    {
      "action": "create",
      "task_title": "$query",
      "tag": "$tag",
      "priority": "medium"
    }
    ''';
  }

  Color _getColorForTag(String? tag) {
    switch (tag?.toLowerCase()) {
      case 'dev': return Colors.blue;
      case 'design': return Colors.purple;
      case 'shopping': return Colors.green;
      case 'health': return Colors.red;
      case 'finance': return Colors.orange;
      default: return Colors.grey;
    }
  }
}
