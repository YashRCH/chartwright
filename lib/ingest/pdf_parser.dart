import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfParser {
  /// Extracts all text from a PDF file.
  static Future<String> extractText(String pdfPath) async {
    try {
      final bytes = await File(pdfPath).readAsBytes();
      
      // Load the PDF document.
      final document = PdfDocument(inputBytes: bytes);
      
      // Extract text from all pages.
      final textExtractor = PdfTextExtractor(document);
      final text = textExtractor.extractText();
      
      // Dispose the document.
      document.dispose();
      
      return text;
    } catch (e) {
      throw Exception('Failed to extract text from PDF: $e');
    }
  }
}
