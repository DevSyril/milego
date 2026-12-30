import 'dart:async';

import 'package:budget_engine/budget_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The only place where the app reads the clock.
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

/// The current day. Changes at midnight and when the app comes back.
class TodayNotifier extends Notifier<Day> {
  Timer? _midnight;

  @override
  Day build() {
    final lifecycle = AppLifecycleListener(onResume: _refresh);
    ref.onDispose(() {
      lifecycle.dispose();
      _midnight?.cancel();
    });
    return _read();
  }

  void _refresh() => state = _read();

  Day _read() {
    final now = ref.read(clockProvider)();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _midnight?.cancel();
    _midnight = Timer(midnight.difference(now), _refresh);
    return Day(now.year, now.month, now.day);
  }
}
