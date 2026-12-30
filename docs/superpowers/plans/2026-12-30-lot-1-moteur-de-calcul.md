# Lot 1 : moteur de calcul — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Un module Dart pur qui calcule tous les montants, dates et conseils de la V1 à partir d'un journal de mouvements.

**Architecture:** Un journal immuable de mouvements est la seule source de vérité ; les soldes en sont dérivés. Les calculs sont des fonctions pures qui reçoivent le journal et la date du jour. Les opérations renvoient de nouveaux mouvements, que l'appelant ajoute au journal.

**Tech Stack:** Dart ≥ 3.6, `package:test`, `package:lints`. Aucune dépendance d'exécution.

**Spec:** `docs/PRD.md`, sections 5 et 9.3 à 9.9.

## Global Constraints

- Montants : `int` en francs CFA. Aucun `double` dans `lib/`.
- Aucune dépendance à Flutter, aucun accès réseau, aucun appel à `DateTime.now()` dans `lib/` : la date du jour est toujours un paramètre.
- Règle d'or : `Solde total = À répartir + Σ enveloppes + Σ réserves + projet`.
- Le moteur renvoie des données, jamais de texte destiné à l'utilisateur.
- Identifiants de code en anglais, messages de commit en anglais.
- Les commandes `dart` se lancent depuis `packages/budget_engine`.

## Décisions prises dans ce plan

Le PRD ne tranche pas ces points. **Les deux premiers modifient sa section 9.6 et sont à valider.**

1. **Rythme sur 3 mois calendaires, et non 90 jours.** Avec un versement le 1er de chaque mois, les 90 jours finissant le 30 septembre ne contiennent que deux versements. Le rythme perdrait un tiers, puis remonterait le lendemain. Trois mois calendaires en contiennent toujours trois. Pour un versement le dernier jour du mois, un écart d'un jour reste possible en fin de mois.
2. **Prévision conservée entre 30 et 34 jours sans cotisation.** Sinon, le rythme mesuré serait nul dès le 30e jour et le délai de 35 jours ne servirait à rien. Les versements du jour de création sont un montant de départ : ils comptent dans le solde, pas dans le rythme.
3. La semaine va du lundi au dimanche.
4. Si le mois est trop court pour le jour de début choisi, il commence à son dernier jour.
5. Le conseil « Reste probable » vise les enveloppes mensuelles non essentielles. Sur une semaine, « 5 jours avant la fin » tomberait dès le mercredi.
6. Un défi accepté un lundi commence le jour même, sinon le lundi suivant.

## Review Focus

1. **La part d'une réserve est déjà versée ce mois-ci** et un second revenu arrive : rien de plus n'est demandé (tâche 4).
2. **L'appli n'est pas ouverte pendant deux mois** : chaque fin de période est traitée une seule fois, dans l'ordre (tâche 7).
3. **L'économie d'un défi dépasse le solde de l'enveloppe** : le versement est limité au solde (tâche 8).
4. **Une ancienne dépense est modifiée ou supprimée** : tous les soldes sont recalculés (tâche 2).
5. **L'enveloppe est déjà négative** quand on demande « Je peux me l'offrir ? » : elle compte pour zéro (tâche 6).

## Fichiers

Dans `packages/budget_engine/`, chaque fichier `lib/src/x.dart` a son test `test/x_test.dart`.

| Fichier | Responsabilité |
|---|---|
| `lib/budget_engine.dart` | Exporte l'API publique |
| `lib/src/day.dart` | Date sans heure, périodes |
| `lib/src/journal.dart` | Poches, mouvements, soldes |
| `lib/src/models.dart` | Enveloppe, réserve, projet |
| `lib/src/reserves.dart` | Part mensuelle |
| `lib/src/allocation.dart` | Répartition d'un revenu |
| `lib/src/project_forecast.dart` | Rythme, date d'arrivée, retard |
| `lib/src/affordability.dart` | « Je peux me l'offrir ? » |
| `lib/src/operations.dart` | Mouvements créés par chaque action |
| `lib/src/coach.dart` | Règles et choix du conseil |
| `lib/src/challenge.dart` | Défi de la semaine |

---

### Task 1: Module et dates

**Files:**
- Delete: `src/`, `build.gradle.kts`, `settings.gradle.kts`, `gradlew`, `gradlew.bat`, `gradle/`, `local.properties` (squelette Java généré, sans code du projet)
- Modify: `.gitignore`
- Create: `packages/budget_engine/pubspec.yaml`, `analysis_options.yaml`, `lib/budget_engine.dart`, `lib/src/day.dart`
- Test: `packages/budget_engine/test/day_test.dart`

