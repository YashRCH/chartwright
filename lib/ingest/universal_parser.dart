import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'excel_parser.dart';
import 'pdf_parser.dart';

enum FileTypeCategory { tabular, text, unknown }

class ParseResult {
  final FileTypeCategory category;
  final String? duckDbCompatiblePath; // Path for CSV, JSON, Parquet
  final String? extractedText; // Extracted text for PDFs or text documents

  ParseResult({
    required this.category,
    this.duckDbCompatiblePath,
    this.extractedText,
  });
}

class UniversalParser {
  /// Allows the user to pick a file and parses it based on its extension.
  static Future<ParseResult?> pickAndParseFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'json', 'parquet', 'xlsx', 'pdf', 'txt'],
    );

    if (result == null || result.files.single.path == null) {
      return null;
    }

    final filePath = result.files.single.path!;
    return parseFile(filePath);
  }

  /// Routes the file to the appropriate parser based on its extension.
  static Future<ParseResult> parseFile(String filePath) async {
    final extension = p.extension(filePath).toLowerCase();

    switch (extension) {
      // DuckDB Native Types
      case '.csv':
      case '.json':
      case '.parquet':
        return ParseResult(
          category: FileTypeCategory.tabular,
          duckDbCompatiblePath: filePath,
        );

      // Excel Files (Requires conversion to CSV for DuckDB)
      case '.xlsx':
        final tempCsvPath = await ExcelParser.convertToTempCsv(filePath);
        return ParseResult(
          category: FileTypeCategory.tabular,
          duckDbCompatiblePath: tempCsvPath,
        );

      // PDF and Text Files (For Flashcards / Flowcharts)
      case '.pdf':
        final text = await PdfParser.extractText(filePath);
        return ParseResult(
          category: FileTypeCategory.text,
          extractedText: text,
        );
      case '.txt':
        final text = await File(filePath).readAsString();
        return ParseResult(
          category: FileTypeCategory.text,
          extractedText: text,
        );

      default:
        return ParseResult(category: FileTypeCategory.unknown);
    }
  }
}
