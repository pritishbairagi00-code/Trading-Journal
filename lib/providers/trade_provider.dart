import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/trade.dart';

class TradeProvider extends ChangeNotifier {
  static const String boxName = 'tradesBox';

  late Box<Trade> _box;

  TradeProvider() {
    _box = Hive.box<Trade>(boxName);
  }

  List<Trade> get trades {
    final list = _box.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Box<Trade> get box => _box;

  Future<void> addTrade(Trade trade) async {
    await _box.put(trade.id, trade);
    notifyListeners();
  }

  Future<void> updateTrade(Trade trade) async {
    await _box.put(trade.id, trade);
    notifyListeners();
  }

  Future<void> deleteTrade(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _box.clear();
    notifyListeners();
  }

  Future<void> importTrades(List<Trade> imported, {bool replace = false}) async {
    if (replace) await _box.clear();
    final map = {for (final t in imported) t.id: t};
    await _box.putAll(map);
    notifyListeners();
  }

  // ---------------- Dashboard stats ----------------

  int get totalTrades => trades.length;

  int get winCount => trades.where((t) => t.isWin).length;

  int get lossCount => trades.where((t) => !t.isWin && t.profitLoss != 0).length;

  double get winRate {
    if (trades.isEmpty) return 0;
    return (winCount / trades.length) * 100;
  }

  double get totalPL => trades.fold(0.0, (sum, t) => sum + t.profitLoss);

  double get averageRR {
    if (trades.isEmpty) return 0;
    final valid = trades.where((t) => t.riskReward.isFinite && t.riskReward > 0);
    if (valid.isEmpty) return 0;
    return valid.fold(0.0, (sum, t) => sum + t.riskReward) / valid.length;
  }

  double get totalBrokerage => trades.fold(0.0, (sum, t) => sum + t.brokerage);

  List<Trade> tradesInRange(DateTime start, DateTime end) {
    return trades
        .where((t) =>
            !t.date.isBefore(start) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  List<Trade> tradesOnDay(DateTime day) {
    return trades
        .where((t) =>
            t.date.year == day.year &&
            t.date.month == day.month &&
            t.date.day == day.day)
        .toList();
  }

  double plForDay(DateTime day) =>
      tradesOnDay(day).fold(0.0, (sum, t) => sum + t.profitLoss);

  /// Groups trades by month key 'yyyy-MM' -> total P/L
  Map<String, double> get monthlyPL {
    final map = <String, double>{};
    for (final t in trades) {
      final key =
          '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + t.profitLoss;
    }
    return map;
  }

  /// Groups trades by ISO week -> total P/L, most recent 8 weeks
  Map<String, double> get weeklyPL {
    final map = <String, double>{};
    for (final t in trades) {
      final weekStart = t.date.subtract(Duration(days: t.date.weekday - 1));
      final key =
          '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + t.profitLoss;
    }
    return map;
  }

  Map<String, int> get strategyBreakdown {
    final map = <String, int>{};
    for (final t in trades) {
      map[t.strategy] = (map[t.strategy] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get emotionBreakdown {
    final map = <String, int>{};
    for (final t in trades) {
      map[t.emotion] = (map[t.emotion] ?? 0) + 1;
    }
    return map;
  }

  /// Cumulative equity curve as list of (index, cumulative P/L)
  List<double> get equityCurve {
    final sorted = List<Trade>.from(trades)
      ..sort((a, b) => a.date.compareTo(b.date));
    double running = 0;
    return sorted.map((t) {
      running += t.profitLoss;
      return running;
    }).toList();
  }
}
