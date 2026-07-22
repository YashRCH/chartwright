import 'package:flutter/material.dart';
import 'package:flutter_mermaid/flutter_mermaid.dart';

class FlowchartRenderer extends StatelessWidget {
  final String mermaidSyntax;

  const FlowchartRenderer({super.key, required this.mermaidSyntax});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SizedBox(
          height: 350,
          child: InteractiveViewer(
            panEnabled: true,
            boundaryMargin: const EdgeInsets.all(20),
            minScale: 0.5,
            maxScale: 3,
            child: MermaidDiagram(
              code: mermaidSyntax,
            ),
          ),
        ),
      ),
    );
  }
}
