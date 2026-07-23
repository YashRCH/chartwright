import 'package:flutter/material.dart';
import '../../flowcharts/flowchart_renderer.dart';
import '../../orchestrator/orchestrator.dart';

class CreateFlowchartScreen extends StatefulWidget {
  const CreateFlowchartScreen({super.key});

  @override
  State<CreateFlowchartScreen> createState() => _CreateFlowchartScreenState();
}

class _CreateFlowchartScreenState extends State<CreateFlowchartScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isGenerating = false;
  String? _flowchartMermaid;

  Future<void> _handleGenerate() async {
    if (_textController.text.isEmpty) return;
    
    setState(() {
      _isGenerating = true;
      _flowchartMermaid = null;
    });

    try {
      final mermaid = await Orchestrator.generateFlowchart(_textController.text);
      if (mounted) {
        setState(() {
          _flowchartMermaid = mermaid;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CREATE FLOWCHART'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Paste your text, system architecture, or prompt below to automatically generate a Mermaid flowchart.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _textController,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'e.g. "User logs in -> Authenticates with Firebase -> Fetches Data -> Displays Dashboard"',
                border: OutlineInputBorder(borderSide: BorderSide(color: borderColor)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: borderColor, width: 2)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isGenerating ? null : _handleGenerate,
              child: _isGenerating 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('GENERATE FLOWCHART'),
            ),
            
            if (_flowchartMermaid != null) ...[
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              Container(
                height: 400,
                decoration: BoxDecoration(border: Border.all(color: borderColor)),
                child: FlowchartRenderer(mermaidSyntax: _flowchartMermaid!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
