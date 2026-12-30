import 'dart:io';

import 'package:budget_engine/budget_engine.dart' hide settleChallenge;
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milego/app.dart';
import 'package:milego/core/milego_icons.dart';
import 'package:milego/core/today.dart';
import 'package:milego/data/key_store.dart';
import 'package:milego/data/launcher.dart';
import 'package:milego/data/providers.dart';
import 'package:milego/reminders/reminder_plan.dart';
import 'package:milego/reminders/reminder_scheduler.dart';
import 'package:path_provider/path_provider.dart';

const nb = '\u202F';

/// The permission question of Android would cover the app.
final class _NoReminders implements ReminderScheduler {
  @override
  Future<void> askPermission() async {}

  @override
  Future<void> replaceAll(List<Reminder> reminders) async {}
}

/// A month of outings, more expensive in the last week.
BudgetSnapshot _spring() {
  final fun = Envelope(
    id: 'fun',
    name: 'Loisirs',
    position: 0,
    createdOn: Day(2027, 1, 1),
  );
  final moto = Project(
    id: 'moto',
    name: 'Moto',
    target: 100000,
    plannedMonthly: 30000,
    createdOn: Day(2027, 4, 1),
  );
  var ids = 0;
  Movement m(
    MovementKind kind,
    int amount,
    Day on, {
    Pocket? from,
    Pocket? to,
  }) => Movement(
    id: 'seed${ids++}',
    kind: kind,
    date: on,
    amount: amount,
    from: from,
    to: to,
  );
  const free = Pocket.unallocated;
  return BudgetSnapshot(
    envelopes: [fun],
    projects: [moto],
    settings: BudgetSettings(closedThrough: Day(2027, 3, 31)),
    journal: Journal([
      m(MovementKind.opening, 100000, Day(2027, 3, 1), to: free),
      m(
        MovementKind.allocation,
        43000,
        Day(2027, 3, 1),
        from: free,
        to: fun.pocket,
      ),
      for (final day in [3, 10, 17, 24])
        m(MovementKind.expense, 4000, Day(2027, 3, day), from: fun.pocket),
      m(MovementKind.expense, 7000, Day(2027, 3, 31), from: fun.pocket),
      m(
        MovementKind.transfer,
        50000,
        Day(2027, 4, 1),
        from: free,
        to: moto.pocket,
      ),
    ]),
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('la boucle : conseil, défi, point, achat, fin du projet', (
    tester,
  ) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/loop_test.db');
    await deleteBudgetFiles(file);
    final keys = SecureKeyStore(namespace: 'milego_loop_test');
    final seeded = await launch(file: file, keys: keys) as LaunchReady;
    await seeded.repository.replaceAll(_spring());
    await seeded.close();

    var now = DateTime(2027, 4, 7, 12);

    Future<void> until(Finder finder) async {
      for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expect(finder, findsWidgets);
    }

    Future<void> tap(Finder finder) async {
      await until(finder);
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    Future<void> fill(String label, String text) async {
      final field = find.widgetWithText(TextField, label);
      await until(field);
      await tester.ensureVisible(field);
      await tester.enterText(field, text);
      // The real keyboard slides in without the test being told.
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    }

    Future<void> close() async {
      // Periods are closed behind the screen: let that end first.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> openOn(Day day) async {
      now = DateTime(day.year, day.month, day.day, 12);
      await close();
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          retry: (_, _) => null,
          overrides: [
            clockProvider.overrideWithValue(() => now),
            databaseFileProvider.overrideWith((_) => file),
            keyStoreProvider.overrideWithValue(keys),
            reminderSchedulerProvider.overrideWithValue(_NoReminders()),
          ],
          child: const MilegoApp(),
        ),
      );
      await until(find.text('Argent reçu'));
    }

    // The coach notices the last week, and a challenge starts on Monday.
    await openOn(Day(2027, 4, 7));
    await tap(find.text('Lancer un défi'));
    await tap(find.text("J'accepte"));
    await until(find.textContaining('12 avril'));

    await tap(find.byIcon(MilegoIcons.mail));
    await tap(find.text('Nouvelle réserve'));
    await fill('Nom', 'Fête');
    await fill('Montant à prévoir', '6000');
    await tap(find.text("Choisir l'échéance"));
    await tap(find.byIcon(Icons.edit_outlined));
    await tester.enterText(find.byType(TextField).last, '15/09/2027');
    await tester.pumpAndSettle();
    await tap(find.text('OK'));
    await tap(find.text('Enregistrer'));
    await until(find.text('Fête'));

    // One expense during the week, then its savings go to the project.
    await openOn(Day(2027, 4, 13));
    await tap(find.byTooltip('Nouvelle dépense'));
    await tap(find.widgetWithText(InkWell, '1').last);
    await tap(find.widgetWithText(InkWell, '000').last);
    await tap(find.widgetWithText(FilledButton, 'Loisirs'));

    await openOn(Day(2027, 4, 19));
    await until(find.text('3${nb}750${nb}F économisés'));
    await tap(find.text('Verser 3${nb}750${nb}F au projet'));

    // 1 000 F were forgotten.
    await tap(find.text('Compter'));
    await fill('Argent que tu as vraiment', '75000');
    await tap(find.text('Continuer'));
    await until(find.text('1${nb}000${nb}F de dépenses non notées'));
    await tap(find.text('Confirmer'));

    // 15 250 F in the envelope, 6 000 F free: the project gives the rest.
    await tap(find.text("Je peux me l'offrir ?"));
    await fill('Prix', '25000');
    await tap(find.widgetWithText(ChoiceChip, 'Loisirs'));
    await until(find.textContaining('ton projet recule'));
    await tap(find.text("Enregistrer l'achat"));

    await tap(find.byIcon(MilegoIcons.flag));
    await until(find.text('Cotiser'));
    await tap(find.text('Terminer le projet'));
    await fill('Prix payé', '40000');
    await tap(find.text('Terminer'));
    await until(find.text('Créer un projet'));

    await openOn(Day(2027, 4, 20));
    await close();
    final ready = await launch(file: file, keys: keys) as LaunchReady;
    final s = await ready.repository.load();
    expect(s.journal.balance(const Pocket.envelope('fun')), 0);
    expect(s.journal.balance(const Pocket.project('moto')), 0);
    expect(s.journal.balance(Pocket.unallocated), 10000);
    expect(s.journal.total, 10000);
    expect(s.projects.single.status, ProjectStatus.completed);
    expect(s.challenges.single.state, ChallengeState.settled);
    expect(s.reserves.single.name, 'Fête');
    await ready.close();
    await deleteBudgetFiles(file);
  });
}