**Interfaces:**
- Produces:

```dart
final class Day implements Comparable<Day> {   // égalité par valeur
  Day(int year, int month, int day);           // ArgumentError si la date n'existe pas
  int get year; int get month; int get day;
  int get weekday;                             // 1 = lundi
  bool get isLastOfMonth;
  Day addDays(int n);
  Day addMonths(int n);                        // limité au dernier jour du mois
  int daysSince(Day other);
  bool operator <(Day o); bool operator <=(Day o);
  bool operator >(Day o); bool operator >=(Day o);
}
final class Period {                           // bornes incluses, égalité par valeur
  const Period(this.start, this.end);
  final Day start; final Day end;
  int get length;
  bool contains(Day d);
  int daysElapsed(Day today);                  // aujourd'hui inclus
  int daysLeft(Day today);                     // aujourd'hui inclus
}
Period budgetMonthOf(Day d, int startDay);     // startDay de 1 à 31
Period weekOf(Day d);
int budgetMonthsUntil(Day today, Day due, int startDay); // bornes incluses, minimum 1
```

- [ ] **Step 1: Vérifier l'outil.** Run: `dart --version`. Expected: version ≥ 3.6. Sinon, installer Flutter, qui fournit Dart, avant de continuer.
- [ ] **Step 2: Nettoyer le dépôt.** Supprimer les fichiers listés avec `git rm -r --cached`, puis du disque. Ajouter à `.gitignore` : `local.properties`, `.dart_tool/`, `.idea/`. Retirer `.idea/` de l'index sans l'effacer du disque.
- [ ] **Step 3: Créer le module.** `pubspec.yaml` : `name: budget_engine`, `publish_to: none`, `environment: sdk: ^3.6.0`. Puis `dart pub add dev:test dev:lints`. `analysis_options.yaml` inclut `package:lints/recommended.yaml`.
- [ ] **Step 4: Écrire les tests**

```dart
test('mois budgétaire commençant le 25', () {
  expect(budgetMonthOf(Day(2026, 12, 30), 25),
      Period(Day(2026, 12, 25), Day(2027, 1, 24)));
});
test('jour de début absent du mois', () {
  expect(budgetMonthOf(Day(2027, 2, 10), 31),
      Period(Day(2027, 1, 31), Day(2027, 2, 27)));
});
test('semaine du lundi au dimanche', () {
  expect(weekOf(Day(2027, 4, 8)), Period(Day(2027, 4, 5), Day(2027, 4, 11)));
});
test('jours restants, aujourd\'hui inclus', () {
  expect(budgetMonthOf(Day(2027, 4, 22), 1).daysLeft(Day(2027, 4, 22)), 9);
});
test('mois jusqu\'à l\'échéance', () {
  expect(budgetMonthsUntil(Day(2027, 1, 10), Day(2027, 6, 15), 1), 6);
  expect(budgetMonthsUntil(Day(2027, 7, 1), Day(2027, 6, 15), 1), 1);
});
test('ajout de mois limité au dernier jour', () {
  expect(Day(2027, 1, 31).addMonths(1), Day(2027, 2, 28));
});
test('date inexistante refusée', () {
  expect(() => Day(2027, 2, 30), throwsArgumentError);
});
```

- [ ] **Step 5:** Run: `dart test test/day_test.dart`. Expected: FAIL, `Day` non défini.
- [ ] **Step 6: Implémenter `day.dart`.** S'appuyer sur `DateTime.utc` pour éviter les changements d'heure.
- [ ] **Step 7:** Run: `dart test && dart analyze`. Expected: tout passe, `No issues found!`
- [ ] **Step 8: Commit** `feat(engine): add calendar days and budget periods`, avec `docs/` et le nettoyage.

---

### Task 2: Journal et soldes

**Files:** Create: `lib/src/journal.dart` ; Test: `test/journal_test.dart`

**Interfaces:**
- Consumes: `Day`, `Period`
- Produces:

