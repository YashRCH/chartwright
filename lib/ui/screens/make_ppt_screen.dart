import 'package:flutter/material.dart';
import '../../charts/chart_renderer.dart';
import '../../orchestrator/orchestrator.dart';
import '../../models/chart_spec.dart';
import 'deck_screen.dart';

class MakePptScreen extends StatefulWidget {
  final String tableName;
  final String parsedFileName;

  const MakePptScreen({
    super.key,
    required this.tableName,
    required this.parsedFileName,
  });

  @override
  State<MakePptScreen> createState() => _MakePptScreenState();
}

class _MakePptScreenState extends State<MakePptScreen> {
  bool _isAnalyzing = false;
  final TextEditingController _queryController = TextEditingController();

  Future<void> _handleAnalyze() async {
    if (_queryController.text.isEmpty) return;
    
    setState(() {
      _isAnalyzing = true;
    });
    
    try {
      final query = _queryController.text;
      
      // Generate chart and facts
      final chartSpec = await Orchestrator.generateChart(widget.tableName, query);
      final facts = await Orchestrator.askDataQuestion(widget.tableName, query);
      final deckModel = await Orchestrator.generateNarrativeDeck(facts);
      
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DeckScreen(
              cards: [
                DeckCard(
                  headline: deckModel.headline,
                  body: deckModel.narrative,
                ),
                DeckCard(
                  headline: chartSpec.title,
                  body: chartSpec.reasoning,
                  child: ChartRenderer(spec: chartSpec),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MAKE DATASET PPT'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatusRow(borderColor),
            const SizedBox(height: 24),
            _buildQueryBar(isDark, borderColor),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(Color borderColor) {
    return Row(
      children: [
        Icon(Icons.dataset, size: 16, color: borderColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text('DATASET: ${widget.parsedFileName.toUpperCase()}', 
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildQueryBar(bool isDark, Color borderColor) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: borderColor, width: 2)),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _queryController,
              decoration: const InputDecoration(
                hintText: 'TOPIC FOR PRESENTATION (e.g. "Q3 Sales")',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              onSubmitted: (_) => _handleAnalyze(),
            ),
          ),
          Container(width: 2, height: 48, color: borderColor),
          InkWell(
            onTap: _isAnalyzing ? null : _handleAnalyze,
            child: Container(
              color: isDark ? Colors.white : Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: _isAnalyzing
                  ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: isDark ? Colors.black : Colors.white, strokeWidth: 2))
                  : Text('GENERATE', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
