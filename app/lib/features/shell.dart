import 'package:material_ui/material_ui.dart';

import '../core/dock.dart';
import '../core/layout.dart';
import '../core/milego_colors.dart';
import '../core/milego_icons.dart';
import '../core/motion.dart';
import '../core/navigation.dart';
import '../core/theme.dart';
import 'afford/afford_screen.dart';
import 'capsule_bar.dart';
import 'entry/entry_screen.dart';
import 'envelopes/envelopes_screen.dart';
import 'home/home_screen.dart';
import 'project/project_screen.dart';
import 'report/report_screen.dart';

const _tabs = [
  (MilegoIcons.house, 'Accueil'),
  (MilegoIcons.mail, 'Enveloppes'),
  (MilegoIcons.flag, 'Projet'),
  (MilegoIcons.chartNoAxesColumn, 'Bilan'),
];

/// The tabs, with the expense button always at hand.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  bool _hasMoved = false;
  final _dockHeight = ValueNotifier(60.0);

  @override
  void dispose() {
    _dockHeight.dispose();
    super.dispose();
  }

  void _show(int tab) {
    if (tab == _tab) return;
    setState(() {
      _tab = tab;
      _hasMoved = true;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _show(0);
    },
    child: DockScope(
      notifier: _dockHeight,
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            _TabFade(
              key: ValueKey(_tab),
              isStill: !_hasMoved,
              child: switch (_tab) {
                0 => HomeScreen(onProject: () => _show(2)),
                1 => const EnvelopesScreen(),
                2 => const ProjectScreen(),
                _ => const ReportScreen(),
              },
            ),
            BottomFade(isTall: _tab == 0),
          ],
        ),
        floatingActionButtonLocation: const _DockLocation(),
        floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
        floatingActionButton: Measured(
          height: _dockHeight,
          child: _tab == 0
              ? const _Ask()
              : SizedBox(width: MediaQuery.sizeOf(context).width),
        ),
        bottomNavigationBar: Builder(
          builder: (context) => CapsuleBar(
            tabs: _tabs,
            selected: _tab,
            onSelected: (tab) {
              if (tab != _tab) Touch.select();
              _show(tab);
            },
            onAdd: () => enterExpense(context),
          ),
        ),
      ),
    ),
  );
}

/// A tab arrives by fading in. The first one is simply there.
class _TabFade extends StatelessWidget {
  const _TabFade({required this.isStill, required this.child, super.key});

  final bool isStill;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      isStill || Motion.isReduced(context) ? child : _FadeIn(child: child);
}

class _FadeIn extends StatefulWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  State<_FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<_FadeIn> with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, duration: Motion.short)
    ..forward();

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fade.drive(CurveTween(curve: Curves.easeOut)),
    child: widget.child,
  );
}

/// As wide as the screen, [dockGap] above the tabs.
class _DockLocation extends FloatingActionButtonLocation {
  const _DockLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) => Offset(
    0,
    geometry.contentBottom - geometry.floatingActionButtonSize.height - dockGap,
  );
}

/// "Can I afford it?", on the home screen only.
class _Ask extends StatelessWidget {
  const _Ask();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: pageMargin(context)),
        child: Builder(
          builder: (button) => FilledButton(
            style: buttonStyle(
              c,
              face: c.question,
              on: Colors.white,
              radius: Radii.envelope,
            ),
            onPressed: () {
              Touch.select();
              openScreen(
                context,
                const AffordScreen(),
                from: button,
                face: c.question,
              );
            },
            child: const Text(
              "Je peux me l'offrir ?",
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