```dart
enum PocketKind { unallocated, envelope, reserve, project }
final class Pocket {                            // égalité par valeur
  static const unallocated = Pocket._(PocketKind.unallocated, '');
  const Pocket.envelope(String id); const Pocket.reserve(String id);
  const Pocket.project(String id);
  final PocketKind kind; final String id;
}
enum MovementKind { opening, income, expense, transfer, adjustment }
final class Movement {
  // ArgumentError si amount <= 0, si from et to sont nuls, ou si from == to
  Movement({required String id, required MovementKind kind, required Day date,
    required int amount, Pocket? from, Pocket? to, String? note});
}
final class Journal {
  Journal(Iterable<Movement> movements);        // ArgumentError si un id est en double
  List<Movement> get movements;                 // non modifiable
  Journal adding(Iterable<Movement> m);
  Journal replacing(Movement m);                // même id
  Journal removing(String id);
  int get total;                                // entrées moins sorties
  int balance(Pocket p, {Day? asOf});           // asOf inclus
  int spent(Pocket p, Period period);           // dépenses seulement
  int expenseCount(Pocket p, Period period);
  int funded(Pocket p, Period period, {bool anySource = false});
}
```

`from == null` : l'argent entre dans le budget. `to == null` : il en sort.
`funded` = transferts reçus de `unallocated` (de toute poche si `anySource`), moins transferts rendus à `unallocated`.

- [ ] **Step 1: Écrire les tests**

```dart
final food = Pocket.envelope('food');
final fun = Pocket.envelope('fun');
final april = Period(Day(2027, 4, 1), Day(2027, 4, 30));
Movement mv(String id, MovementKind k, int amount, {Pocket? from, Pocket? to, Day? on}) =>
    Movement(id: id, kind: k, date: on ?? Day(2027, 4, 1), amount: amount, from: from, to: to);

final journal = Journal([
  mv('o', MovementKind.opening, 50000, to: Pocket.unallocated),
  mv('t', MovementKind.transfer, 30000, from: Pocket.unallocated, to: food),
  mv('e', MovementKind.expense, 4000, from: food, on: Day(2027, 4, 5)),
]);

test('soldes dérivés', () {
  expect(journal.total, 46000);
  expect(journal.balance(Pocket.unallocated), 20000);
  expect(journal.balance(food), 26000);
  expect(journal.balance(food, asOf: Day(2027, 4, 4)), 30000);
});
test('modifier ou supprimer une ancienne dépense recalcule tout', () {
  final edited = journal.replacing(
      mv('e', MovementKind.expense, 1000, from: food, on: Day(2027, 4, 5)));
  expect(edited.balance(food), 29000);
  expect(edited.total, 49000);
  expect(journal.removing('e').balance(food), 30000);
});
test('un ajustement n\'est pas une dépense', () {
  final j = journal.adding([mv('a', MovementKind.adjustment, 500, from: food)]);
  expect(j.spent(food, april), 4000);
  expect(j.expenseCount(food, april), 1);
});
test('versements reçus', () {
  final j = journal.adding([
    mv('c', MovementKind.transfer, 2000, from: fun, to: food),
    mv('r', MovementKind.transfer, 5000, from: food, to: Pocket.unallocated),
  ]);
  expect(j.funded(food, april), 25000);
  expect(j.funded(food, april, anySource: true), 27000);
});
test('mouvements invalides refusés', () {
  expect(() => mv('x', MovementKind.expense, 0, from: food), throwsArgumentError);
  expect(() => mv('x', MovementKind.transfer, 1, from: food, to: food), throwsArgumentError);
  expect(() => journal.adding([mv('e', MovementKind.expense, 1, from: food)]), throwsArgumentError);
});
```

- [ ] **Step 2:** Run: `dart test test/journal_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter `journal.dart`.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): derive balances from a movement journal`

---

### Task 3: Modèles et rythme conseillé

**Files:** Create: `lib/src/models.dart` ; Test: `test/models_test.dart`

**Interfaces:**
- Produces:

```dart
sealed class Funding {}                         // règle de répartition
final class NoFunding extends Funding {}
final class FixedFunding extends Funding { FixedFunding(int amount); }
final class PercentFunding extends Funding { PercentFunding(int percent); } // 1 à 100

enum EnvelopePeriod { month, week }
enum EnvelopeType { daily, singlePayment }
enum Leftover { carryOver, toProject, toUnallocated }
final class Envelope {
  Envelope({required String id, required String name, required int position,
    required Day createdOn, bool essential = false,
    EnvelopePeriod period = EnvelopePeriod.month,
    EnvelopeType type = EnvelopeType.daily,
    Leftover leftover = Leftover.carryOver, Funding? funding}); // null → NoFunding
  Pocket get pocket;
  Period periodOf(Day d, int startDay);
}
enum Repeat { none, quarterly, yearly }
final class Reserve {
  Reserve({required String id, required String name, required int target,
    required Day due, Repeat repeat = Repeat.none});
  Pocket get pocket;
  Reserve? next();                              // échéance suivante, null si none
}
enum ProjectStatus { active, paused, completed, archived }
final class Milestone { Milestone(String name, int amount); }
final class Project {                           // ArgumentError au-delà de 5 paliers
  Project({required String id, required String name, required int target,
    required int plannedMonthly, required Day createdOn,
    ProjectStatus status = ProjectStatus.active,
    List<Milestone> milestones = const [], Funding? funding});
  Pocket get pocket;
}
int? dailyPace(Envelope e, int balance, Day today, int startDay);
```

