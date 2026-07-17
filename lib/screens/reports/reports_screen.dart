import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/trade_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Monthly'),
            Tab(text: 'Weekly'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _MonthlyReportTab(),
          _WeeklyReportTab(),
        ],
      ),
    );
  }
}

class _MonthlyReportTab extends StatelessWidget {
  const _MonthlyReportTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    final data = provider.monthlyPL;
    final keys = data.keys.toList()..sort();

    return _ReportList(
      keys: keys,
      data: data,
      labelBuilder: (key) {
        final parts = key.split('-');
        final date = DateTime(int.parse(parts[0]), int.parse(parts[1]));
        return DateFormat('MMMM yyyy').format(date);
      },
    );
  }
}

class _WeeklyReportTab extends StatelessWidget {
  const _WeeklyReportTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    final data = provider.weeklyPL;
    final keys = data.keys.toList()..sort();

    return _ReportList(
      keys: keys,
      data: data,
      labelBuilder: (key) {
        final parts = key.split('-');
        final start = DateTime(
            int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        final end = start.add(const Duration(days: 6));
        return '${DateFormat('dd MMM').format(start)} – ${DateFormat('dd MMM yyyy').format(end)}';
      },
    );
  }
}

class _ReportList extends StatelessWidget {
  final List<String> keys;
  final Map<String, double> data;
  final String Function(String) labelBuilder;

  const _ReportList({
    required this.keys,
    required this.data,
    required this.labelBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (keys.isEmpty) {
      return Center(
        child: Text('No trade data yet.', style: theme.textTheme.bodyLarge),
      );
    }

    final reversedKeys = keys.reversed.toList();
    final maxAbs = data.values.map((v) => v.abs()).fold<double>(0, (a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
            child: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxAbs == 0 ? 10 : maxAbs * 1.2,
                  minY: maxAbs == 0 ? -10 : -maxAbs * 1.2,
                  titlesData: const FlTitlesData(
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 44)),
                  ),
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    for (var i = 0; i < keys.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: data[keys[i]] ?? 0,
                            color: (data[keys[i]] ?? 0) >= 0
                                ? AppColors.profit
                                : AppColors.loss,
                            width: 14,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...reversedKeys.map((key) {
          final pl = data[key] ?? 0;
          final isProfit = pl >= 0;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(labelBuilder(key)),
              trailing: Text(
                '${isProfit ? '+' : ''}${pl.toStringAsFixed(2)}',
                style: TextStyle(
                  color: isProfit ? AppColors.profit : AppColors.loss,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
