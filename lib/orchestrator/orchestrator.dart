import 'dart:convert';
import '../ai/llm_client.dart';
import '../ai/prompts.dart';
import '../query/duckdb_service.dart';
import '../models/chart_spec.dart';
import '../models/slide_model.dart';

class Orchestrator {
  /// 1. Ingest Data
  static Future<void> ingestData(String filePath, String tableName) async {
    await DuckDbService.loadFile(filePath, tableName);
  }

  /// 2. Generate Chart Spec
  static Future<ChartSpec> generateChart(String tableName, String userGoal) async {
    final schema = DuckDbService.getTableSchema(tableName);
    final profile = DuckDbService.getTableProfile(tableName, schema);
    
    final prompt = """
User Goal: $userGoal
Schema: ${jsonEncode(schema.map((e) => e.toJson()).toList())}
Profile: ${jsonEncode(profile)}
""";

    final jsonString = await LlmClient.generateContent(
      prompt: prompt,
      systemInstruction: AiPrompts.chartSpecSystem,
      expectJson: true,
    );
    
    try {
      final json = jsonDecode(jsonString);
      final spec = ChartSpec.fromJson(json);
      
      // Query DuckDB to populate the chart data
      String sql;
      if (spec.aggregation.toLowerCase() == 'none' || spec.aggregation.isEmpty) {
        sql = 'SELECT "${spec.x}", "${spec.y}" FROM "$tableName" WHERE "${spec.x}" IS NOT NULL AND "${spec.y}" IS NOT NULL LIMIT 10';
      } else {
        sql = 'SELECT "${spec.x}", ${spec.aggregation.toUpperCase()}("${spec.y}") as val FROM "$tableName" WHERE "${spec.x}" IS NOT NULL GROUP BY "${spec.x}" ORDER BY val DESC LIMIT 10';
      }
      
      try {
        final results = DuckDbService.executeQuery(sql);
        if (results.isNotEmpty) {
          final xKey = spec.x;
          // The yKey might be aliased as 'val' or the raw name depending on aggregation
          final yKey = results.keys.firstWhere((k) => k != xKey, orElse: () => '');
          
          if (yKey.isNotEmpty) {
            spec.xLabels = results[xKey]?.map((e) => e?.toString() ?? '').toList() ?? [];
            spec.yValues = results[yKey]?.map((e) {
              if (e is num) return e.toDouble();
              if (e is String) return double.tryParse(e) ?? 0.0;
              return 0.0;
            }).toList() ?? [];
          }
        }
      } catch (e) {
        // Query failed, return empty data
      }
      
      return spec;
    } catch (e) {
      // Fallback in case of parse error
      return ChartSpec(
        chartType: 'table',
        x: schema.isNotEmpty ? schema.first.name : '',
        y: schema.length > 1 ? schema[1].name : '',
        aggregation: 'none',
        title: 'Data Preview',
        reasoning: 'Failed to parse AI response.',
      );
    }
  }

  /// 3. Ask Data Question (SQL Generation + Execution)
  static Future<Map<String, List<Object?>>> askDataQuestion(String tableName, String userQuestion) async {
    final schema = DuckDbService.getTableSchema(tableName);
    
    final prompt = """
Table Name: $tableName
Schema: ${jsonEncode(schema.map((e) => e.toJson()).toList())}
Question: $userQuestion
""";

    final sql = await LlmClient.generateContent(
      prompt: prompt,
      systemInstruction: AiPrompts.promptToSqlSystem,
    );
    
    // Clean up SQL if LLM wrapped in markdown
    final cleanSql = sql.replaceAll('```sql', '').replaceAll('```', '').trim();
    
    return DuckDbService.executeQuery(cleanSql);
  }

  /// 4. Generate Narrative Deck
  static Future<SlideModel> generateNarrativeDeck(Map<String, dynamic> facts) async {
    final prompt = """
Facts: ${jsonEncode(facts)}
""";
    final jsonString = await LlmClient.generateContent(
      prompt: prompt,
      systemInstruction: AiPrompts.slideNarrativeSystem,
      expectJson: true,
    );
    
    try {
      final json = jsonDecode(jsonString);
      return SlideModel.fromJson(json);
    } catch (e) {
      return SlideModel(headline: 'Analysis Complete', narrative: 'Here are the findings based on the data.');
    }
  }

  /// 5. Generate Flowchart
  static Future<String> generateFlowchart(String text) async {
    final mermaidStr = await LlmClient.generateContent(
      prompt: text,
      systemInstruction: AiPrompts.textToFlowchartSystem,
    );
    return mermaidStr.replaceAll('```mermaid', '').replaceAll('```', '').trim();
  }

  /// 6. Generate Flashcards
  static Future<List<Map<String, String>>> generateFlashcards(String text) async {
    final jsonString = await LlmClient.generateContent(
      prompt: text,
      systemInstruction: AiPrompts.conceptExtractionSystem,
      expectJson: true,
    );
    
    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((e) => {
        'front': e['front']?.toString() ?? '',
        'back': e['back']?.toString() ?? '',
      }).toList();
    } catch (e) {
      return [
        {'front': 'Extraction Failed', 'back': 'Could not extract flashcards from text.'}
      ];
    }
  }
}