`dailyPace` renvoie `null` pour un paiement unique et `0` pour un solde négatif.

- [ ] **Step 1: Écrire les tests**

```dart
Envelope env({EnvelopeType type = EnvelopeType.daily}) => Envelope(
    id: 'food', name: 'Alimentation', position: 0, createdOn: Day(2027, 1, 1), type: type);

test('12 000 F pour 9 jours donnent 1 300 F par jour', () {
  expect(dailyPace(env(), 12000, Day(2027, 4, 22), 1), 1300);
});
test('solde négatif et paiement unique', () {
  expect(dailyPace(env(), -500, Day(2027, 4, 22), 1), 0);
  expect(dailyPace(env(type: EnvelopeType.singlePayment), 12000, Day(2027, 4, 22), 1), isNull);
});
test('réserve trimestrielle reconduite', () {
  final r = Reserve(id: 'r', name: 'Assurance', target: 30000,
      due: Day(2027, 1, 31), repeat: Repeat.quarterly);
  expect(r.next()!.due, Day(2027, 4, 30));
});
test('valeurs invalides refusées', () {
  expect(() => PercentFunding(101), throwsArgumentError);
  expect(() => FixedFunding(-1), throwsArgumentError);
});
```

- [ ] **Step 2:** Run: `dart test test/models_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter `models.dart`.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): add envelope, reserve and project models`

---

### Task 4: Réserves et répartition d'un revenu

**Files:** Create: `lib/src/reserves.dart`, `lib/src/allocation.dart` ; Test: `test/reserves_test.dart`, `test/allocation_test.dart`

**Interfaces:**
- Consumes: `Journal.funded`, `budgetMonthsUntil`, modèles
- Produces:

```dart
int reserveMonthlyShare(Reserve r, Journal j, Day today, int startDay);
int reserveDue(Reserve r, Journal j, Day today, int startDay); // reste à verser ce mois-ci

final class AllocationProposal {
  final Map<Pocket, int> amounts;               // montants > 0 seulement
  final int unallocatedAfter;                   // solde de « À répartir » après confirmation
}
AllocationProposal proposeAllocation({required int income, required Journal journal,
  required List<Envelope> envelopes, required List<Reserve> reserves,
  Project? project, required Day today, required int startDay});
```

**Calcul de la part.** Partir du solde de la veille du mois budgétaire, sinon la part diminue à chaque versement et l'appli en redemande :
`part = plafond((cible − solde au début du mois) ÷ mois restants)`, minimum 0 ;
`reste = part − funded(mois, anySource: true)`, minimum 0.

**Ordre de la répartition.** `disponible = income + min(0, solde À répartir)`, minimum 0. Ensuite : réserves par échéance, montants fixes (enveloppes essentielles, puis autres, par `position`, puis projet) moins `funded` du mois, puis pourcentages du reste, arrondis au franc inférieur. Un projet non actif ne reçoit rien. `ArgumentError` si les pourcentages dépassent 100.

- [ ] **Step 1: Écrire les tests des réserves.** Réserve `r` : cible 90 000, échéance 15 juin 2027, mois commençant le 1er.

```dart
test('90 000 F sur 6 mois donnent 15 000 F', () {
  expect(reserveMonthlyShare(r, Journal([]), Day(2027, 1, 10), 1), 15000);
});
test('part déjà versée : rien de plus ce mois-ci', () {
  final j = funding(15000, on: Day(2027, 1, 10)); // ouverture 100 000 puis transfert vers r
  expect(reserveMonthlyShare(r, j, Day(2027, 1, 20), 1), 15000);
  expect(reserveDue(r, j, Day(2027, 1, 20), 1), 0);
});
test('part manquée redistribuée', () {
  expect(reserveMonthlyShare(r, Journal([]), Day(2027, 2, 10), 1), 18000);
});
test('arrondi au franc supérieur', () {
  // même échéance, cible 100 000
  expect(reserveMonthlyShare(r100, Journal([]), Day(2027, 1, 10), 1), 16667);
});
```

- [ ] **Step 2: Écrire les tests de répartition**, un `test` par ligne, avec les valeurs exactes :

