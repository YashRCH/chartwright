class ChartSpec {
  final String chartType;
  final String x;
  final String y;
  final String aggregation;
  final String title;
  final String reasoning;

  // Data properties populated post-query
  List<String> xLabels;
  List<double> yValues;

  ChartSpec({
    required this.chartType,
    required this.x,
    required this.y,
    required this.aggregation,
    required this.title,
    required this.reasoning,
    this.xLabels = const [],
    this.yValues = const [],
  });

  factory ChartSpec.fromJson(Map<String, dynamic> json) {
    return ChartSpec(
      chartType: json['chart_type']?.toString() ?? 'bar',
      x: json['x']?.toString() ?? '',
      y: json['y']?.toString() ?? '',
      aggregation: json['aggregation']?.toString() ?? 'none',
      title: json['title']?.toString() ?? 'Chart',
      reasoning: json['reasoning']?.toString() ?? '',
      xLabels: (json['x_labels'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      yValues: (json['y_values'] as List<dynamic>?)?.map((e) => (e as num).toDouble()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'chart_type': chartType,
    'x': x,
    'y': y,
    'aggregation': aggregation,
    'title': title,
    'reasoning': reasoning,
  };
}
