import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/daily_blocks_store.dart';
import '../services/daily_plan.dart';
import '../styles.dart';

class StreakWeek extends StatefulWidget {
  final double dotSize;
  final double? gap;
  final bool showLetters;

  const StreakWeek({
    super.key,
    required this.dotSize,
    this.gap,
    this.showLetters = false,
  });

  @override
  State<StreakWeek> createState() => _StreakWeekState();
}

class _StreakWeekState extends State<StreakWeek> {
  static const List<String> _letters = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];
  static const List<String> _names = [
    'domingo',
    'segunda-feira',
    'terça-feira',
    'quarta-feira',
    'quinta-feira',
    'sexta-feira',
    'sábado',
  ];
  static const Color _emptyDot = Color(0xFF424248);

  @override
  void initState() {
    super.initState();
    DailyBlocksStore.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DailyBlocksStore.instance,
      builder: (context, child) {
        final store = DailyBlocksStore.instance;
        final today = store.now;
        final days = weekDays(today);
        final gap = widget.gap;

        return Row(
          mainAxisSize: gap == null ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment:
              gap == null ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
          children: [
            for (int i = 0; i < days.length; i++) ...[
              if (gap != null && i > 0) SizedBox(width: gap),
              _buildDay(store, days[i], i, today),
            ],
          ],
        );
      },
    );
  }

  Widget _buildDay(DailyBlocksStore store, DateTime day, int index, DateTime today) {
    final size = widget.dotSize;
    final large = size >= 16;
    final active = store.isActiveDay(day);
    final isToday = dayKey(day) == dayKey(today);
    final status = active ? 'concluído' : (isToday ? 'hoje' : 'sem blocos concluídos');

    return Semantics(
      label: '${_names[index]}, $status',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.showLetters) ...[
            Text(
              _letters[index],
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? Styles.purplePrimary
                  : (isToday ? Colors.transparent : _emptyDot),
              border: isToday && !active
                  ? Border.all(color: Styles.purpleLight, width: large ? 2 : 1.5)
                  : null,
            ),
            child: active && large
                ? Icon(Icons.check, size: size * 0.6, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}
