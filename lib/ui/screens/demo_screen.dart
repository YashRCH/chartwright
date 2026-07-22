import 'package:flutter/material.dart';
import '../../charts/chart_renderer.dart';
import '../../flowcharts/flowchart_renderer.dart';
import 'deck_screen.dart';
import 'package:intl/intl.dart';
import '../../ingest/universal_parser.dart';
import '../../orchestrator/orchestrator.dart';
import '../../models/chart_spec.dart';
import '../../models/slide_model.dart';
import '../../export/export_service.dart';

class DemoScreen extends StatefulWidget {
  const DemoScreen({super.key});

  @override
  State<DemoScreen> createState() => _DemoScreenState();
}

class _DemoScreenState extends State<DemoScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  bool _isAnalyzing = false;
  
  // Data for both tabs
  String? _parsedFileName;
  
  // Tab 1 (Structured Data)
  String? _tableName;
  final TextEditingController _queryController = TextEditingController();
  ChartSpec? _chartSpec;
  SlideModel? _deckModel;
  
  // Tab 0 (Unstructured Text)
  String? _extractedText;
  String? _flowchartMermaid;
  List<DeckCard>? _flashcards;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    setState(() => _isLoading = true);
    try {
      final result = await UniversalParser.pickAndParseFile();
      if (result != null) {
        if (result.category == FileTypeCategory.tabular && result.duckDbCompatiblePath != null) {
          final tableName = result.fileName.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
          await Orchestrator.ingestData(result.duckDbCompatiblePath!, tableName);
          
          setState(() {
            _parsedFileName = result.fileName;
            _tableName = tableName;
            _extractedText = null;
            _chartSpec = null;
            _deckModel = null;
            _flowchartMermaid = null;
            _flashcards = null;
          });
          _tabController.animateTo(1); // Switch to Visualize Data tab
        } else if (result.category == FileTypeCategory.text && result.extractedText != null) {
          setState(() {
            _parsedFileName = result.fileName;
            _extractedText = result.extractedText;
            _tableName = null;
            _chartSpec = null;
            _deckModel = null;
            _flowchartMermaid = null;
            _flashcards = null;
          });
          _tabController.animateTo(0); // Switch to Front Page tab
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
      _deckModel = null;
    });
    
    try {
      final query = _queryController.text;
      final chartSpec = await Orchestrator.generateChart(_tableName!, query);
      final facts = await Orchestrator.askDataQuestion(_tableName!, query);
      final slideModel = await Orchestrator.generateNarrativeDeck(facts);
      
      if (mounted) {
        setState(() {
          _chartSpec = chartSpec;
          _deckModel = slideModel;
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
    final now = DateTime.now();
    final dateString = DateFormat('EEEE, MMMM d, yyyy').format(now).toUpperCase();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHARTWRIGHT', style: TextStyle(fontFamily: 'Playfair Display', fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: borderColor,
          indicatorWeight: 4,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
          tabs: const [
            Tab(text: 'THE FRONT PAGE'),
            Tab(text: 'VISUALIZE DATA'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Dateline Header (Global)
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: borderColor, width: 2),
                bottom: BorderSide(color: borderColor, width: 2),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('VOL. I    NO. 1', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 16),
                  Text(dateString, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 16),
                  Text('CITY    16 PAGES', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFrontPageTab(isDark, borderColor),
                _buildVisualizeDataTab(isDark, borderColor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 0: THE FRONT PAGE (Unstructured Text & Newspaper Layout)
  // =========================================================================
  Widget _buildFrontPageTab(bool isDark, Color borderColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;
        
        // Single column for narrow screens
        if (!isWide) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildUploadSection(isDark, borderColor, 'UPLOAD TEXT DOCUMENT'),
                const SizedBox(height: 24),
                if (_extractedText != null) ...[
                  _buildDocumentStatus(borderColor),
                  const SizedBox(height: 24),
                  _buildTextActionButtons(),
                  const SizedBox(height: 24),
                  if (_flowchartMermaid != null) _buildFlowchart(borderColor),
                  if (_flashcards != null) _buildFlashcardLauncher(isDark),
                ],
              ],
            ),
          );
        }

        // Multi-column for wide screens (Newspaper layout)
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column: Upload & Actions
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildUploadSection(isDark, borderColor, 'UPLOAD TEXT DOCUMENT'),
                    if (_extractedText != null) ...[
                      const SizedBox(height: 24),
                      _buildDocumentStatus(borderColor),
                      const SizedBox(height: 24),
                      _buildTextActionButtons(),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Right Column: Results
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_extractedText == null)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(48.0),
                          child: Text('Awaiting breaking news...', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontStyle: FontStyle.italic, color: Colors.grey)),
                        ),
                      ),
                    if (_flowchartMermaid != null) _buildFlowchart(borderColor),
                    if (_flowchartMermaid != null && _flashcards != null) const SizedBox(height: 32),
                    if (_flashcards != null) _buildFlashcardLauncher(isDark),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // =========================================================================
  // TAB 1: VISUALIZE DATA (Structured Data & Charts)
  // =========================================================================
  Widget _buildVisualizeDataTab(bool isDark, Color borderColor) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_tableName == null)
            _buildUploadSection(isDark, borderColor, 'DROP DATASET HERE (CSV, JSON, PARQUET)'),
            
          if (_tableName != null) ...[
            _buildDatasetStatus(borderColor),
            const SizedBox(height: 24),
            _buildQueryBar(isDark, borderColor),
            const SizedBox(height: 32),
            if (_chartSpec != null && _deckModel != null)
              _buildDataResults(isDark, borderColor),
          ]
        ],
      ),
    );
  }

  // =========================================================================
  // COMPONENT BUILDERS
  // =========================================================================

  Widget _buildUploadSection(bool isDark, Color borderColor, String title) {
    return InkWell(
      onTap: _isLoading ? null : _handleUpload,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.grey[100],
          border: Border.all(color: borderColor, width: 3),
        ),
        child: Column(
          children: [
            Icon(Icons.drive_folder_upload, size: 48, color: isDark ? Colors.white70 : Colors.black87),
            const SizedBox(height: 12),
            Text(
              _isLoading ? 'INGESTING...' : title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 1.2),
              textAlign: TextAlign.center,
            ),
            if (_isLoading) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(color: borderColor, backgroundColor: Colors.transparent),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentStatus(Color borderColor) {
    return Row(
      children: [
        Icon(Icons.subject, size: 16, color: borderColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text('DOCUMENT: ${_parsedFileName!.toUpperCase()}', 
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TextButton(
          onPressed: _resetState,
          child: Text('CLEAR', style: TextStyle(color: borderColor, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildDatasetStatus(Color borderColor) {
    return Row(
      children: [
        Icon(Icons.check_circle, size: 16, color: borderColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text('DATASET: ${_parsedFileName!.toUpperCase()}', 
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TextButton(
          onPressed: _resetState,
          child: Text('CLEAR', style: TextStyle(color: borderColor, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _resetState() {
    setState(() {
      _parsedFileName = null;
      _tableName = null;
      _extractedText = null;
      _chartSpec = null;
      _deckModel = null;
      _flowchartMermaid = null;
      _flashcards = null;
      _queryController.clear();
    });
  }

  Widget _buildTextActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _isAnalyzing ? null : () async {
            setState(() => _isAnalyzing = true);
            try {
              final mermaid = await Orchestrator.generateFlowchart(_extractedText!);
              setState(() => _flowchartMermaid = mermaid);
            } finally {
              setState(() => _isAnalyzing = false);
            }
          },
          icon: const Icon(Icons.account_tree),
          label: const Text('GENERATE FLOWCHART'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isAnalyzing ? null : () async {
            setState(() => _isAnalyzing = true);
            try {
              final rawCards = await Orchestrator.generateFlashcards(_extractedText!);
              setState(() {
                _flashcards = rawCards.map((c) => DeckCard(headline: c['front']!, body: c['back']!)).toList();
              });
            } finally {
              setState(() => _isAnalyzing = false);
            }
          },
          icon: const Icon(Icons.style),
          label: const Text('GENERATE FLASHCARDS'),
        ),
        if (_isAnalyzing) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }

  Widget _buildFlowchart(Color borderColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(thickness: 2),
        const SizedBox(height: 16),
        Text('System Architecture Map', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          height: 300,
          decoration: BoxDecoration(border: Border.all(color: borderColor)),
          child: FlowchartRenderer(mermaidSyntax: _flowchartMermaid!),
        ),
      ],
    );
  }

  Widget _buildFlashcardLauncher(bool isDark) {
    return InkWell(
      onTap: () => _launchFlashcardDeck(context),
      child: Card(
        color: isDark ? Colors.white : Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Study Deck Ready',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.black : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_flashcards!.length} flashcards generated.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark ? Colors.black87 : Colors.white70,
                    ),
                  ),
                ],
              ),
              Icon(Icons.style, color: isDark ? Colors.black : Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQueryBar(bool isDark, Color borderColor) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _queryController,
              decoration: const InputDecoration(
                hintText: 'ASK CHARTWRIGHT (e.g. "Show me revenue")',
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
                  : Text('SUBMIT', style: TextStyle(color: isDark ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataResults(bool isDark, Color borderColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(thickness: 2),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                _deckModel!.headline,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, height: 1.1),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {
                ExportService.shareAsImage(
                  ChartRenderer(spec: _chartSpec!),
                  'chartwright_${DateTime.now().millisecondsSinceEpoch}',
                );
              },
              icon: const Icon(Icons.share, size: 16),
              label: const Text('SHARE'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildDynamicChart(),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
            children: [
              TextSpan(
                text: _deckModel!.narrative.isNotEmpty ? _deckModel!.narrative[0] : '',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(height: 1.0),
              ),
              TextSpan(
                text: _deckModel!.narrative.length > 1 ? _deckModel!.narrative.substring(1) : '',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Divider(thickness: 2),
        const SizedBox(height: 16),
        InkWell(
          onTap: () => _launchDynamicDeck(context),
          child: Card(
            color: isDark ? Colors.white : Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Executive Briefing Ready',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.black : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Swipe through the generated slide deck.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.black87 : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.arrow_forward_ios, color: isDark ? Colors.black : Colors.white),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicChart() {
    if (_chartSpec!.xLabels.isEmpty || _chartSpec!.yValues.isEmpty) {
      return Container(
        height: 250,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: Colors.black12)),
        child: const Text('No valid data returned for this visualization.'),
      );
    }
    return ChartRenderer(spec: _chartSpec!);
  }

  void _launchDynamicDeck(BuildContext context) {
    if (_deckModel == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeckScreen(
          cards: [
            DeckCard(
              headline: _deckModel!.headline,
              body: _deckModel!.narrative,
            ),
            DeckCard(
              headline: _chartSpec!.title,
              body: _chartSpec!.reasoning,
              child: ChartRenderer(spec: _chartSpec!),
            ),
          ],
        ),
      ),
    );
  }

  void _launchFlashcardDeck(BuildContext context) {
    if (_flashcards == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeckScreen(
          cards: _flashcards!,
          isFlashcard: true,
        ),
      ),
    );
  }
}
