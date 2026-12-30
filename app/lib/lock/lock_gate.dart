import 'package:budget_storage/budget_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/mark.dart';
import '../core/milego_colors.dart';
import '../core/motion.dart';
import '../core/theme.dart';
import '../core/today.dart';
import '../data/providers.dart';
import '../features/opening/flood.dart';
import 'authenticator.dart';

const _allowedAway = Duration(minutes: 1);

/// Whether the user was away too long. A clock set back proves nothing.
bool mustLock({required DateTime leftAt, required DateTime now}) =>
    now.isBefore(leftAt) || now.difference(leftAt) >= _allowedAway;

final class LockState {
  const LockState({
    this.isOpen = false,
    this.isAway = false,
    this.isAsking = false,
    this.lastAnswer,
  });

  /// Whether the user proved who they are. Only matters with the lock on.
  final bool isOpen;

  /// Whether the app is behind another one.
  final bool isAway;
  final bool isAsking;
  final AuthResult? lastAnswer;

  LockState copyWith({
    bool? isOpen,
    bool? isAway,
    bool? isAsking,
    AuthResult? lastAnswer,
  }) => LockState(
    isOpen: isOpen ?? this.isOpen,
    isAway: isAway ?? this.isAway,
    isAsking: isAsking ?? this.isAsking,
    lastAnswer: lastAnswer ?? this.lastAnswer,
  );
}

final lockProvider = NotifierProvider<LockNotifier, LockState>(
  LockNotifier.new,
);

class LockNotifier extends Notifier<LockState> {
  DateTime? _leftAt;

  @override
  LockState build() {
    final lifecycle = AppLifecycleListener(onStateChange: _onChange);
    ref.onDispose(lifecycle.dispose);
    return const LockState();
  }

  void _onChange(AppLifecycleState lifecycle) {
    switch (lifecycle) {
      case AppLifecycleState.resumed:
        state = state.copyWith(isAway: false);
        // The window of the phone's own lock also hides the app: its answer
        // decides.
        if (!state.isAsking) _lockIfAwayTooLong();
      case AppLifecycleState.inactive:
        state = state.copyWith(isAway: true);
      case _:
        state = state.copyWith(isAway: true);
        _leftAt ??= ref.read(clockProvider)();
    }
  }

  void _lockIfAwayTooLong() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (leftAt == null) return;
    if (mustLock(leftAt: leftAt, now: ref.read(clockProvider)())) {
      state = state.copyWith(isOpen: false);
    }
  }

  /// Asks the phone who is there. Null when it is already asking.
  Future<AuthResult?> ask() async {
    if (state.isAsking) return null;
    state = state.copyWith(isAsking: true);
    final answer = await ref.read(authenticatorProvider).authenticate();
    if (!ref.mounted) return null;
    if (answer == AuthResult.success || answer == AuthResult.noPhoneLock) {
      _leftAt = null;
      state = state.copyWith(isOpen: true, isAsking: false, lastAnswer: answer);
    } else {
      state = state.copyWith(isAsking: false, lastAnswer: answer);
      if (!state.isAway) _lockIfAwayTooLong();
    }
    return answer;
  }
}

/// Whether something hides the app right now.
final isHiddenProvider = Provider<bool>((ref) {
  final isOn = ref.watch(
    snapshotProvider.select((s) => s.value?.settings.isLocked ?? false),
  );
  final lock = ref.watch(lockProvider);
  return isOn && (!lock.isOpen || lock.isAway);
});

/// Covers the whole app, dialogs included, without closing anything.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with SingleTickerProviderStateMixin {
  static const _fade = Duration(milliseconds: 160);

  /// The clasp opens, then the wall goes away over a budget already there.
  late final _opening = AnimationController(
    vsync: this,
    duration: Motion.short + _fade,
  );
  late final _clasp = Tween(begin: 0.0, end: -10.0).animate(
    CurvedAnimation(
      parent: _opening,
      curve: const Interval(0, .5, curve: Curves.easeOut),
    ),
  );
  late final _opacity = Tween(
    begin: 1.0,
    end: 0.0,
  ).animate(CurvedAnimation(parent: _opening, curve: const Interval(.5, 1)));

  /// The wall as it was last closed, until it is gone.
  LockState? _closed;

  /// Whether the phone was already asked since the app was locked.
  bool _hasAsked = false;

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (!Motion.isReduced(context)) {
      try {
        await _opening.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (mounted) setState(() => _closed = null);
  }

  Future<void> _ask() async {
    _hasAsked = true;
    final answer = await ref.read(lockProvider.notifier).ask();
    if (answer != AuthResult.noPhoneLock || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(repositoryProvider).setLocked(false);
    } on StorageException {
      // It will be tried again at the next launch.
    }
    if (!messenger.mounted) return;
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          "Ton téléphone n'a plus de verrou : Milego s'ouvre sans rien "
          'demander.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHidden = ref.watch(isHiddenProvider);
    final lock = ref.watch(lockProvider);
    if (lock.isOpen) {
      _hasAsked = false;
    } else if (isHidden && !_hasAsked && !lock.isAway) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hasAsked) _ask();
      });
    }
    if (isHidden) {
      _closed = lock.isOpen ? null : lock;
      _opening.value = 0;
    } else if (_closed != null && !_opening.isAnimating) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_opening.isAnimating) _leave();
      });
    }
    final wall = isHidden ? lock : _closed;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: isHidden,
          child: ExcludeFocus(excluding: isHidden, child: widget.child),
        ),
        if (wall != null)
          IgnorePointer(
            ignoring: !isHidden,
            child: ExcludeSemantics(
              excluding: !isHidden,
              child: FadeTransition(
                opacity: _opacity,
                child: _Wall(wall, clasp: _clasp, onOpen: _ask),
              ),
            ),
          ),
      ],
    );
  }
}

/// The same flood as the opening.
class _Wall extends StatelessWidget {
  const _Wall(this.lock, {required this.clasp, required this.onOpen});

  final LockState lock;
  final Animation<double> clasp;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: floodBars,
      child: Material(
        color: MilegoColors.palm,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MilegoMark(size: 96, onFlood: true, claspOffset: clasp),
                  if (!lock.isOpen) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Milego est verrouillé',
                      style: text.headlineSmall?.copyWith(
                        color: MilegoColors.onPalm,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (lock.lastAnswer == AuthResult.unavailable) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Le verrou de ton téléphone ne répond pas. Réessaie '
                        'dans un moment.',
                        style: text.bodyLarge?.copyWith(
                          color: MilegoColors.softOnPalm,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 32),
                    FilledButton(
                      style: floodButtonStyle(),
                      onPressed: lock.isAsking ? null : onOpen,
                      child: const Text('Déverrouiller'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the back button from closing screens behind the wall. Sits above
/// the app: the first to know wins.
class BackGuard extends ConsumerStatefulWidget {
  const BackGuard({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BackGuard> createState() => _BackGuardState();
}

class _BackGuardState extends ConsumerState<BackGuard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async => ref.read(isHiddenProvider);

  @override
  Widget build(BuildContext context) => widget.child;
}
