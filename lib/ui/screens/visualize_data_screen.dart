import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../charts/chart_renderer.dart';
import '../../orchestrator/orchestrator.dart';
import '../../models/chart_spec.dart';

class VisualizeDataScreen extends StatefulWidget {
  final String tableName;
  final String parsedFileName;
  
  const VisualizeDataScreen({
    super.key, 
    required this.tableName,
    required this.parsedFileName,
  });

  @override
  State<VisualizeDataScreen> createState() => _VisualizeDataScreenState();
}

class _VisualizeDataScreenState extends State<VisualizeDataScreen> {
  bool _isAnalyzing = false;
  final TextEditingController _queryController = TextEditingController();
  ChartSpec? _chartSpec;
  
  // Interactive Slider State
  List<double>? _valueOverrides;

  Future<void> _handleAnalyze() async {
    if (_queryController.text.isEmpty) return;
    
    setState(() {
      _isAnalyzing = true;
      _chartSpec = null;
      _valueOverrides = null;
    });
    
    try {
      final query = _queryController.text;
      final chartSpec = await Orchestrator.generateChart(widget.tableName, query);
      
      if (mounted) {
        setState(() {
          _chartSpec = chartSpec;
          // Initialize overrides with original values
          _valueOverrides = List<double>.from(chartSpec.yValues);
        });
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
        title: const Text('VISUALIZE DATA'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildStatusRow(borderColor),
            const SizedBox(height: 24),
            _buildQueryBar(isDark, borderColor),
            const SizedBox(height: 32),
            
            if (_chartSpec != null) ...[
              ChartRenderer(spec: _chartSpec!, valueOverrides: _valueOverrides),
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),
              Text('INTERACTIVE CONTROLS', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildSliders(),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildSliders() {
    if (_valueOverrides == null || _chartSpec == null) return const SizedBox.shrink();
    
    return Column(
      children: List.generate(_valueOverrides!.length, (index) {
        final double maxVal = (_chartSpec!.yValues.fold<double>(0, (m, v) => v > m ? v : m)) * 2 + 100;
        
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  _chartSpec!.xLabels[index],
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                child: Slider(
                  value: _valueOverrides![index].clamp(0.0, maxVal),
                  min: 0,
                  max: maxVal,
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _valueOverrides![index] = val;
                    });
                  },
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  _valueOverrides![index].toStringAsFixed(1),
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        );
      }),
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
                hintText: 'ASK CHARTWRIGHT (e.g. "Revenue by region")',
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
                  : Text('VISUALIZE', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
