import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../models/trade.dart';

class CsvHelper {
  static const _headers = [
    'id',
    'date',
    'symbol',
    'type',
    'entry',
    'exit',
    'stopLoss',
    'target',
    'quantity',
    'brokerage',
    'strategy',
    'timeframe',
    'emotion',
    'notes',
    'screenshotPath',
    'profitLoss',
    'riskReward',
    'createdAt',
  ];

  /// Exports trades to a CSV file in app documents dir and returns the path.
  static Future<File> exportCsv(List<Trade> trades) async {
    final rows = <List<dynamic>>[_headers];
    for (final t in trades) {
      final m = t.toMap();
      rows.add(_headers.map((h) => m[h]).toList());
    }
    final csvString = const ListToCsvConverter().convert(rows);

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'trading_journal_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csvString);
    return file;
  }

  static Future<void> shareCsv(File file) async {
    await Share.shareXFiles([XFile(file.path)], text: 'Trading Journal Export');
  }

  /// Parses a CSV file's content into a list of Trade objects.
  static List<Trade> parseCsv(String content) {
    final rows = const CsvToListConverter(eol: '\n').convert(content, shouldParseNumbers: false);
    if (rows.isEmpty) return [];

    final header = rows.first.map((e) => e.toString().trim()).toList();
    final dataRows = rows.skip(1);

    final trades = <Trade>[];
    for (final row in dataRows) {
      if (row.isEmpty || (row.length == 1 && row.first.toString().trim().isEmpty)) {
        continue;
      }
      final map = <String, dynamic>{};
      for (var i = 0; i < header.length && i < row.length; i++) {
        map[header[i]] = row[i];
      }
      // Ensure an id exists
      if (map['id'] == null || map['id'].toString().isEmpty) {
        map['id'] = const Uuid().v4();
      }
      try {
        trades.add(Trade.fromMap(map));
      } catch (_) {
        // skip malformed row
      }
    }
    return trades;
  }
}
