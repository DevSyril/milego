import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/dock.dart';
import '../core/milego_colors.dart';
import '../core/milego_icons.dart';
import '../core/motion.dart';
import '../core/pressable.dart';
import '../core/theme.dart';

const _height = 60.0;
const _inset = 6.0;

/// The smallest thing a finger can aim at.
const _target = 48.0;
const _iconSize = 22.0;
const _before = 10.0;
const _between = 5.0;
const _after = 11.0;

/// How small a name can get before it is left out.
const _smallest = .85;

/// The tabs in a capsule that floats over the page, with what adds an expense
/// next to it. Only the open tab gives its name.
class CapsuleBar extends StatelessWidget {
  const CapsuleBar({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
    super.key,
  });

  static const pill = ValueKey('open tab');

  final List<(IconData, String)> tabs;
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 380;
    final margin = isNarrow ? 12.0 : 16.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        margin,
        0,
        margin,
        max(14, MediaQuery.viewPaddingOf(context).bottom + 6),
      ),
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(_height / 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(_inset),
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        _tabs(context, constraints.maxWidth),
                  ),
                ),
              ),
            ),
            SizedBox(width: isNarrow ? 8 : 10),
            FloatingActionButton(
              tooltip: 'Nouvelle dépense',
              onPressed: onAdd,
              child: const Icon(MilegoIcons.plus),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs(BuildContext context, double width) {
    final c = context.colors;
    final style = context.text.labelMedium!.copyWith(
      fontSize: 13.5,
      height: 1.2,
      fontWeight: FontWeight.w600,
    );
    final names = [
      for (final (_, name) in tabs)
        _widthOf(name, style, MediaQuery.textScalerOf(context)),
    ];
    // All the tabs have a name once open, or none has.
    final room =
        width - (tabs.length - 1) * _target - _iconSize - _before - _between;
    final hasNames = room - _after >= names.reduce(max) * _smallest;

    final named = min(names[selected], room - _after);
    final open = hasNames
        ? _before + _iconSize + _between + named + _after
        : width / tabs.length;
    final closed = (width - open) / (tabs.length - 1);
    final pillWidth = hasNames ? open : _target + 4;
    final pillLeft = selected * closed + (open - pillWidth) / 2;

    final duration = Motion.of(context, Motion.medium);
    return RepaintBoundary(
      child: Stack(
        children: [
          AnimatedPositioned(
            key: pill,
            duration: duration,
            curve: Motion.arrive,
            left: pillLeft,
            width: pillWidth,
            top: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                // Without a name, the shape alone has to be seen.
                color: hasNames ? c.mint : c.action,
                borderRadius: BorderRadius.circular(_height / 2 - _inset),
              ),
            ),
          ),
          for (final (i, (icon, name)) in tabs.indexed)
            AnimatedPositioned(
              duration: duration,
              curve: Motion.arrive,
              left: i * closed + (i > selected ? open - closed : 0),
              width: i == selected ? open : closed,
              top: 0,
              bottom: 0,
              child: _Tab(
                icon: icon,
                name: name,
                place: 'onglet ${i + 1} sur ${tabs.length}',
                isOpen: i == selected,
                nameWidth: i == selected && hasNames ? named : 0,
                style: style.copyWith(color: c.onMint),
                color: i != selected
                    ? c.softInk
                    : hasNames
                    ? c.onMint
                    : c.onAction,
                duration: duration,
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }

  static double _widthOf(String name, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: name, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.name,
    required this.place,
    required this.isOpen,
    required this.nameWidth,
    required this.style,
    required this.color,
    required this.duration,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String place;
  final bool isOpen;

  /// What the name takes: nothing when it is not shown.
  final double nameWidth;
  final TextStyle style;
  final Color color;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasName = nameWidth > 0;
    return Semantics(
      container: true,
      label: '$name, $place',
      button: true,
      selected: isOpen,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: Pressable(
          onTap: onTap,
          radius: _height / 2 - _inset,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: _iconSize, color: color),
                AnimatedContainer(
                  duration: duration,
                  curve: Motion.arrive,
                  width: hasName ? _between + nameWidth : 0,
                  padding: EdgeInsets.only(left: hasName ? _between : 0),
                  child: AnimatedOpacity(
                    duration: duration,
                    opacity: hasName ? 1 : 0,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(name, style: style, maxLines: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What scrolls behind the bar, and behind what floats above it, goes away
/// softly.
class BottomFade extends StatelessWidget {
  const BottomFade({required this.isTall, super.key});

  /// Whether something floats above the bar.
  final bool isTall;

  @override
  Widget build(BuildContext context) {
    final ground = context.colors.ground;
    final bar = MediaQuery.paddingOf(context).bottom;
    // It ends below the last words of a page scrolled to its end.
    final (solid, soft) = isTall
        ? (bar + dockGap + 12, 64.0)
        : (max(0.0, bar - 20), 36.0);
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: solid + soft,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ground.withValues(alpha: 0), ground, ground],
              stops: [0, soft / (solid + soft), 1],
            ),
          ),
        ),
      ),
    );
  }
}