| Test | Données | Attendu |
|---|---|---|
| exemple du PRD | revenu 150 000 ; réserve due 15 000 ; loyer fixe 40 000 ; alimentation 50 % ; projet 20 % | 15 000, 40 000, 47 500, 19 000 ; `unallocatedAfter` 28 500 |
| échéance la plus proche d'abord | revenu 20 000 ; A due 15 000 en mars, B due 15 000 en février | B 15 000, A 5 000 |
| essentielles d'abord | revenu 50 000 ; loisirs fixe 20 000 (position 0), loyer essentiel fixe 40 000 (position 1) | loyer 40 000, loisirs 10 000 |
| arrondi | revenu 1 001 ; deux enveloppes à 33 % | 330 et 330 ; `unallocatedAfter` 341 |
| À répartir négatif | solde −3 000 ; revenu 10 000 ; une enveloppe à 50 % | 3 500 ; `unallocatedAfter` 3 500 |
| second revenu du mois | loyer fixe 40 000 déjà versé ; revenu 30 000 | aucun montant pour le loyer |
| pourcentages à 101 % | 60 % et 41 % | `throwsArgumentError` |
| projet en pause | projet à 20 %, statut `paused` | aucun montant pour le projet |

- [ ] **Step 3:** Run: `dart test test/reserves_test.dart test/allocation_test.dart`. Expected: FAIL.
- [ ] **Step 4: Implémenter `reserves.dart`, puis `allocation.dart`.**
- [ ] **Step 5:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 6: Commit** `feat(engine): propose income allocation`

---

### Task 5: Rythme et date d'arrivée du projet

**Files:** Create: `lib/src/project_forecast.dart` ; Modify: `docs/PRD.md` (section 9.6) ; Test: `test/project_forecast_test.dart`

**Interfaces:**
- Consumes: `Journal`, `Project`, `Day.addMonths`, `Day.isLastOfMonth`
- Produces:

```dart
final class Rate { final int amount; final int days; }   // fraction exacte
enum ForecastStatus { onTrack, stalled, reached, inactive }
final class ProjectForecast {
  final ForecastStatus status;
  final int remaining;                          // minimum 0
  final Rate? rate;                             // null si stalled ou inactive
  final Day? arrival;                           // null si stalled ou inactive
  int? daysLost(int withdrawal);                // null sans rythme
  int? daysGained(int contribution);            // null sans rythme
}
ProjectForecast forecastProject(Project p, Journal j, Day today);
```

**Algorithme**
1. `inactive` si le projet n'est pas actif.
2. `âge = today − createdOn`. Dernier versement : dernier mouvement entrant dans le projet, ou `createdOn` à défaut. `stalled` si l'âge et le temps depuis ce versement atteignent tous deux 35 jours.
3. Début = le plus tardif entre `createdOn` et `today − 3 mois`. Si `today` est le dernier jour de son mois, prendre le dernier jour du mois d'arrivée.
4. Si l'âge est d'au moins 30 jours et que des mouvements entrent dans le projet après le début : `Rate(somme, today − début)`. Sinon : `Rate(plannedMonthly, 30)`, ou `stalled` si `plannedMonthly` vaut 0.
5. `arrival = today + plafond(remaining × days ÷ amount)`. `reached` si `remaining` vaut 0, avec `arrival = today`.
6. `daysLost` et `daysGained` : écart entre les deux dates, à rythme constant. `daysGained` ne compte pas au-delà du montant restant.

- [ ] **Step 1: Écrire les tests.** Projet créé le 1er janvier 2027, cible 210 000, prévu 30 000 par mois ; versements de 30 000 les 15 janvier, 15 février et 15 mars.

```dart
test('exemple du PRD : 120 jours, puis 132 après un retrait', () {
  final f = forecastProject(p, j, Day(2027, 4, 1));
  expect(f.arrival, Day(2027, 7, 30));
  expect(f.daysLost(12000), 12);
  final after = j.adding([withdrawal(12000, on: Day(2027, 4, 1))]);
  expect(forecastProject(p, after, Day(2027, 4, 1)).arrival, Day(2027, 8, 11));
});
```

Puis un `test` par ligne :

