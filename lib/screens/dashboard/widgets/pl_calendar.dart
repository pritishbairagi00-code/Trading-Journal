import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/trade_provider.dart';
import '../../trades/trade_detail_screen.dart';

class PLCalendar extends StatefulWidget {
  const PLCalendar({super.key});

  @override
  State<PLCalendar> createState() => _PLCalendarState();
}

class _PLCalendarState extends State<PLCalendar> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tradeProvider = context.watch<TradeProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime(2015, 1, 1),
              lastDay: DateTime(2100, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: CalendarFormat.month,
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
                final dayTrades = tradeProvider.tradesOnDay(selected);
                if (dayTrades.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TradeDetailScreen(trade: dayTrades.first),
                    ),
                  );
                }
              },
              onPageChanged: (focused) => _focusedDay = focused,
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) =>
                    _buildDayCell(context, day, tradeProvider),
                todayBuilder: (context, day, focusedDay) =>
                    _buildDayCell(context, day, tradeProvider, isToday: true),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _legendDot(AppColors.profit, 'Profit day'),
                  const SizedBox(width: 16),
                  _legendDot(AppColors.loss, 'Loss day'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime day, TradeProvider provider,
      {bool isToday = false}) {
    final theme = Theme.of(context);
    final pl = provider.plForDay(day);
    final hasTrades = provider.tradesOnDay(day).isNotEmpty;

    Color? bg;
    if (hasTrades) {
      bg = pl >= 0
          ? AppColors.profit.withOpacity(0.18)
          : AppColors.loss.withOpacity(0.18);
    }

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: isToday
            ? Border.all(color: theme.colorScheme.primary, width: 1.5)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        '${day.day}',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: hasTrades ? FontWeight.bold : FontWeight.normal,
          color: hasTrades
              ? (pl >= 0 ? AppColors.profit : AppColors.loss)
              : null,
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
