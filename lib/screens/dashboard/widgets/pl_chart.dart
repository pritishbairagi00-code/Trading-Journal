import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class EquityCurveChart extends StatelessWidget {
  final List<double> equityCurve;

  const EquityCurveChart({super.key, required this.equityCurve});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (equityCurve.isEmpty) {
      return SizedBox(
        height: 220,
        child: Center(
          child: Text(
            'No trades yet — add your first trade to see the equity curve.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    final spots = <FlSpot>[
      const FlSpot(0, 0),
      for (var i = 0; i < equityCurve.length; i++)
        FlSpot((i + 1).toDouble(), equityCurve[i]),
    ];

    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final padding = ((maxY - minY).abs() * 0.15).clamp(1, double.infinity);

    final lineColor =
        equityCurve.last >= 0 ? AppColors.profit : AppColors.loss;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: minY - padding,
          maxY: maxY + padding,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: ((maxY - minY).abs() / 4).clamp(1, double.infinity),
            getDrawingHorizontalLine: (_) => FlLine(
              color: theme.colorScheme.outlineVariant.withOpacity(0.3),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (value, meta) => Text(
                  value.toStringAsFixed(0),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) => touchedSpots
                  .map((s) => LineTooltipItem(
                        s.y.toStringAsFixed(2),
                        TextStyle(color: theme.colorScheme.onInverseSurface),
                      ))
                  .toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.2,
              color: lineColor,
              barWidth: 3,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: lineColor.withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
