import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../ui/theme.dart';
import '../models/chart_spec.dart';

class ChartRenderer extends StatelessWidget {
  final ChartSpec spec;
  final List<double>? valueOverrides;

  const ChartRenderer({super.key, required this.spec, this.valueOverrides});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              spec.title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: _buildChart(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context) {
    switch (spec.chartType) {
      case 'bar':
        return _buildBarChart();
      case 'line':
        return _buildLineChart();
      case 'pie':
        return _buildPieChart();
      case 'kpi':
        return _buildKpiCard(context);
      default:
        return const Center(child: Text('Unsupported chart type'));
    }
  }

  Widget _buildBarChart() {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barGroups: List.generate(spec.yValues.length, (index) {
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: valueOverrides != null && index < valueOverrides!.length 
                     ? valueOverrides![index] 
                     : spec.yValues[index],
                color: AppTheme.chartColors[index % AppTheme.chartColors.length],
                width: 16,
                borderRadius: BorderRadius.zero, // Newspaper sharp edges
              ),
            ],
          );
        }),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < spec.xLabels.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      spec.xLabels[value.toInt()],
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  Widget _buildLineChart() {
    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(spec.yValues.length, (index) {
              final yVal = valueOverrides != null && index < valueOverrides!.length 
                           ? valueOverrides![index] 
                           : spec.yValues[index];
              return FlSpot(index.toDouble(), yVal);
            }),
            isCurved: false, // Sharp lines for newspaper feel
            color: AppTheme.chartColors[0],
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        ],
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  Widget _buildPieChart() {
    return PieChart(
      PieChartData(
        sections: List.generate(spec.yValues.length, (index) {
          final yVal = valueOverrides != null && index < valueOverrides!.length 
                       ? valueOverrides![index] 
                       : spec.yValues[index];
          return PieChartSectionData(
            value: yVal,
            title: spec.xLabels[index],
            color: AppTheme.chartColors[index % AppTheme.chartColors.length],
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
      ),
    );
  }

  Widget _buildKpiCard(BuildContext context) {
    final yVal = valueOverrides != null && valueOverrides!.isNotEmpty
                 ? valueOverrides!.first
                 : (spec.yValues.isNotEmpty ? spec.yValues.first : 0.0);
    return Center(
      child: Text(
        spec.yValues.isNotEmpty ? yVal.toStringAsFixed(2) : 'N/A',
        style: TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.bold,
          color: AppTheme.chartColors[1],
        ),
      ),
    );
  }
}
