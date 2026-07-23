import 'package:flutter/material.dart';
import '../../orchestrator/orchestrator.dart';
import 'deck_screen.dart';

class FlashcardsScreen extends StatefulWidget {
  final String extractedText;
  final String parsedFileName;

  const FlashcardsScreen({
    super.key,
    required this.extractedText,
    required this.parsedFileName,
  });

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  bool _isLoading = true; // start loading immediately

  @override
  void initState() {
    super.initState();
    _generateFlashcards(widget.extractedText);
  }

  Future<void> _generateFlashcards(String text) async {
    try {
      final rawCards = await Orchestrator.generateFlashcards(text);
      final flashcards = rawCards.map((c) => DeckCard(headline: c['front']!, body: c['back']!)).toList();
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DeckScreen(
              cards: flashcards,
              isFlashcard: true,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GENERATE FLASHCARDS'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(48.0),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[900] : Colors.grey[100],
                  border: Border.all(color: borderColor, width: 2),
                ),
                child: Column(
                  children: [
                    Icon(Icons.style, size: 64, color: isDark ? Colors.white70 : Colors.black87),
                    const SizedBox(height: 24),
                    Text(
                      _isLoading ? 'GENERATING FLASHCARDS...' : 'ERROR GENERATING FLASHCARDS',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text('DOCUMENT: ${widget.parsedFileName}', style: Theme.of(context).textTheme.labelSmall),
                    if (_isLoading) ...[
                      const SizedBox(height: 24),
                      const LinearProgressIndicator(),
                    ]
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
