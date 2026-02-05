import 'package:flutter/material.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class MagicAiSheet extends StatefulWidget {
  const MagicAiSheet({super.key});

  @override
  State<MagicAiSheet> createState() => _MagicAiSheetState();
}

class _MagicAiSheetState extends State<MagicAiSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  bool _isSuccess = false;

  void _submit() async {
    if (_controller.text.trim().isEmpty) return;
    
    setState(() => _isLoading = true);
    final provider = Provider.of<TaskProvider>(context, listen: false);
    
    // Simulate thinking time for effect
    await Future.delayed(const Duration(milliseconds: 800));
    
    final success = await provider.performMagicAction(_controller.text);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        _isSuccess = success;
      });
      
      if (success) {
        await Future.delayed(const Duration(milliseconds: 1000));
        if (mounted) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: GlassContainer.frostedGlass(
        height: 200,
        width: double.infinity,
        borderRadius: BorderRadius.circular(20),
        borderColor: Colors.white.withOpacity(0.5),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isSuccess)
                const Column(
                  children: [
                    Icon(Icons.check_circle, color: Colors.greenAccent, size: 60),
                    SizedBox(height: 10),
                    Text("Done.", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                )
              else
                Column(
                  children: [
                    const Text(
                      "Magic Assistant",
                      style: TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _controller,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      textAlign: TextAlign.center,
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                        hintText: "What needs to be done?",
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 20),
                    if (_isLoading)
                      const SizedBox(
                        height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    else
                      IconButton(
                        onPressed: _submit,
                        icon: const Icon(Icons.auto_awesome, color: Colors.white),
                      )
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
