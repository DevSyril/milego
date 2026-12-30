import 'package:material_ui/material_ui.dart';

import 'masking.dart';
import 'money.dart';
import 'motion.dart';

/// An amount that runs to its new value when it changes on screen. A screen
/// reader hears the final one at once.
class CountedAmount extends StatefulWidget {
  const CountedAmount(this.amount, {this.suffix = '', this.style, super.key});

  final int amount;
  final String suffix;
  final TextStyle? style;

  @override
  State<CountedAmount> createState() => _CountedAmountState();
}

class _CountedAmountState extends State<CountedAmount>
    with SingleTickerProviderStateMixin, PlaysOnChange {
  late final _count = AnimationController(vsync: this, value: 1);
  Animation<double> _run = const AlwaysStoppedAnimation(1);
  late int _from = widget.amount;
  late int _to = widget.amount;

  int get _shown => _from + ((_to - _from) * _run.value).round();

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CountedAmount old) {
    super.didUpdateWidget(old);
    if (old.suffix != widget.suffix || AmountMask.isOnIn(context)) {
      skip();
    } else if (old.amount != widget.amount) {
      changed();
    }
  }

  @override
  void skip() {
    _count.value = 1;
    _from = _to = widget.amount;
  }

  @override
  void play(Duration delay) {
    final total = Motion.count + delay;
    _from = _shown;
    _to = widget.amount;
    _run = _count.drive(
      CurveTween(
        curve: Interval(
          delay.inMicroseconds / total.inMicroseconds,
          1,
          curve: Curves.easeOutExpo,
        ),
      ),
    );
    _count
      ..duration = total
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    String text(int amount) => '${formatFrancs(amount)}${widget.suffix}';
    if (AmountMask.isOnIn(context)) {
      return AmountText(text(widget.amount), style: widget.style);
    }
    return AnimatedBuilder(
      animation: _count,
      builder: (_, _) => Text(
        text(_shown),
        style: widget.style,
        semanticsLabel: text(widget.amount),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}
