import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/trade.dart';
import 'add_edit_trade_screen.dart';

class TradeDetailScreen extends StatelessWidget {
  final Trade trade;
  const TradeDetailScreen({super.key, required this.trade});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isProfit = trade.profitLoss >= 0;
    final color = isProfit ? AppColors.profit : AppColors.loss;

    return Scaffold(
      appBar: AppBar(
        title: Text(trade.symbol),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEditTradeScreen(trade: trade)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: color.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    (isProfit ? '+' : '') + trade.profitLoss.toStringAsFixed(2),
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(color: color, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${trade.type} · ${DateFormat('dd MMM yyyy').format(trade.date)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _infoCard('Price Levels', [
            _row('Entry', trade.entry.toStringAsFixed(2)),
            _row('Exit', trade.exit.toStringAsFixed(2)),
            _row('Stop Loss', trade.stopLoss.toStringAsFixed(2)),
            _row('Target', trade.target.toStringAsFixed(2)),
          ]),
          const SizedBox(height: 12),
          _infoCard('Position', [
            _row('Quantity', trade.quantity.toStringAsFixed(0)),
            _row('Brokerage', trade.brokerage.toStringAsFixed(2)),
            _row('Risk : Reward', '1 : ${trade.riskReward.toStringAsFixed(2)}'),
          ]),
          const SizedBox(height: 12),
          _infoCard('Context', [
            _row('Strategy', trade.strategy),
            _row('Timeframe', trade.timeframe),
            _row('Emotion', trade.emotion),
          ]),
          if (trade.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Notes', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Text(trade.notes),
                  ],
                ),
              ),
            ),
          ],
          if (trade.screenshotPath != null && File(trade.screenshotPath!).existsSync()) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(File(trade.screenshotPath!)),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoCard(String title, List<Widget> rows) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