| Test | Données | Attendu |
|---|---|---|
| moins de 30 jours | créé le 1er janvier, aucun versement, au 10 janvier | `Rate(30000, 30)`, arrivée à +210 jours |
| 30 à 34 jours sans versement | même projet, au 4 février (34 jours) | `onTrack`, `Rate(30000, 30)` |
| 35 jours sans versement | même projet, au 5 février | `stalled`, `arrival` et `daysLost(1000)` nuls |
| rythme stable en fin de mois | cible 1 000 000, 30 000 le 1er de chaque mois de février à octobre | le 30 septembre et le 1er octobre : `Rate(90000, 92)` |
| montant de départ | 50 000 versés le 1er janvier, au 10 janvier | `remaining` 160 000, `Rate(30000, 30)` |
| cotisation prévue nulle | `plannedMonthly: 0`, au 10 janvier | `stalled` |
| objectif atteint | 210 000 versés | `reached`, `arrival` = aujourd'hui |
| en pause | statut `paused` | `inactive` |

- [ ] **Step 2:** Run: `dart test test/project_forecast_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter `project_forecast.dart`.** Calculs entiers seulement.
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Aligner la section 9.6 du PRD** sur les décisions 1 et 2 de ce plan.
- [ ] **Step 6: Commit** `feat(engine): forecast project arrival date`

---

### Task 6: « Je peux me l'offrir ? »

**Files:** Create: `lib/src/affordability.dart` ; Test: `test/affordability_test.dart`

**Interfaces:**
- Consumes: `Journal.balance`, `dailyPace`, `ProjectForecast.daysLost`
- Produces:

```dart
enum Verdict { yes, yesWithTradeoff, delaysProject, notNow }
final class Affordability {
  final Verdict verdict;
  final int fromEnvelope, fromUnallocated, fromProject, missing;
  final int envelopeAfter;
  final int? paceAfter;                         // null pour un paiement unique
  final int? projectDelayDays;                  // null si le projet n'est pas touché ou sans rythme
}
Affordability checkAffordability({required int price, required Envelope envelope,
  required Journal journal, Project? project, required Day today, required int startDay});
```

Chaque poche négative compte pour zéro. Les réserves ne sont jamais lues.

- [ ] **Step 1: Écrire les tests**, un par ligne, avec le projet et la date (1er avril 2027) de la tâche 5 (solde 90 000) :

| Prix | Enveloppe | À répartir | Attendu |
|---|---|---|---|
| 5 000 | 29 000 | 0 | `yes`, `envelopeAfter` 24 000, `paceAfter` 800 |
| 8 000 | 5 000 | 3 000 | `yesWithTradeoff`, `fromUnallocated` 3 000 |
| 20 000 | 5 000 | 3 000 | `delaysProject`, `fromProject` 12 000, `projectDelayDays` 12 |
| 100 000 | 5 000 | 3 000 | `notNow`, `missing` 2 000 |
| 4 000 | −2 000 | 5 000 | `yesWithTradeoff`, `fromEnvelope` 0, `fromUnallocated` 4 000 |
| 4 000 | 1 000 | −500 | `delaysProject`, `fromProject` 3 000 |
| 100 000, avec une réserve de 50 000 | 5 000 | 3 000 | `notNow`, `missing` 2 000 |
| 9 000, sans projet | 5 000 | 3 000 | `notNow`, `missing` 1 000 |

- [ ] **Step 2:** Run: `dart test test/affordability_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter `affordability.dart`.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): answer whether a purchase is affordable`

---

### Task 7: Opérations et règle d'or

**Files:** Create: `lib/src/operations.dart` ; Test: `test/operations_test.dart`, `test/golden_rule_test.dart`

**Interfaces:**
- Consumes: tout ce qui précède
- Produces: des fonctions qui renvoient les mouvements à ajouter.

```dart
typedef NewId = String Function();
List<Movement> openBudget({required int available, required Day on, required NewId newId});
List<Movement> receiveIncome({required int income, required Map<Pocket, int> amounts,
  required Day on, required NewId newId});      // ArgumentError si un montant est négatif
List<Movement> spend({required Pocket from, required int amount, required Day on,
  String? note, required NewId newId});
List<Movement> move({required Pocket from, required Pocket to, required int amount,
  required Journal journal, required Day on, required NewId newId}); // ArgumentError si solde insuffisant
List<Movement> buy({required Affordability plan, required Envelope envelope, Project? project,
  required Day on, String? note, required NewId newId}); // ArgumentError si notNow
int reconciliationGap(Journal j, int actual);   // actual − total
List<Movement> reconcile({required int actual, required Journal journal,
  Map<Pocket, int> draws = const {}, required Day on, required NewId newId});
List<Movement> closePeriods({required List<Envelope> envelopes, Project? project,
  required Journal journal, required Day today, required int startDay});
