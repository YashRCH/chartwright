import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

class ExcelParser {
  /// Reads an Excel file and converts its first sheet to a temporary CSV file.
  /// This allows DuckDB to natively query the data using its CSV importer.
  static Future<String> convertToTempCsv(String excelPath) async {
    final bytes = await File(excelPath).readAsBytes();
    final excel = Excel.decodeBytes(bytes);

    if (excel.tables.isEmpty) {
      throw Exception("No tables found in Excel file.");
    }

    // Default to the first sheet
    final sheetName = excel.tables.keys.first;
    final table = excel.tables[sheetName]!;

    // Build CSV content
    final csvBuffer = StringBuffer();
    for (var row in table.rows) {
      final rowStrings = row.map((cell) {
        if (cell == null) return '';
        // Escape quotes and wrap in quotes if there's a comma
        final val = cell.value.toString().replaceAll('"', '""');
        if (val.contains(',')) {
          return '"$val"';
        }
        return val;
      }).toList();
      csvBuffer.writeln(rowStrings.join(','));
    }

    // Write to a temporary file
    final tempDir = await getTemporaryDirectory();
    final tempCsv = File('${tempDir.path}/temp_chartwright_data.csv');
    await tempCsv.writeAsString(csvBuffer.toString());

    return tempCsv.path;
  }
}
