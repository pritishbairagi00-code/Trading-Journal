import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/trade.dart';
import '../../providers/trade_provider.dart';
import '../../widgets/trade_card.dart';
import 'add_edit_trade_screen.dart';
import 'trade_detail_screen.dart';

class TradeListScreen extends StatefulWidget {
  const TradeListScreen({super.key});

  @override
  State<TradeListScreen> createState() => _TradeListScreenState();
}

class _TradeListScreenState extends State<TradeListScreen> {
  String _query = '';
  String _filter = 'All'; // All, Win, Loss, Buy, Sell

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    List<Trade> trades = provider.trades;

    if (_query.isNotEmpty) {
      trades = trades
          .where((t) =>
              t.symbol.toLowerCase().contains(_query.toLowerCase()) ||
              t.strategy.toLowerCase().contains(_query.toLowerCase()))
          .toList();
    }

    switch (_filter) {
      case 'Win':
        trades = trades.where((t) => t.isWin).toList();
        break;
      case 'Loss':
        trades = trades.where((t) => !t.isWin && t.profitLoss != 0).toList();
        break;
      case 'Buy':
        trades = trades.where((t) => t.type == 'Buy').toList();
        break;
      case 'Sell':
        trades = trades.where((t) => t.type == 'Sell').toList();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trades'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditTradeScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Trade'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search symbol or strategy...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Win', 'Loss', 'Buy', 'Sell']
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: trades.isEmpty
                ? Center(
                    child: Text(
                      'No trades found.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: trades.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final trade = trades[i];
                      return TradeCard(
                        trade: trade,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TradeDetailScreen(trade: trade),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