```

**Règles**
- `receiveIncome` : un revenu vers « À répartir », puis un transfert par montant non nul.
- Dépassement : `spend` peut rendre l'enveloppe négative ; `move` couvre ensuite la différence.
- `buy` : transferts de « À répartir » et du projet vers l'enveloppe, puis une seule dépense du prix total.
- `reconcile` : argent retrouvé vers « À répartir ». Pour un manque, `draws` indique ce qui est pris ailleurs, et le reste sort de « À répartir », qui peut devenir négatif. `ArgumentError` si `draws` dépasse le manque ou le solde d'une poche.
- `closePeriods` : pour chaque période terminée depuis `createdOn`, dans l'ordre chronologique, transfère le solde positif selon `leftover`, daté du dernier jour. L'identifiant est `close:<envelopeId>:<AAAA-MM-JJ>` ; un identifiant déjà présent est ignoré. Le solde tient compte des clôtures précédentes du même appel. Sans projet actif, `toProject` devient `toUnallocated`.

- [ ] **Step 1: Écrire les tests**, un par ligne :

| Test | Attendu |
|---|---|
| dépense de 5 000 sur une enveloppe à 3 000, puis `move` de 2 000 depuis le projet | enveloppe à 0, dépense comptée 5 000 |
| `buy` du cas « 20 000 » de la tâche 6 | enveloppe 0, À répartir 0, projet 78 000, `spent` 20 000 |
| `reconcile` : total 50 000 dont 8 000 à répartir, réel 45 000 | À répartir 3 000, total 45 000, `spent` inchangé |
| `reconcile` : À répartir 1 000, manque 5 000, sans `draws` | À répartir −4 000 |
| `reconcile` : À répartir 1 000, manque 5 000, `draws` loisirs 4 000 | À répartir 0, loisirs −4 000 par rapport à avant |
| `reconcile` : réel supérieur de 2 000 | À répartir +2 000 |
| `closePeriods` le 2 mai, loisirs `toProject`, solde 4 000 au 30 avril | un transfert de 4 000, daté du 30 avril, id `close:loisirs:2027-04-30` |
| second appel après ajout | liste vide |
| appli fermée deux mois : solde 4 000 fin avril, versement de 3 000 le 10 mai, appel le 2 juin | 4 000 au 30 avril, puis 3 000 au 31 mai |
| `closePeriods` avec `carryOver` | liste vide |
| `move` supérieur au solde | `throwsArgumentError` |

- [ ] **Step 2: Écrire le test de la règle d'or.** Avec `Random(42)`, enchaîner 1 000 opérations valides choisies parmi toutes celles ci-dessus. Tenir à part un total attendu : + ouverture et revenus, − dépenses, remplacé par `actual` après `reconcile`, inchangé après `move` et `closePeriods`. Après **chaque** opération :

```dart
expect(allPockets.map(j.balance).reduce((a, b) => a + b), expectedTotal);
expect(j.total, expectedTotal);
```

- [ ] **Step 3:** Run: `dart test test/operations_test.dart test/golden_rule_test.dart`. Expected: FAIL.
- [ ] **Step 4: Implémenter `operations.dart`.**
- [ ] **Step 5:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 6: Commit** `feat(engine): add budget operations and golden rule test`

---

### Task 8: Défi de la semaine

**Files:** Create: `lib/src/challenge.dart` ; Test: `test/challenge_test.dart`

**Interfaces:**
- Consumes: `weekOf`, `Journal.spent`, `Envelope`
- Produces:

```dart
final class Challenge {
  final String envelopeId; final Period week; final int reference; final int target;
}
Challenge? proposeChallenge(Envelope e, Journal j, Day today); // null si impossible
int challengeSavings(Challenge c, Journal j);
int challengeTransferable(Challenge c, Journal j); // min(économie, solde), minimum 0
```

Référence : somme des 4 dernières semaines complètes ÷ 4, arrondie au franc inférieur. Objectif : 80 % de la référence, arrondi de même. `null` si l'enveloppe est essentielle ou à paiement unique, si elle a été créée après le début de ces 4 semaines, ou si la référence est nulle.

- [ ] **Step 1: Écrire les tests.** Loisirs, créée le 1er janvier 2027 ; dépenses des semaines des 8, 15, 22 et 29 mars : 10 000, 8 000, 12 000, 10 000.

| Test | Attendu |
|---|---|
| proposé le lundi 5 avril | référence 10 000, objectif 8 000, semaine du 5 au 11 avril |
| proposé le mercredi 7 avril | même référence, semaine du 12 au 18 avril |
| 7 000 dépensés pendant le défi | économie 3 000 |
| 12 000 dépensés | économie 0 |
| économie 3 000, solde 1 000 | `challengeTransferable` 1 000 |
| enveloppe créée le 10 mars | `null` |
| essentielle, puis paiement unique | `null` |

- [ ] **Step 2:** Run: `dart test test/challenge_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter `challenge.dart`.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): add weekly challenge`

---

### Task 9: Coach à règles

**Files:** Create: `lib/src/coach.dart` ; Modify: `lib/budget_engine.dart` ; Test: `test/coach_test.dart`

**Interfaces:**
- Consumes: `reserveDue`, `forecastProject`, `proposeChallenge`, `Journal`
- Produces:

```dart
enum AdviceRule { lateReserve, fastEnvelope, stalledProject, unusualRise, smallExpenses, likelyLeftover } // ordre = priorité
final class Advice {
  final AdviceRule rule; final String targetId;
  final int amount;                             // voir le tableau
  String get key;                               // '<rule.name>:<targetId>'
}
final class AdviceHistory {
  const AdviceHistory({this.shownOn, this.shown, this.refusedOn = const {}});
  final Day? shownOn; final Advice? shown; final Map<String, Day> refusedOn;
}
List<Advice> evaluateRules({required Journal journal, required List<Envelope> envelopes,
  required List<Reserve> reserves, Project? project, Challenge? activeChallenge,
  required Day today, required int startDay});  // triés par priorité, puis position ou échéance
