import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/trade_provider.dart';
import '../trades/add_edit_trade_screen.dart';
import 'widgets/pl_calendar.dart';
import 'widgets/pl_chart.dart';
import 'widgets/stat_card.dart';
import 'widgets/win_loss_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    final currency = NumberFormat.currency(symbol: '₹', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add trade',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddEditTradeScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                  title: 'Total Trades',
                  value: '${provider.totalTrades}',
                  icon: Icons.receipt_long,
                ),
                StatCard(
                  title: 'Win Rate',
                  value: '${provider.winRate.toStringAsFixed(1)}%',
                  icon: Icons.emoji_events_outlined,
                  valueColor: provider.winRate >= 50
                      ? AppColors.profit
                      : AppColors.loss,
                ),
                StatCard(
                  title: 'Total P/L',
                  value: currency.format(provider.totalPL),
                  icon: Icons.account_balance_wallet_outlined,
                  valueColor: provider.totalPL >= 0
                      ? AppColors.profit
                      : AppColors.loss,
                ),
                StatCard(
                  title: 'Avg Risk:Reward',
                  value: '1 : ${provider.averageRR.toStringAsFixed(2)}',
                  icon: Icons.balance_outlined,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Equity Curve', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: EquityCurveChart(equityCurve: provider.equityCurve),
              ),
            ),
            const SizedBox(height: 20),
            Text('Win / Loss Breakdown', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: WinLossChart(
                  wins: provider.winCount,
                  losses: provider.lossCount,
                  breakeven: provider.totalTrades - provider.winCount - provider.lossCount,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Calendar View', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            const PLCalendar(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
