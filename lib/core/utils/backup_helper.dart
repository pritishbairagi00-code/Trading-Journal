import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/trade.dart';

class BackupHelper {
  /// Creates a full JSON backup of all trades and returns the file.
  static Future<File> createBackup(List<Trade> trades) async {
    final data = {
      'app': 'trading_journal',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'trades': trades.map((t) => t.toMap()).toList(),
    };
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'trading_journal_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonString);
    return file;
  }

  static Future<void> shareBackup(File file) async {
    await Share.shareXFiles([XFile(file.path)], text: 'Trading Journal Backup');
  }

  /// Parses a backup JSON string back into a list of Trade objects.
  static List<Trade> parseBackup(String content) {
    final decoded = jsonDecode(content);
    final list = (decoded is Map && decoded['trades'] is List)
        ? decoded['trades'] as List
        : (decoded is List ? decoded : []);
    return list
        .map((e) => Trade.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }
}
