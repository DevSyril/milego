import 'package:material_ui/material_ui.dart';

import '../core/dock.dart';
import '../core/layout.dart';
import '../core/milego_colors.dart';
import '../core/milego_icons.dart';
import '../core/motion.dart';
import '../core/navigation.dart';
import '../core/theme.dart';
import 'afford/afford_screen.dart';
import 'entry/entry_screen.dart';
import 'envelopes/envelopes_screen.dart';
import 'history/history_screen.dart';
import 'home/home_screen.dart';
import 'project/project_screen.dart';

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
        body: _TabFade(
          key: ValueKey(_tab),
          isStill: !_hasMoved,
          child: switch (_tab) {
            0 => HomeScreen(onProject: () => _show(2)),
            1 => const EnvelopesScreen(),
            2 => const ProjectScreen(),
            _ => const HistoryScreen(),
          },
        ),
        floatingActionButtonLocation: const _DockLocation(),
        floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
        floatingActionButton: Measured(
          height: _dockHeight,
          child: _Dock(asks: _tab == 0),
        ),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: NavigationBar(
            selectedIndex: _tab,
            animationDuration: Motion.of(context, Motion.medium),
            onDestinationSelected: (tab) {
              if (tab != _tab) Touch.select();
              _show(tab);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(MilegoIcons.house),
                label: 'Accueil',
              ),
              NavigationDestination(
                icon: Icon(MilegoIcons.mail),
                label: 'Enveloppes',
              ),
              NavigationDestination(
                icon: Icon(MilegoIcons.flag),
                label: 'Projet',
              ),
              NavigationDestination(
                icon: Icon(MilegoIcons.receiptText),
                label: 'Historique',
              ),
            ],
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

class _Dock extends StatelessWidget {
  const _Dock({required this.asks});

  /// Whether "can I afford it?" is there too.
  final bool asks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: pageMargin(context)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (asks) ...[
              Expanded(
                child: Builder(
                  builder: (button) => FilledButton(
                    style: buttonStyle(
                      c,
                      face: c.question,
                      on: Colors.white,
                      minHeight: 60,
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
              const SizedBox(width: 10),
            ],
            FloatingActionButton(
              tooltip: 'Nouvelle dépense',
              onPressed: () => enterExpense(context),
              child: const Icon(MilegoIcons.plus),
            ),
          ],
        ),
      ),
    );
  }
}
