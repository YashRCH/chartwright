import 'dart:async';
import 'package:flutter/material.dart';

import '../widgets/animated_column_card.dart';
import 'visualize_data_screen.dart';
import 'make_ppt_screen.dart';
import 'create_flowchart_screen.dart';
import 'flashcards_screen.dart';
import '../../ingest/universal_parser.dart';
import '../../orchestrator/orchestrator.dart';

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> {
  final PageController _pageController = PageController();
  Timer? _slideshowTimer;
  int _currentPage = 0;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _startSlideshow();
  }

  void _startSlideshow() {
    _slideshowTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;
      _currentPage = (_currentPage + 1) % 4;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _slideshowTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleStructuredUpload(bool isPpt) async {
    setState(() => _isProcessing = true);
    try {
      final result = await UniversalParser.pickAndParseFile();
      if (result != null && result.category == FileTypeCategory.tabular && result.duckDbCompatiblePath != null) {
        final tableName = result.fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
        await Orchestrator.ingestData(result.duckDbCompatiblePath!, tableName);
        
        if (mounted) {
          if (isPpt) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => MakePptScreen(tableName: tableName, parsedFileName: result.fileName)));
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (context) => VisualizeDataScreen(tableName: tableName, parsedFileName: result.fileName)));
          }
        }
      } else if (result != null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a structured dataset (CSV, JSON, Parquet, XLSX)')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _handlePdfUpload() async {
    setState(() => _isProcessing = true);
    try {
      final result = await UniversalParser.pickAndParseFile();
      if (result != null && result.category == FileTypeCategory.text && result.extractedText != null) {
        if (mounted) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => FlashcardsScreen(extractedText: result.extractedText!, parsedFileName: result.fileName)));
        }
      } else if (result != null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a text document (PDF, TXT, etc.)')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _navFlowchart() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateFlowchartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHARTWRIGHT'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Column(
            children: [
              Text(
                'THE PREMIER AI NEWSPAPER OF RECORD',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Container(height: 1, color: borderColor),
              const SizedBox(height: 2),
              Container(height: 4, color: borderColor),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Slideshow
                  SizedBox(
                    height: 250,
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (idx) => _currentPage = idx,
                      children: [
                        _buildShowcaseCard(Icons.bar_chart, 'INTERACTIVE DATA VISUALIZATION', 'Generate beautiful, matte-finish charts from datasets.'),
                        _buildShowcaseCard(Icons.slideshow, 'EXECUTIVE SLIDE DECKS', 'Transform raw CSVs into presentation-ready narratives.'),
                        _buildShowcaseCard(Icons.account_tree, 'INTELLIGENT FLOWCHARTS', 'Convert complex prompts into elegant architecture diagrams.'),
                        _buildShowcaseCard(Icons.style, 'DOCUMENT FLASHCARDS', 'Upload PDFs and extract core concepts for studying.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                  
                  // 2. Animated Column Cards (Newspaper Style)
                  // 2. Animated Column Cards (Newspaper Style) - Forced 2x2 Grid
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: AnimatedColumnCard(number: '1', title: 'Visualize Dataset', description: 'Interact with your data through fluid haptic sliders and matte charts.', icon: Icons.bar_chart, onTap: () => _handleStructuredUpload(false))),
                          const SizedBox(width: 16),
                          Expanded(child: AnimatedColumnCard(number: '2', title: 'Make Dataset PPT', description: 'Automatically draft executive narratives and shareable slide decks.', icon: Icons.slideshow, onTap: () => _handleStructuredUpload(true))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: AnimatedColumnCard(number: '3', title: 'Create Flowchart', description: 'Translate architecture and prompt logic into elegant Mermaid diagrams.', icon: Icons.account_tree, onTap: _navFlowchart)),
                          const SizedBox(width: 16),
                          Expanded(child: AnimatedColumnCard(number: '4', title: 'PDF Flashcards', description: 'Extract core knowledge from dense reports to accelerate your learning.', icon: Icons.style, onTap: _handlePdfUpload)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 64),
                ],
              ),
            ),
          ),
          
          if (_isProcessing)
            Container(
              color: isDark ? Colors.black87 : Colors.white70,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 24),
                    Text(
                      'PROCESSING DOCUMENT...',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildShowcaseCard(IconData icon, String title, String subtitle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[100],
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: isDark ? Colors.white70 : Colors.black87),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
