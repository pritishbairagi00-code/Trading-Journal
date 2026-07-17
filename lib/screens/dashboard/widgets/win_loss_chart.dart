import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class WinLossChart extends StatelessWidget {
  final int wins;
  final int losses;
  final int breakeven;

  const WinLossChart({
    super.key,
    required this.wins,
    required this.losses,
    required this.breakeven,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = wins + losses + breakeven;

    if (total == 0) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Text(
            'No data yet',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 32,
                sections: [
                  PieChartSectionData(
                    value: wins.toDouble(),
                    color: AppColors.profit,
                    title: '',
                    radius: 26,
                  ),
                  PieChartSectionData(
                    value: losses.toDouble(),
                    color: AppColors.loss,
                    title: '',
                    radius: 26,
                  ),
                  if (breakeven > 0)
                    PieChartSectionData(
                      value: breakeven.toDouble(),
                      color: theme.colorScheme.outlineVariant,
                      title: '',
                      radius: 26,
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _legendRow(theme, AppColors.profit, 'Wins', wins),
                const SizedBox(height: 8),
                _legendRow(theme, AppColors.loss, 'Losses', losses),
                if (breakeven > 0) ...[
                  const SizedBox(height: 8),
                  _legendRow(
                      theme, theme.colorScheme.outlineVariant, 'Breakeven', breakeven),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendRow(ThemeData theme, Color color, String label, int value) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text('$label ($value)', style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
