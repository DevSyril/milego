import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'milego_colors.dart';
import 'milego_icons.dart';
import 'pressable.dart';
import 'theme.dart';

/// What stays free on each side of a screen: less when words need the room.
double pageMargin(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 || isLargeText(context) ? 16 : 24;

/// Whether the text is too large for two things side by side.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

/// A date or an amount already very large: it stops growing at 150 %, and
/// shrinks rather than being cut.
class BigText extends StatelessWidget {
  const BigText({
    required this.child,
    this.alignment = AlignmentDirectional.centerStart,
    super.key,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => LimitedTextScale(
    child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
  );
}

/// For the largest styles, from 28 up: at 150 % they are still larger than any
/// other text, and their longest words fit on a line.
class LimitedTextScale extends StatelessWidget {
  const LimitedTextScale({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child);
}

/// The title of a tab, in the page itself.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => LimitedTextScale(
    child: Semantics(
      header: true,
      child: Text(title, style: context.text.headlineMedium),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {this.top = 28, super.key});

  final String title;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 12),
    child: Semantics(
      header: true,
      child: Text(title, style: context.text.titleLarge),
    ),
  );
}

/// The plain card everything else sits on.
class Panel extends StatelessWidget {
  const Panel({
    required this.child,
    this.color,
    this.radius = Radii.card,
    this.padding = const EdgeInsets.all(18),
    super.key,
  });

  final Widget child;
  final Color? color;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color ?? context.colors.surface,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// Rows that belong together. They are told apart by space alone.
class ListCard extends StatelessWidget {
  const ListCard({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// One row of a [ListCard].
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.value,
    this.trailing,
    this.onTap,
    this.isDisabled = false,
    this.isDanger = false,
    this.holdsButtons = false,
    this.end = 18,
    super.key,
  });

  /// A row that does something: an icon, a name and an arrow.
  ListRow.action({
    required IconData icon,
    required String label,
    required this.onTap,
    this.isDanger = false,
    this.subtitle,
    super.key,
  }) : title = Text(label),
       leading = _ActionIcon(icon, isDanger: isDanger, isOff: onTap == null),
       value = null,
       trailing = isDanger ? null : const RowArrow(),
       isDisabled = onTap == null,
       holdsButtons = false,
       end = 18;

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;

  /// At the end, or below when the text is large.
  final Widget? value;

  /// Always at the end: small, or a control.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// A button that cannot be used now.
  final bool isDisabled;
  final bool isDanger;
  final bool holdsButtons;

  /// What stays free at the end.
  final double end;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = context.text;
    final isLarge = isLargeText(context);
    final name = DefaultTextStyle.merge(
      style: text.labelLarge!.copyWith(
        color: isDisabled
            ? c.softInk
            : isDanger
            ? c.error
            : c.ink,
      ),
      child: title,
    );
    final names = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        switch (value) {
          null => name,
          // Below rather than cutting a word.
          final value => Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              name,
              DefaultTextStyle.merge(style: text.titleMedium, child: value),
            ],
          ),
        },
        if (subtitle case final subtitle?)
          DefaultTextStyle.merge(style: text.bodyMedium, child: subtitle),
      ],
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(isLarge ? 14 : 18, 8, end, 8),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 14),
            ],
            Expanded(child: names),
            if (trailing case final trailing?
                when !isLarge || trailing is! RowArrow) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ),
    );
    if (onTap case final onTap?) {
      return Pressable(
        onTap: onTap,
        radius: Radii.choice,
        inkInset: const EdgeInsets.symmetric(horizontal: 6),
        holdsButtons: holdsButtons,
        child: row,
      );
    }
    if (holdsButtons) return row;
    return MergeSemantics(
      child: isDisabled
          ? Semantics(button: true, enabled: false, child: row)
          : row,
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon(this.icon, {required this.isDanger, required this.isOff});

  final IconData icon;
  final bool isDanger;
  final bool isOff;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    size: 22,
    color: isOff
        ? context.colors.softInk
        : isDanger
        ? context.colors.error
        : context.colors.ink,
  );
}

/// Says that a row leads somewhere.
class RowArrow extends StatelessWidget {
  const RowArrow({super.key});

