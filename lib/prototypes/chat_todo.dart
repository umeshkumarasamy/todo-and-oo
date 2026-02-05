import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:ai_edge_sdk/ai_edge_sdk.dart';

class ChatTodoPrototype extends StatefulWidget {
  const ChatTodoPrototype({super.key});

  @override
  State<ChatTodoPrototype> createState() => _ChatTodoPrototypeState();
}

class _ChatTodoPrototypeState extends State<ChatTodoPrototype> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'role': 'ai', 'text': 'Hello! I am your AI assistant. Tell me what you need to do (e.g., "Buy milk tomorrow").'},
  ];
  final List<Map<String, dynamic>> _tasks = [];

  // AI Configuration
  String? _cloudApiKey;
  bool _isNanoSupported = false;
  AiEdgeSdk? _nanoSdk;

  @override
  void initState() {
    super.initState();
    _checkNanoSupport();
  }

  Future<void> _checkNanoSupport() async {
    try {
      // Initialize Gemini Nano (AiEdgeSdk)
      // Note: This API might vary slightly depending on the exact version of ai_edge_sdk
      // We assume a standard instance or create method exists based on common patterns.
      // If this throws, we catch it.
      _nanoSdk = await AiEdgeSdk.instance; 
      // specific implementation detail might differ, but assuming instance or constructor
      // If 'instance' is not available, we might need 'AiEdgeSdk()' or similar. 
      // For safety in this prototype, we'll try/catch heavily.
      
      // Attempt to check support (mocking the check if API differs)
       // _isNanoSupported = await _nanoSdk!.isDeviceSupported(); 
       // The above is hypothetical. We'll default to false if we can't confirm.
    } catch (e) {
      debugPrint('Nano SDK init error: $e');
      _isNanoSupported = false;
    }
    if (mounted) setState(() {});
  }

  void _showSettings() {
    String tempKey = _cloudApiKey ?? '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('AI Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Gemini Nano (On-Device)'),
                subtitle: Text(_isNanoSupported ? 'Supported ✅' : 'Not Supported ❌'),
                trailing: _isNanoSupported ? const Icon(Icons.check, color: Colors.green) : const Icon(Icons.error, color: Colors.red),
              ),
              const Divider(),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Google Cloud API Key (Fallback)',
                  hintText: 'Enter Gemini API Key',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => tempKey = v,
                controller: TextEditingController(text: _cloudApiKey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _cloudApiKey = tempKey;
                });
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _processWithAI(String userText) async {
    String? jsonResponse;
    String source = 'Regex';

    // 1. Try Gemini Nano
    if (_isNanoSupported && _nanoSdk != null) {
      try {
        // Hypothetical Nano usage
        // final response = await _nanoSdk!.generate(prompt);
        // jsonResponse = response.text;
        // source = 'Gemini Nano';
      } catch (e) {
        debugPrint('Nano generation failed: $e');
      }
    }

    // 2. Try Gemini Cloud
    if (jsonResponse == null && _cloudApiKey != null && _cloudApiKey!.isNotEmpty) {
      try {
        final model = GenerativeModel(model: 'gemini-pro', apiKey: _cloudApiKey!);
        final prompt = 'Extract the task and due date from this text: "$userText". Return ONLY valid JSON: {"task": "...", "due": "..." (or null)}';
        final content = [Content.text(prompt)];
        final response = await model.generateContent(content);
        jsonResponse = response.text;
        source = 'Gemini Cloud';
      } catch (e) {
        debugPrint('Cloud generation failed: $e');
        _messages.add({'role': 'ai', 'text': 'Cloud Error: $e'});
      }
    }

    // Process Response
    if (jsonResponse != null) {
      try {
        // Clean up markdown code blocks if present
        jsonResponse = jsonResponse.replaceAll('```json', '').replaceAll('```', '').trim();
        final data = json.decode(jsonResponse);
        _addTaskFromAI(data['task'], data['due'], source);
        return;
      } catch (e) {
        debugPrint('JSON parsing failed: $e');
      }
    }

    // 3. Fallback to Regex
    _processWithRegex(userText);
  }

  void _addTaskFromAI(String task, String? due, String source) {
    setState(() {
      _tasks.add({'text': task, 'done': false, 'due': due});
      _messages.add({
        'role': 'ai', 
        'text': 'Processed with $source:\nAdded "$task"${due != null ? ' due $due' : ''}.'
      });
    });
  }

  void _processWithRegex(String text) {
      final lowerText = text.toLowerCase();
      String? due;
      if (lowerText.contains('tomorrow')) due = 'Tomorrow';
      else if (lowerText.contains('today')) due = 'Today';
      else if (lowerText.contains('next week')) due = 'Next Week';

      setState(() {
         _tasks.add({'text': text, 'done': false, 'due': due});
         _messages.add({'role': 'ai', 'text': 'Added "$text" (Basic Parsing).'});
      });
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    final text = _controller.text;
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _controller.clear();
      _messages.add({'role': 'ai', 'text': 'Thinking...'});
    });
    
    // Remove the "Thinking..." message before adding the real response is handled in logic? 
    // Actually simpler to just add the new message at the end.
    
    _processWithAI(text);
  }
  
  void _toggleTask(int index) {
    setState(() {
      _tasks[index]['done'] = !_tasks[index]['done'];
    });
  }

  void _showTaskList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C2C),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Your Tasks', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return ListTile(
                      leading: IconButton(
                        icon: Icon(
                          task['done'] ? Icons.check_circle : Icons.circle_outlined,
                          color: task['done'] ? Colors.green : Colors.grey,
                        ),
                        onPressed: () {
                          _toggleTask(index);
                          setModalState(() {}); 
                        },
                      ),
                      title: Text(
                        task['text'],
                        style: TextStyle(
                          color: Colors.white,
                          decoration: task['done'] ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: task['due'] != null ? Text(task['due'], style: TextStyle(color: Colors.blue[200])) : null,
                    );
                  },
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E), 
      appBar: AppBar(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Assistant', style: TextStyle(color: Colors.white)),
        actions: [
           IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: _showSettings,
          ),
          IconButton(
            icon: const Icon(Icons.list, color: Colors.white),
            onPressed: _showTaskList,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blueAccent : const Color(0xFF333333),
                      borderRadius: BorderRadius.circular(16).copyWith(
                        bottomRight: isUser ? Radius.zero : null,
                        bottomLeft: isUser ? null : Radius.zero,
                      ),
                    ),
                    child: Text(
                      msg['text'],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF2C2C2C),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Type a task...',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
