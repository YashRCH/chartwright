import 'package:flutter/material.dart';

import '../../export/export_service.dart';

class DeckCard {
  final String headline;
  final String body;
  final Widget? child;

  DeckCard({required this.headline, required this.body, this.child});
}

class DeckScreen extends StatelessWidget {
  final List<DeckCard> cards;
  final bool isFlashcard;

  const DeckScreen({super.key, required this.cards, this.isFlashcard = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isFlashcard ? 'Study Deck' : 'Presentation Deck'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () {
              // Extract widgets to capture
              final List<Widget> pages = [];
              for (int i = 0; i < cards.length; i++) {
                pages.add(
                  isFlashcard
                      ? _buildFlashcard(context, cards[i], i)
                      : _buildPptSlide(context, cards[i], i),
                );
              }
              ExportService.shareAsPdf(pages, 'chartwright_deck_${DateTime.now().millisecondsSinceEpoch}', context);
            },
          )
        ],
      ),
      body: PageView.builder(
        controller: PageController(viewportFraction: 0.85),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 32.0),
            child: isFlashcard 
              ? _buildFlashcard(context, card, index) 
              : _buildPptSlide(context, card, index),
          );
        },
      ),
    );
  }

  Widget _buildPptSlide(BuildContext context, DeckCard card, int index) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                card.headline,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            if (card.child != null) ...[
              Expanded(flex: 3, child: card.child!),
              const SizedBox(height: 24),
              Flexible(
                flex: 2,
                child: SingleChildScrollView(
                  child: Text(
                    card.body,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ] else ...[
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      card.body,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              '${index + 1} / ${cards.length}',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.right,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlashcard(BuildContext context, DeckCard card, int index) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Q: ${card.headline}',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    'A: ${card.body}',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
