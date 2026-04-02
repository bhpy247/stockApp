import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../model/candle_point.dart';

class StockLineChart extends StatelessWidget {
  final List<CandlePoint> points;
  const StockLineChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const Center(child: Text('No chart data'));
    }

    final minY = points.map((e) => e.close).reduce((a, b) => a < b ? a : b);
    final maxY = points.map((e) => e.close).reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minY: minY * 0.995,
        maxY: maxY * 1.005,
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            dotData: const FlDotData(show: false),
            barWidth: 2,
            spots: [for (int i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].close)],
          ),
        ],
      ),
    );
  }
}
