import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../charts/chart_renderer.dart';
import '../../ingest/universal_parser.dart';
import '../../orchestrator/orchestrator.dart';
import '../../models/chart_spec.dart';

class VisualizeDataScreen extends StatefulWidget {
  const VisualizeDataScreen({super.key});

  @override
  State<VisualizeDataScreen> createState() => _VisualizeDataScreenState();
}

class _VisualizeDataScreenState extends State<VisualizeDataScreen> {
  bool _isLoading = false;
  bool _isAnalyzing = false;
  String? _parsedFileName;
  String? _tableName;

  final TextEditingController _queryController = TextEditingController();
  ChartSpec? _chartSpec;
  
  // Interactive Slider State
  List<double>? _valueOverrides;

  Future<void> _handleUpload() async {
    setState(() => _isLoading = true);
    try {
      final result = await UniversalParser.pickAndParseFile();
      if (result != null && result.category == FileTypeCategory.tabular && result.duckDbCompatiblePath != null) {
        final tableName = result.fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
        await Orchestrator.ingestData(result.duckDbCompatiblePath!, tableName);
        
        setState(() {
          _parsedFileName = result.fileName;
          _tableName = tableName;
          _chartSpec = null;
          _valueOverrides = null;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a structured dataset (CSV, JSON, Parquet)')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleAnalyze() async {
    if (_tableName == null || _queryController.text.isEmpty) return;
    
    setState(() {
      _isAnalyzing = true;
      _chartSpec = null;
      _valueOverrides = null;
    });
    
    try {
      final query = _queryController.text;
      final chartSpec = await Orchestrator.generateChart(_tableName!, query);
      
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
            if (_tableName == null)
              _buildUploadSection(isDark, borderColor),
              
            if (_tableName != null) ...[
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
          ],
        ),
      ),
    );
  }

  Widget _buildSliders() {
    if (_valueOverrides == null || _chartSpec == null) return const SizedBox.shrink();
    
    return Column(
      children: List.generate(_valueOverrides!.length, (index) {
        // Find a reasonable max for the slider (e.g. 2x the original max value)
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

  Widget _buildUploadSection(bool isDark, Color borderColor) {
    return InkWell(
      onTap: _isLoading ? null : _handleUpload,
      child: Container(
        padding: const EdgeInsets.all(48.0),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.grey[100],
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Column(
          children: [
            Icon(Icons.bar_chart, size: 64, color: isDark ? Colors.white70 : Colors.black87),
            const SizedBox(height: 24),
            Text(
              _isLoading ? 'INGESTING...' : 'DROP DATASET HERE',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text('CSV, JSON, PARQUET', style: Theme.of(context).textTheme.labelSmall),
            if (_isLoading) ...[
              const SizedBox(height: 24),
              const LinearProgressIndicator(),
            ]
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
          child: Text('DATASET: ${_parsedFileName!.toUpperCase()}', 
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _parsedFileName = null;
              _tableName = null;
              _chartSpec = null;
              _valueOverrides = null;
              _queryController.clear();
            });
          },
          child: Text('CHANGE', style: TextStyle(color: borderColor, fontWeight: FontWeight.bold)),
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
