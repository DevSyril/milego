import 'package:material_ui/material_ui.dart';

import '../../core/art.dart';
import '../../core/counted_amount.dart';
import '../../core/envelope_paper.dart';
import '../../core/layout.dart';
import '../../core/masking.dart';
import '../../core/milego_colors.dart';
import '../../core/milego_icons.dart';
import '../../core/money.dart';
import '../../core/motion.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import 'home_view.dart';

/// Two envelopes side by side, one when there is no room.
class EnvelopeGrid extends StatelessWidget {
  const EnvelopeGrid(this.lines, {required this.onTap, super.key});

  final List<EnvelopeLine> lines;
  final ValueChanged<EnvelopeLine> onTap;

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final columns =
        isLargeText(context) || MediaQuery.sizeOf(context).width < 340 ? 1 : 2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        Widget tile(EnvelopeLine line) => SizedBox(
          key: ValueKey(line.envelope.id),
          width: width,
          child: EnvelopeTile(line, width: width, onTap: () => onTap(line)),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < lines.length; i += columns)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : _gap),
                child: columns == 1
                    ? tile(lines[i])
                    : IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: _gap,
                          children: [
                            tile(lines[i]),
                            if (i + 1 < lines.length) tile(lines[i + 1]),
                          ],
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }
}

/// An envelope with what it allows today.
class EnvelopeTile extends StatefulWidget {
  const EnvelopeTile(
    this.line, {
    required this.width,
    required this.onTap,
    super.key,
  });

  final EnvelopeLine line;
  final double width;
  final VoidCallback onTap;

  @override
  State<EnvelopeTile> createState() => _EnvelopeTileState();
}

class _EnvelopeTileState extends State<EnvelopeTile>
    with SingleTickerProviderStateMixin, PlaysOnChange {
  static const _out = Duration(milliseconds: 120);
  static const _back = Duration(milliseconds: 380);

  late final _tidy = AnimationController(vsync: this);
  Animation<double> _offset = const AlwaysStoppedAnimation(0);

  @override
  void dispose() {
    _tidy.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(EnvelopeTile old) {
    super.didUpdateWidget(old);
    if (widget.line.available < old.line.available) changed();
  }

  @override
  void skip() {}

  /// The object goes down and comes back: the expense is put away.
  @override
  void play(Duration delay) {
    final total = delay + _out + _back;
    setState(
      () => _offset = _tidy.drive(
        OutAndBack(
          height: 10,
          delay: delay,
          out: _out,
          total: total,
          spring: Motion.pocketSpring,
        ),
      ),
    );
    _tidy
      ..duration = total
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final line = widget.line;
    final art = artOf(line.envelope.name);
    final isShort = line.flag == EnvelopeFlag.overspent;
    final pace = line.pace ?? 0;

    return Pressable(
      onTap: widget.onTap,
      radius: Radii.envelope,
      inkInset: const EdgeInsets.only(top: 44),
      child: RepaintBoundary(
        child: EnvelopePaper(
          width: widget.width,
          art: isShort ? null : art,
          lining: art.lining(isDark: c.isDark),
          isEmpty: line.available == 0,
          objectOffset: _offset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                line.envelope.name,
                style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (isShort)
                ErrorLine(
                  style: text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                  child: AmountText(
                    'il manque ${formatFrancs(-line.available)}',
                  ),
                )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: CountedAmount(
                    pace > 0 ? pace : line.available,
                    suffix: pace > 0 ? '/jour' : '',
                    style: text.titleMedium,
                  ),
                ),
              if (line.flag == EnvelopeFlag.fast)
                Row(
                  children: [
                    Icon(MilegoIcons.trendingUp, size: 16, color: c.softInk),
                    const SizedBox(width: 4),
                    Flexible(child: Text('part vite', style: text.bodySmall)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
