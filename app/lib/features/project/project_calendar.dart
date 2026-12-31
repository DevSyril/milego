import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates.dart';
import '../../core/layout.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/today.dart';
import '../../data/providers.dart';
import 'calendar_view.dart';

/// Each mark has its own shape: the colour says nothing more.
(IconData, String) _legendOf(CalendarMark mark) => switch (mark) {
  CalendarMark.created => (MilegoIcons.circle, 'Début'),
  CalendarMark.contribution => (MilegoIcons.plus, 'Versement'),
  CalendarMark.withdrawal => (MilegoIcons.minus, 'Retrait'),
  CalendarMark.milestoneReached => (MilegoIcons.check, 'Palier atteint'),
  CalendarMark.milestoneExpected => (MilegoIcons.flag, 'Palier prévu'),
  CalendarMark.suspended => (MilegoIcons.pause, 'Suspension'),
  CalendarMark.suspensionEnd => (MilegoIcons.play, 'Fin de suspension'),
  CalendarMark.deadline => (MilegoIcons.bell, 'Échéance'),
  CalendarMark.arrival => (MilegoIcons.trophy, 'Arrivée'),
};

String _lowerFirst(String text) =>
    text.substring(0, 1).toLowerCase() + text.substring(1);

/// The project month by month. As wide as the screen, for its days to be large
/// enough to touch.
class ProjectCalendar extends ConsumerStatefulWidget {
  const ProjectCalendar(this.project, {super.key});

  final Project project;

  @override
  ConsumerState<ProjectCalendar> createState() => _ProjectCalendarState();
}

class _ProjectCalendarState extends ConsumerState<ProjectCalendar> {
  /// The one of today until another is chosen.
  Day? _month;
  Day? _selected;

  void _show(Day? month) => setState(() {
    _month = month;
    _selected = null;
  });

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(snapshotProvider).value ?? BudgetSnapshot.empty;
    final today = ref.watch(todayProvider);
    final view = calendarViewOf(s, widget.project, today);
    final text = context.text;
    final month = _month ?? firstOfMonth(today);
    final name = monthName(month.month);
    final marks = {
      for (final events in view.events.values)
        for (final e in events) e.mark,
    };
    final selected = _selected;

    return Panel(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                RoundIconButton(
                  icon: MilegoIcons.chevronRight,
                  isFlipped: true,
                  tooltip: 'Mois précédent',
                  onPressed: month <= view.firstMonth
                      ? null
                      : () => _show(month.addMonths(-1)),
                ),
                Expanded(
                  child: Text(
                    '${name[0].toUpperCase()}${name.substring(1)} '
                    '${month.year}',
                    style: text.titleSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                RoundIconButton(
                  icon: MilegoIcons.chevronRight,
                  tooltip: 'Mois suivant',
                  onPressed: month >= view.lastMonth
                      ? null
                      : () => _show(month.addMonths(1)),
                ),
              ],
            ),
          ),
          if (month != firstOfMonth(today))
            Center(
              child: TextButton(
                onPressed: () => _show(null),
                child: const Text("Aujourd'hui"),
              ),
            ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: LimitedTextScale(
              child: Row(
                children: [
                  for (final letter in const [
                    'L',
                    'M',
                    'M',
                    'J',
                    'V',
                    'S',
                    'D',
                  ])
                    Expanded(
                      child: Text(
                        letter,
                        style: text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (var week = 0; week < weeksOf(month); week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: switch (month.addDays(
                      week * 7 + i + 1 - month.weekday,
                    )) {
                      final day when day.month == month.month => _DayCell(
                        day,
                        today: today,
                        events: view.events[day] ?? const [],
                        isSuspended: view.isSuspended(day),
                        isSelected: day == selected,
                        onTap: () {
                          Touch.select();
                          setState(
                            () => _selected = day == selected ? null : day,
                          );
                        },
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
              ],
            ),
          if (selected != null)
            _DayDetail(
              selected,
              today: today,
              events: view.events[selected] ?? const [],
              isSuspended: view.isSuspended(selected),
            ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                for (final mark in CalendarMark.values)
                  if (marks.contains(mark)) _Legend(mark),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell(
    this.day, {
    required this.today,
    required this.events,
    required this.isSuspended,
    required this.isSelected,
    required this.onTap,
  });

  final Day day;
  final Day today;
  final List<CalendarEvent> events;
  final bool isSuspended;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasDetail = events.isNotEmpty || isSuspended;
    final ink = isSelected
        ? c.onAction
        : events.isEmpty
        ? c.softInk
        : c.ink;
    final marks = {for (final e in events) e.mark};
    final cell = SizedBox(
      height: isLargeText(context) ? 66 : 54,
      child: CustomPaint(
        painter: isSuspended ? _Hatch(c.sunken) : null,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(minWidth: 38),
            height: isLargeText(context) ? 60 : 48,
            decoration: BoxDecoration(
              color: isSelected ? c.action : null,
              borderRadius: BorderRadius.circular(Radii.innerField),
              border: day == today
                  ? Border.all(color: c.action, width: 2)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LimitedTextScale(
                  child: Text(
                    '${day.day}',
                    style: context.text.bodyMedium!.copyWith(
                      color: ink,
                      height: 1.2,
                      fontWeight: events.isEmpty ? null : FontWeight.w600,
                    ),
                  ),
                ),
                if (marks.isNotEmpty)
                  // Three a line, smaller from the third on.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 36,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            for (final mark in marks)
                              Icon(
                                _legendOf(mark).$1,
                                size: marks.length > 2 ? 12 : 14,
                                color: isSelected ? c.onAction : c.action,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final label = [
      formatDate(day, today: today),
      if (day == today) "aujourd'hui",
      for (final e in events) _lowerFirst(e.text),
      if (isSuspended) 'suspendu',
    ].join(', ');
    return Semantics(
      container: true,
      label: label,
      button: hasDetail,
      selected: hasDetail ? isSelected : null,
      onTap: hasDetail ? onTap : null,
      excludeSemantics: true,
      child: hasDetail
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: cell,
            )
          : cell,
    );
  }
}

/// The band that joins the days of a suspension.
class _Hatch extends CustomPainter {
  const _Hatch(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final band = Rect.fromLTWH(0, 6, size.width, size.height - 12);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3;
    canvas
      ..save()
      ..clipRect(band);
    for (var x = -size.height; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hatch old) => old.color != color;
}

class _DayDetail extends StatelessWidget {
  const _DayDetail(
    this.day, {
    required this.today,
    required this.events,
    required this.isSuspended,
  });

  final Day day;
  final Day today;
  final List<CalendarEvent> events;
  final bool isSuspended;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    Widget line(IconData icon, String label, [int? amount]) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.action),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 10,
              children: [
                Text(label, style: text.bodyLarge),
                if (amount != null)
                  Text(
                    '${amount > 0 ? '+' : ''}${formatFrancs(amount)}',
                    style: text.titleMedium,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(formatDate(day, today: today), style: text.titleSmall),
            for (final e in events)
              line(_legendOf(e.mark).$1, e.text, e.amount),
            if (isSuspended) line(MilegoIcons.pause, 'Projet suspendu'),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.mark);

  final CalendarMark mark;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = _legendOf(mark);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: context.colors.action),
        const SizedBox(width: 5),
        Flexible(child: Text(label, style: context.text.bodySmall)),
      ],
    );
  }
}
