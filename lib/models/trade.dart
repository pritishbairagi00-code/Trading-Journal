import 'package:hive/hive.dart';

part 'trade.g.dart';

enum TradeType { buy, sell }

enum EmotionType { confident, fearful, greedy, neutral, revenge, disciplined, fomo }

@HiveType(typeId: 0)
class Trade extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String symbol;

  @HiveField(3)
  String type; // 'Buy' or 'Sell'

  @HiveField(4)
  double entry;

  @HiveField(5)
  double exit;

  @HiveField(6)
  double stopLoss;

  @HiveField(7)
  double target;

  @HiveField(8)
  double quantity;

  @HiveField(9)
  double brokerage;

  @HiveField(10)
  String strategy;

  @HiveField(11)
  String timeframe;

  @HiveField(12)
  String emotion;

  @HiveField(13)
  String notes;

  @HiveField(14)
  String? screenshotPath;

  @HiveField(15)
  DateTime createdAt;

  Trade({
    required this.id,
    required this.date,
    required this.symbol,
    required this.type,
    required this.entry,
    required this.exit,
    required this.stopLoss,
    required this.target,
    required this.quantity,
    required this.brokerage,
    required this.strategy,
    required this.timeframe,
    required this.emotion,
    this.notes = '',
    this.screenshotPath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Auto-calculated Profit / Loss
  double get profitLoss {
    double gross;
    if (type == 'Buy') {
      gross = (exit - entry) * quantity;
    } else {
      gross = (entry - exit) * quantity;
    }
    return gross - brokerage;
  }

  /// Auto-calculated Risk:Reward ratio (reward per 1 unit of risk)
  double get riskReward {
    final risk = (entry - stopLoss).abs();
    final reward = (target - entry).abs();
    if (risk == 0) return 0;
    return reward / risk;
  }

  bool get isWin => profitLoss > 0;

  Trade copyWith({
    String? id,
    DateTime? date,
    String? symbol,
    String? type,
    double? entry,
    double? exit,
    double? stopLoss,
    double? target,
    double? quantity,
    double? brokerage,
    String? strategy,
    String? timeframe,
    String? emotion,
    String? notes,
    String? screenshotPath,
    DateTime? createdAt,
  }) {
    return Trade(
      id: id ?? this.id,
      date: date ?? this.date,
      symbol: symbol ?? this.symbol,
      type: type ?? this.type,
      entry: entry ?? this.entry,
      exit: exit ?? this.exit,
      stopLoss: stopLoss ?? this.stopLoss,
      target: target ?? this.target,
      quantity: quantity ?? this.quantity,
      brokerage: brokerage ?? this.brokerage,
      strategy: strategy ?? this.strategy,
      timeframe: timeframe ?? this.timeframe,
      emotion: emotion ?? this.emotion,
      notes: notes ?? this.notes,
      screenshotPath: screenshotPath ?? this.screenshotPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'symbol': symbol,
      'type': type,
      'entry': entry,
      'exit': exit,
      'stopLoss': stopLoss,
      'target': target,
      'quantity': quantity,
      'brokerage': brokerage,
      'strategy': strategy,
      'timeframe': timeframe,
      'emotion': emotion,
      'notes': notes,
      'screenshotPath': screenshotPath ?? '',
      'profitLoss': profitLoss,
      'riskReward': riskReward,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Trade.fromMap(Map<String, dynamic> map) {
    return Trade(
      id: map['id'].toString(),
      date: DateTime.parse(map['date']),
      symbol: map['symbol'].toString(),
      type: map['type'].toString(),
      entry: double.tryParse(map['entry'].toString()) ?? 0,
      exit: double.tryParse(map['exit'].toString()) ?? 0,
      stopLoss: double.tryParse(map['stopLoss'].toString()) ?? 0,
      target: double.tryParse(map['target'].toString()) ?? 0,
      quantity: double.tryParse(map['quantity'].toString()) ?? 0,
      brokerage: double.tryParse(map['brokerage'].toString()) ?? 0,
      strategy: map['strategy']?.toString() ?? '',
      timeframe: map['timeframe']?.toString() ?? '',
      emotion: map['emotion']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      screenshotPath:
          (map['screenshotPath'] == null || map['screenshotPath'] == '')
              ? null
              : map['screenshotPath'].toString(),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

const List<String> kStrategies = [
  'Breakout',
  'Trend Following',
  'Reversal',
  'Scalping',
  'Swing',
  'Support/Resistance',
  'Price Action',
  'News Based',
  'Other',
];

const List<String> kTimeframes = [
  '1m',
  '5m',
  '15m',
  '1H',
  '4H',
  '1D',
  '1W',
];

const List<String> kEmotions = [
  'Confident',
  'Fearful',
  'Greedy',
  'Neutral',
  'Revenge',
  'Disciplined',
  'FOMO',
];
