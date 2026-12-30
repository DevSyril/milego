import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/layout.dart';
import '../../core/mark.dart';
import '../../core/milego_colors.dart';
import '../../core/motion.dart';
import '../../core/navigation.dart';
import '../../core/theme.dart';
import '../afford/answer_panel.dart';
import '../backup/import_screen.dart';
import '../opening/flood.dart';
import 'satchel.dart';

const _pages = [
  (title: "Sache ce que tu peux t'offrir, sans retarder ton projet", text: ''),
  (
    title: "Tape le montant, touche l'enveloppe, c'est noté",
    text: "Tu vois tout de suite ce qu'il te reste par jour.",
  ),
  (
    title: "Avant d'acheter, vois combien de jours ça coûte",
    text: 'Milego compare le prix à tes enveloppes et à ton projet.',
  ),
];

/// What Milego is for, in three images. The budget can start from the first.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({required this.onStart, super.key});

  /// Given the button that was touched.
  final ValueChanged<BuildContext> onStart;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final _intro = AnimationController(
    vsync: this,
    duration: WelcomeTiming.total,
  )..addListener(_feelStrap);

  /// Follows the finger from 0 to 2.
  late final _page = AnimationController(
    vsync: this,
    upperBound: _pages.length - 1,
  );

  /// The clasp of the last page, once that page is still.
  late final _clasp = AnimationController(vsync: this, duration: Motion.long);
  late final _claspMove = CurvedAnimation(parent: _clasp, curve: Motion.become);

  final _markKey = GlobalKey();
  int _current = 0;
  bool _hasStarted = false;
  bool _hasSwiped = false;
  bool _hasFelt = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.isReduced(context)) {
      _hasFelt = true;
      _intro.value = 1;
      _clasp.value = 1;
    } else if (!_hasStarted) {
      _intro.forward().whenCompleteOrCancel(() {
        if (mounted) setState(() {});
      });
    }
    _hasStarted = true;
  }

  @override
  void dispose() {
    _claspMove.dispose();
    _clasp.dispose();
    _page.dispose();
    _intro.dispose();
    super.dispose();
  }

  void _feelStrap() {
    if (_hasFelt ||
        WelcomeTiming.part(_intro.value, WelcomeTiming.strap, 1) < 1) {
      return;
    }
    _hasFelt = true;
    if (TickerMode.valuesOf(context).enabled) Touch.saved();
  }

  Future<void> _goTo(int page) async {
    if (page < 0 || page >= _pages.length) return;
    if (page != _current) {
      Touch.select();
      setState(() {
        _current = page;
        _hasSwiped = true;
      });
    }
    final isReduced = Motion.isReduced(context);
    try {
      await _page
          .animateTo(
            page.toDouble(),
            duration: isReduced ? Motion.fade : Motion.long,
            curve: isReduced ? Curves.linear : Motion.arrive,
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || _current != page) return;
    if (page == _pages.length - 1) await _clasp.forward();
  }

  void _drag(DragUpdateDetails d) =>
      _page.value -= d.primaryDelta! / MediaQuery.sizeOf(context).width;

  void _release(DragEndDetails d) {
    final speed = d.primaryVelocity ?? 0;
    final next = speed.abs() > 300
        ? (speed < 0 ? _page.value.ceil() : _page.value.floor())
        : _page.value.round();
    // Never two pages at once.
    _goTo(next.clamp(_current - 1, _current + 1));
  }

  Animation<double> _after(int ms, int duration) => _intro.drive(
    Animatable.fromCallback(
      (t) => WelcomeTiming.part(t, ms, duration, Motion.arrive),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final margin = pageMargin(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: floodBars,
      child: Scaffold(
        backgroundColor: MilegoColors.palm,
        body: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onHorizontalDragUpdate: _drag,
              onHorizontalDragEnd: _release,
              onHorizontalDragCancel: () => _goTo(_current),
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                onScrollLeft: _current < _pages.length - 1
                    ? () => _goTo(_current + 1)
                    : null,
                onScrollRight: _current > 0 ? () => _goTo(_current - 1) : null,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _content(margin)),
                      _actions(margin),
                    ],
                  ),
                ),
              ),
            ),
            if (!_intro.isCompleted)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _FlyingMark(_intro, () {
                      final box = _markKey.currentContext?.findRenderObject();
                      return box is RenderBox && box.hasSize
                          ? box.localToGlobal(Offset.zero) & box.size
                          : null;
                    }),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _content(double margin) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(margin, 16, margin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeTransition(
                opacity: _after(260, 160),
                child: LimitedTextScale(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        key: _markKey,
                        dimension: Logotype.markSize,
                        child: _intro.isCompleted
                            ? const MilegoMark(
                                size: Logotype.markSize,
                                onFlood: true,
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Milego',
                        style: context.moreText.logo.copyWith(
                          color: MilegoColors.onPalm,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Stack(
                children: [
                  for (final (i, page) in _pages.indexed)
                    ExcludeSemantics(
                      excluding: i != _current,
                      child: _Slide(
                        _page,
                        index: i,
                        child: Semantics(
                          container: true,
                          liveRegion: _hasSwiped && i == _current,
                          child: _PageText(
                            title: page.title,
                            text: page.text,
                            arrivals: i > 0
                                ? null
                                : [
                                    for (final ms in [160, 220, 280])
                                      _after(ms, 260),
                                  ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      SliverFillRemaining(
        hasScrollBody: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 180),
          child: Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) =>
                      _scene(constraints.biggest, margin),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  /// Room for "Exemple" below the last two images.
  static const _caption = 34.0;

  Widget _scene(Size size, double margin) {
    final side = min(
      250.0,
      min(size.width - 2 * margin, size.height - _caption),
    );
    final envelope = Rect.fromLTWH(
      (size.width - side) / 2,
      (size.height - _caption - side) / 2,
      side,
      side,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: SatchelPainter(
                intro: _intro,
                page: _page,
                isReduced: Motion.isReduced(context),
                envelopeBox: envelope,
              ),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: envelope,
          child: _Appearing(
            _page,
            at: 1,
            isRead: _current == 1,
            child: FittedBox(
              child: SizedBox.square(
                dimension: 250,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 122, 16, 16),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.2,
                    child: const _ExampleText(),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: envelope.bottom,
          height: _caption,
          child: _Appearing(
            _page,
            at: 1,
            isRead: _current == 1,
            child: const _Caption(),
          ),
        ),
        Positioned.fill(
          child: _Appearing(
            _page,
            at: 2,
            rise: 48,
            isRead: _current == 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: min(size.width - 2 * margin, 380),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ExamplePanel(_claspMove),
                      const SizedBox(height: _caption, child: _Caption()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actions(double margin) => AnimatedBuilder(
    animation: _intro,
    builder: (_, child) => IgnorePointer(
      ignoring:
          WelcomeTiming.part(_intro.value, WelcomeTiming.button - 1, 1) == 0,
      child: child,
    ),
    child: FadeTransition(
      opacity: _after(WelcomeTiming.button - 1, 200),
      child: Padding(
        padding: EdgeInsets.fromLTRB(margin, 12, margin, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _Dots(_page)),
            const SizedBox(height: 18),
            Builder(
              builder: (button) => FilledButton(
                style: floodButtonStyle(),
                onPressed: () => widget.onStart(button),
                child: const Text(
                  'Créer mon budget',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: MilegoColors.onPalm),
              onPressed: () => openScreen(context, const ImportScreen()),
              child: const Text(
                "J'ai déjà une sauvegarde",
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The title and the text of a page.
class _PageText extends StatelessWidget {
  const _PageText({
    required this.title,
    required this.text,
    required this.arrivals,
  });

  final String title;
  final String text;

  /// For each line of the title, when it comes line by line.
  final List<Animation<double>>? arrivals;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final large = context.text.headlineLarge!;
      final style = large.copyWith(
        color: MilegoColors.onPalm,
        // Three lines on a narrow phone too.
        fontSize: large.fontSize! * min(1, width / 356),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.25,
            child: Builder(
              builder: (context) => Semantics(
                header: true,
                label: title,
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, line) in _lines(
                      context,
                      title,
                      style,
                      width,
                    ).indexed)
                      _Line(line, style, arrivals?[min(i, 2)]),
                  ],
                ),
              ),
            ),
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              text,
              style: context.text.bodyLarge!.copyWith(
                color: MilegoColors.softOnPalm,
              ),
            ),
          ],
        ],
      );
    },
  );

  static List<String> _lines(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    final lines = <String>[];
    var start = 0;
    while (start < text.length) {
      final line = painter.getLineBoundary(TextPosition(offset: start));
      lines.add(text.substring(line.start, line.end).trim());
      start = max(line.end, start + 1);
    }
    painter.dispose();
    return lines;
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line, this.style, this.arrival);

  final String line;
  final TextStyle style;
  final Animation<double>? arrival;

  @override
  Widget build(BuildContext context) {
    final text = Text(line, style: style, maxLines: 1, softWrap: false);
    final arrival = this.arrival;
    if (arrival == null) return text;
    return FadeTransition(
      opacity: arrival,
      child: AnimatedBuilder(
        animation: arrival,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, 12 * (1 - arrival.value)),
          child: child,
        ),
        child: text,
      ),
    );
  }
}

/// Moves a page with the finger, or fades it when movements are reduced.
class _Slide extends StatelessWidget {
  const _Slide(this.page, {required this.index, required this.child});

  final Animation<double> page;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = Motion.isReduced(context)
        ? 0.0
        : MediaQuery.sizeOf(context).width;
    return AnimatedBuilder(
      animation: page,
      builder: (_, child) {
        final away = index - page.value;
        return Transform.translate(
          offset: Offset(away * width, 0),
          child: Opacity(
            opacity: (1 - 1.6 * away.abs()).clamp(0, 1),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Shows part of an image near its page.
class _Appearing extends StatelessWidget {
  const _Appearing(
    this.page, {
    required this.at,
    required this.isRead,
    required this.child,
    this.rise = 0,
  });

  final Animation<double> page;
  final int at;
  final double rise;
  final bool isRead;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final height = Motion.isReduced(context) ? 0.0 : rise;
    return IgnorePointer(
      child: ExcludeSemantics(
        excluding: !isRead,
        child: AnimatedBuilder(
          animation: page,
          builder: (_, child) {
            final away = (page.value - at).abs().clamp(0.0, 1.0);
            return Transform.translate(
              offset: Offset(0, height * away),
              child: Opacity(
                opacity: (1 - 2.2 * away).clamp(0, 1),
                child: child,
              ),
            );
          },
          child: child,
        ),
      ),
    );
  }
}

class _ExampleText extends StatelessWidget {
  const _ExampleText();

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.topLeft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alimentation',
          style: context.text.titleMedium!.copyWith(
            color: MilegoColors.light.softInk,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '1\u202F300\u202FF/jour',
          style: context.text.headlineMedium!.copyWith(
            color: MilegoColors.light.ink,
          ),
        ),
      ],
    ),
  );
}

class _ExamplePanel extends StatelessWidget {
  const _ExamplePanel(this.clasp);

  final Animation<double> clasp;

  @override
  Widget build(BuildContext context) => Theme(
    // The green flood is the same in both themes: so is its example.
    data: buildTheme(Brightness.light),
    child: Builder(
      builder: (context) => Panel(
        color: context.colors.mango,
        radius: Radii.panel,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ton projet recule de\u00A012\u00A0jours',
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: 14),
            DelayFrieze(
              before: '14 mai',
              after: '26 mai',
              days: 12,
              clasp: clasp,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomCenter,
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Text(
        'Exemple',
        style: context.text.bodyMedium!.copyWith(
          color: MilegoColors.softOnPalm,
        ),
      ),
    ),
  );
}

/// Where we are among the pages.
class _Dots extends StatelessWidget {
  const _Dots(this.page);

  final Animation<double> page;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(50, 7), painter: _DotsPainter(page));
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.page) : super(repaint: page);

  final Animation<double> page;

  @override
  void paint(Canvas canvas, Size size) {
    var x = 0.0;
    for (var i = 0; i < _pages.length; i++) {
      final near = (1 - (page.value - i).abs()).clamp(0.0, 1.0);
      final width = 7 + 15 * near;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, width, size.height),
          Radius.circular(size.height / 2),
        ),
        Paint()..color = Colors.white.withValues(alpha: .4 + .6 * near),
      );
      x += width + 7;
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.page != page;
}

/// The mark of the opening screen going to the header.
class _FlyingMark extends CustomPainter {
  _FlyingMark(this.intro, this.target) : super(repaint: intro);

  final Animation<double> intro;
  final Rect? Function() target;

  @override
  void paint(Canvas canvas, Size size) {
    final from = markBoxAt(size.center(Offset.zero), splashMarkSize);
    final t = WelcomeTiming.part(intro.value, 0, 420, Motion.become);
    paintMark(
      canvas,
      Rect.lerp(from, target() ?? from, t)!,
      letter: MilegoColors.onPalm,
      clasp: MilegoColors.claspOnPalm,
    );
  }

  @override
  bool shouldRepaint(_FlyingMark old) => true;
}
