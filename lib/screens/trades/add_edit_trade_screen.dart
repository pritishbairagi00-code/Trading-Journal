import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../models/trade.dart';
import '../../providers/trade_provider.dart';

class AddEditTradeScreen extends StatefulWidget {
  final Trade? trade;
  const AddEditTradeScreen({super.key, this.trade});

  @override
  State<AddEditTradeScreen> createState() => _AddEditTradeScreenState();
}

class _AddEditTradeScreenState extends State<AddEditTradeScreen> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _date;
  final _symbolCtrl = TextEditingController();
  String _type = 'Buy';
  final _entryCtrl = TextEditingController();
  final _exitCtrl = TextEditingController();
  final _slCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _brokerageCtrl = TextEditingController(text: '0');
  String _strategy = kStrategies.first;
  String _timeframe = kTimeframes.first;
  String _emotion = kEmotions.first;
  final _notesCtrl = TextEditingController();
  String? _screenshotPath;

  bool get _isEditing => widget.trade != null;

  @override
  void initState() {
    super.initState();
    final t = widget.trade;
    _date = t?.date ?? DateTime.now();
    if (t != null) {
      _symbolCtrl.text = t.symbol;
      _type = t.type;
      _entryCtrl.text = _fmt(t.entry);
      _exitCtrl.text = _fmt(t.exit);
      _slCtrl.text = _fmt(t.stopLoss);
      _targetCtrl.text = _fmt(t.target);
      _qtyCtrl.text = _fmt(t.quantity);
      _brokerageCtrl.text = _fmt(t.brokerage);
      _strategy = kStrategies.contains(t.strategy) ? t.strategy : kStrategies.last;
      _timeframe = kTimeframes.contains(t.timeframe) ? t.timeframe : kTimeframes.first;
      _emotion = kEmotions.contains(t.emotion) ? t.emotion : kEmotions.first;
      _notesCtrl.text = t.notes;
      _screenshotPath = t.screenshotPath;
    }
    for (final c in [_entryCtrl, _exitCtrl, _slCtrl, _targetCtrl, _qtyCtrl, _brokerageCtrl]) {
      c.addListener(() => setState(() {}));
    }
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  double _d(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  double get _previewPL {
    final entry = _d(_entryCtrl);
    final exit = _d(_exitCtrl);
    final qty = _d(_qtyCtrl);
    final brokerage = _d(_brokerageCtrl);
    final gross = _type == 'Buy' ? (exit - entry) * qty : (entry - exit) * qty;
    return gross - brokerage;
  }

  double get _previewRR {
    final entry = _d(_entryCtrl);
    final sl = _d(_slCtrl);
    final target = _d(_targetCtrl);
    final risk = (entry - sl).abs();
    final reward = (target - entry).abs();
    if (risk == 0) return 0;
    return reward / risk;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2010),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'screenshot_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(picked.path).copy('${dir.path}/$fileName');
    setState(() => _screenshotPath = saved.path);
  }

  void _removeImage() => setState(() => _screenshotPath = null);

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TradeProvider>();
    final trade = Trade(
      id: widget.trade?.id ?? const Uuid().v4(),
      date: _date,
      symbol: _symbolCtrl.text.trim().toUpperCase(),
      type: _type,
      entry: _d(_entryCtrl),
      exit: _d(_exitCtrl),
      stopLoss: _d(_slCtrl),
      target: _d(_targetCtrl),
      quantity: _d(_qtyCtrl),
      brokerage: _d(_brokerageCtrl),
      strategy: _strategy,
      timeframe: _timeframe,
      emotion: _emotion,
      notes: _notesCtrl.text.trim(),
      screenshotPath: _screenshotPath,
      createdAt: widget.trade?.createdAt,
    );

    if (_isEditing) {
      await provider.updateTrade(trade);
    } else {
      await provider.addTrade(trade);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _symbolCtrl.dispose();
    _entryCtrl.dispose();
    _exitCtrl.dispose();
    _slCtrl.dispose();
    _targetCtrl.dispose();
    _qtyCtrl.dispose();
    _brokerageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String? _numValidator(String? v, {bool allowZero = true}) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v.trim());
    if (n == null) return 'Invalid number';
    if (!allowZero && n == 0) return 'Must be non-zero';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isProfit = _previewPL >= 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Trade' : 'Add Trade'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete trade?'),
                    content: const Text('This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await context.read<TradeProvider>().deleteTrade(widget.trade!.id);
                  if (mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // Auto-calculated preview
            Card(
              color: (isProfit ? AppColors.profit : AppColors.loss).withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profit / Loss', style: theme.textTheme.bodySmall),
                          Text(
                            '${isProfit ? '+' : ''}${_previewPL.toStringAsFixed(2)}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: isProfit ? AppColors.profit : AppColors.loss,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Risk : Reward', style: theme.textTheme.bodySmall),
                          Text(
                            '1 : ${_previewRR.toStringAsFixed(2)}',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            _sectionLabel('Trade Info'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(DateFormat('dd MMM yyyy').format(_date)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _symbolCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Symbol (e.g. RELIANCE)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Buy', label: Text('Buy'), icon: Icon(Icons.trending_up)),
                ButtonSegment(value: 'Sell', label: Text('Sell'), icon: Icon(Icons.trending_down)),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() => _type = v.first),
            ),
            const SizedBox(height: 20),

            _sectionLabel('Price Levels'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _entryCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Entry Price'),
                    validator: (v) => _numValidator(v, allowZero: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _exitCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Exit Price'),
                    validator: _numValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _slCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Stop Loss'),
                    validator: _numValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _targetCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Target'),
                    validator: _numValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _sectionLabel('Position Size'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    validator: (v) => _numValidator(v, allowZero: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _brokerageCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Brokerage / Fees'),
                    validator: _numValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _sectionLabel('Trade Context'),
            DropdownButtonFormField<String>(
              value: _strategy,
              decoration: const InputDecoration(labelText: 'Strategy'),
              items: kStrategies
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _strategy = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _timeframe,
              decoration: const InputDecoration(labelText: 'Timeframe'),
              items: kTimeframes
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _timeframe = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _emotion,
              decoration: const InputDecoration(labelText: 'Emotion'),
              items: kEmotions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _emotion = v!),
            ),
            const SizedBox(height: 20),

            _sectionLabel('Notes'),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'What was your setup, thesis, or lesson learned?',
              ),
            ),
            const SizedBox(height: 20),

            _sectionLabel('Screenshot'),
            if (_screenshotPath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(_screenshotPath!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Change'),
                  ),
                  TextButton.icon(
                    onPressed: _removeImage,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove'),
                  ),
                ],
              ),
            ] else
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Attach Chart Screenshot'),
              ),

            const SizedBox(height: 32),
            FilledButton(
              onPressed: _save,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(_isEditing ? 'Update Trade' : 'Save Trade'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
      );
}