  @override
  Widget build(BuildContext context) =>
      Icon(MilegoIcons.chevronRight, size: 20, color: context.colors.softInk);
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.isFlipped = false,
    super.key,
  });

  final IconData icon;

  /// Seen in a mirror: an arrow to the right goes to the left.
  final bool isFlipped;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: color ?? context.colors.surface,
      fixedSize: const Size.square(48),
      shape: const CircleBorder(),
    ),
    icon: Transform.flip(flipX: isFlipped, child: Icon(icon, size: 22)),
  );
}

/// Something is missing: an icon and words, never the colour alone.
class ErrorLine extends StatelessWidget {
  const ErrorLine({required this.child, this.style, super.key});

  final Widget child;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.error;
    final style = (this.style ?? context.text.bodyLarge!).copyWith(
      color: color,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final size = scaler.scale(style.fontSize! + 2);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: (scaler.scale(style.fontSize!) * style.height! - size) / 2,
          ),
          child: Icon(MilegoIcons.circleAlert, size: size, color: color),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: DefaultTextStyle.merge(style: style, child: child),
        ),
      ],
    );
  }
}

/// A screen above the tabs: a round way back, a title, what scrolls, and an
/// action that stays at the bottom.
class MilegoPage extends StatefulWidget {
  const MilegoPage({
    required this.title,
    required this.children,
    this.bottom,
    this.isClosing = false,
    this.margin,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// On each side, when it is not the usual one.
  final double? margin;
  final Widget? bottom;

  /// Shows a cross instead of the arrow.
  final bool isClosing;

  @override
  State<MilegoPage> createState() => _MilegoPageState();
}

class _MilegoPageState extends State<MilegoPage> {
  final _hides = ValueNotifier(false);

  @override
  void dispose() {
    _hides.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final margin = widget.margin ?? pageMargin(context);
    return HidesContent(
      notifier: _hides,
      child: Scaffold(
        appBar: milegoBar(
          context,
          title: widget.title,
          isClosing: widget.isClosing,
        ),
        body: HidesContentListener(
          notifier: _hides,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              margin,
              12,
              margin,
              24 +
                  (widget.bottom == null
                      ? MediaQuery.paddingOf(context).bottom
                      : 0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.children,
            ),
          ),
        ),
        bottomNavigationBar: widget.bottom,
      ),
    );
  }
}

AppBar milegoBar(
  BuildContext context, {
  required String title,
  bool isClosing = false,
}) {
  final canPop = ModalRoute.canPopOf(context) ?? false;
  final back = BackButton(
    style: IconButton.styleFrom(
      backgroundColor: context.colors.surface,
      fixedSize: const Size.square(48),
      shape: const CircleBorder(),
    ),
  );
  return AppBar(
    automaticallyImplyLeading: false,
    leadingWidth: 68,
    leading: !canPop
        ? null
        : Align(
            alignment: AlignmentDirectional.centerEnd,
            child: isClosing
                ? ActionIconTheme(
                    data: ActionIconThemeData(
                      backButtonIconBuilder: (_) => const Icon(MilegoIcons.x),
                    ),
                    child: back,
                  )
                : back,
          ),
    titleSpacing: canPop ? 12 : pageMargin(context),
    title: Text(title),
  );
}

/// Whether something scrolled passes under the action at the bottom.
class HidesContent extends InheritedNotifier<ValueNotifier<bool>> {
  const HidesContent({
    required ValueNotifier<bool> super.notifier,
    required super.child,
    super.key,
  });

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<HidesContent>()
          ?.notifier
          ?.value ??
      false;
}

class HidesContentListener extends StatelessWidget {
  const HidesContentListener({
    required this.notifier,
    required this.child,
    super.key,
  });

  final ValueNotifier<bool> notifier;
  final Widget child;

  void _read(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      notifier.value = metrics.extentAfter > 1;
    }
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) {
          _read(n.metrics, n.depth);
          return false;
        },
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) {
            _read(n.metrics, n.depth);
            return false;
          },
          child: child,
        ),
      );
}

/// The bars of the phone for a screen without an [AppBar].
class PlainBars extends StatelessWidget {
  const PlainBars({required this.child, this.isTopDark, super.key});

  final Widget child;
  final bool? isTopDark;

  @override
  Widget build(BuildContext context) {
    final isDark = context.colors.isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars(isTopDark: isTopDark ?? isDark, isBottomDark: isDark),
      child: child,
    );
  }
}