Advice? adviceOfTheDay(List<Advice> candidates, AdviceHistory history, Day today);
```

| Règle | Condition exacte | `amount` |
|---|---|---|
| `lateReserve` | `reserveDue > 0` et 7 jours restants au plus dans le mois budgétaire | reste à verser |
| `fastEnvelope` | `dépensé ÷ (dépensé + solde) − jours écoulés ÷ durée ≥ 20 %` ; vrai aussi si `dépensé + solde ≤ 0` avec une dépense | nouveau `dailyPace` |
| `stalledProject` | statut `stalled` | 0 |
| `unusualRise` | dernière semaine complète ≥ 130 % de la moyenne des 4 précédentes, non nulle | hausse en francs |
| `smallExpenses` | au moins 5 dépenses dans chacune des 3 dernières semaines complètes | total de ces 3 semaines |
| `likelyLeftover` | enveloppe mensuelle, 5 jours restants au plus, moins de 70 % dépensés, solde positif, projet actif | solde |

Les règles d'enveloppe ignorent les paiements uniques. Les trois dernières ignorent aussi les enveloppes essentielles. `unusualRise` et `smallExpenses` exigent qu'un défi soit possible et qu'aucun ne soit en cours. Comparer par produits en croix, sans division.

`adviceOfTheDay` : si un conseil a déjà été montré aujourd'hui, le renvoyer, ou `null` s'il a été refusé. Sinon, renvoyer le premier candidat non refusé depuis moins de 14 jours.

- [ ] **Step 1: Écrire les tests**, un par ligne :

| Test | Attendu |
|---|---|
| 30 000 versés le 1er avril, 16 000 dépensés, au 10 avril | `fastEnvelope` |
| même cas avec 15 900 | aucun conseil |
| loyer à paiement unique, dépensé en entier le 1er | aucun conseil |
| réserve due 15 000, au 24 avril (7 jours restants), puis au 23 | `lateReserve` 15 000, puis rien |
| moyenne 10 000, dernière semaine 13 000, puis 12 999 | `unusualRise` 3 000, puis rien |
| même cas avec un défi en cours, puis enveloppe essentielle | rien |
| 5 dépenses par semaine pendant 3 semaines, puis 4 la dernière | `smallExpenses`, puis rien |
| mensuelle non essentielle, 60 % dépensés au 26 avril, projet actif | `likelyLeftover` ; rien si essentielle |
| réserve en retard et projet à l'arrêt | `lateReserve` en premier |
| refusé le 1er avril | masqué le 14, de retour le 15 |
| conseil montré puis refusé le même jour | `null` jusqu'au lendemain |

- [ ] **Step 2:** Run: `dart test test/coach_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter `coach.dart`** et exporter tous les fichiers de `lib/src/` depuis `lib/budget_engine.dart`.
- [ ] **Step 4: Vérifier le lot.**

Run: `dart test && dart analyze && ! grep -rnE 'package:flutter|DateTime\.now|\bdouble\b' lib`
Expected: tests verts, `No issues found!`, aucune ligne trouvée.

- [ ] **Step 5: Commit** `feat(engine): add rule-based coach`
