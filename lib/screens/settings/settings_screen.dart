import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/backup_helper.dart';
import '../../core/utils/csv_helper.dart';
import '../../providers/theme_provider.dart';
import '../../providers/trade_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _showSnack(BuildContext context, String msg) async {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<bool> _confirm(BuildContext context, String title, String content) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final tradeProvider = context.read<TradeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Appearance'),
          Card(
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: const Text('System Default'),
                  value: ThemeMode.system,
                  groupValue: themeProvider.themeMode,
                  onChanged: (v) => themeProvider.setThemeMode(v!),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Light Mode'),
                  value: ThemeMode.light,
                  groupValue: themeProvider.themeMode,
                  onChanged: (v) => themeProvider.setThemeMode(v!),
                ),
                RadioListTile<ThemeMode>(
                  title: const Text('Dark Mode'),
                  value: ThemeMode.dark,
                  groupValue: themeProvider.themeMode,
                  onChanged: (v) => themeProvider.setThemeMode(v!),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('Backup & Restore'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Backup Data'),
                  subtitle: const Text('Save a full JSON backup and share it'),
                  onTap: () async {
                    try {
                      final file = await BackupHelper.createBackup(tradeProvider.trades);
                      await BackupHelper.shareBackup(file);
                    } catch (e) {
                      if (context.mounted) _showSnack(context, 'Backup failed: $e');
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: const Text('Restore Data'),
                  subtitle: const Text('Restore trades from a backup JSON file'),
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['json'],
                    );
                    if (result == null || result.files.single.path == null) return;
                    final confirmed = await _confirm(
                      context,
                      'Restore backup?',
                      'This will merge trades from the backup file into your journal.',
                    );
                    if (!confirmed) return;
                    try {
                      final content = await File(result.files.single.path!).readAsString();
                      final trades = BackupHelper.parseBackup(content);
                      await tradeProvider.importTrades(trades);
                      if (context.mounted) {
                        _showSnack(context, 'Restored ${trades.length} trades.');
                      }
                    } catch (e) {
                      if (context.mounted) _showSnack(context, 'Restore failed: $e');
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('CSV'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined),
                  title: const Text('Export CSV'),
                  subtitle: const Text('Export all trades as a CSV file'),
                  onTap: () async {
                    try {
                      final file = await CsvHelper.exportCsv(tradeProvider.trades);
                      await CsvHelper.shareCsv(file);
                    } catch (e) {
                      if (context.mounted) _showSnack(context, 'Export failed: $e');
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('Import CSV'),
                  subtitle: const Text('Import trades from a CSV file'),
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['csv'],
                    );
                    if (result == null || result.files.single.path == null) return;
                    final confirmed = await _confirm(
                      context,
                      'Import CSV?',
                      'This will add trades from the CSV file into your journal.',
                    );
                    if (!confirmed) return;
                    try {
                      final content = await File(result.files.single.path!).readAsString();
                      final trades = CsvHelper.parseCsv(content);
                      await tradeProvider.importTrades(trades);
                      if (context.mounted) {
                        _showSnack(context, 'Imported ${trades.length} trades.');
                      }
                    } catch (e) {
                      if (context.mounted) _showSnack(context, 'Import failed: $e');
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _sectionTitle('Data'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
              title: const Text('Clear All Trades', style: TextStyle(color: Colors.red)),
              subtitle: const Text('Permanently delete all trade data'),
              onTap: () async {
                final confirmed = await _confirm(
                  context,
                  'Clear all trades?',
                  'This will permanently delete every trade in your journal. This cannot be undone.',
                );
                if (confirmed) {
                  await tradeProvider.clearAll();
                  if (context.mounted) _showSnack(context, 'All trades cleared.');
                }
              },
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Trading Journal v1.0.0',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      );
}
