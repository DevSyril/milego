# Lot 2 : données — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Enregistrer tout le budget dans une base chiffrée, l'exporter et l'importer dans un fichier protégé par mot de passe, et pouvoir tout supprimer.

**Architecture:** Un module Dart pur, `packages/budget_storage`, enveloppe une base Drift. Il lit et écrit les objets du moteur ; aucun solde n'est stocké. L'appli charge un `BudgetSnapshot` complet, calcule avec le moteur, puis enregistre des mouvements. La sauvegarde est ce même instantané, en JSON compressé et chiffré.

**Tech Stack:** Dart ≥ 3.10, `drift` 2.36, `sqlite3` 3.9 avec SQLite3MultipleCiphers, `cryptography` 2.9 (Argon2id, AES-256-GCM), `drift_dev` et `build_runner` pour la génération.

**Spec:** `docs/PRD.md`, sections 9.10, 11 et 14.

## Global Constraints

- Montants : `int` en francs CFA. Aucun solde en base : « Les soldes sont dérivés d'un journal de mouvements. »
- Aucune dépendance à Flutter, aucun accès réseau, aucun `DateTime.now()` dans `lib/`.
- Dates stockées en texte ISO `AAAA-MM-JJ`, énumérations stockées par leur nom.
- Toute écriture qui touche plusieurs lignes se fait dans une seule transaction.
- Ni la clé, ni le mot de passe, ni un contenu financier n'apparaissent dans un message d'erreur ou un journal technique.
- « Un export suivi d'un import restitue exactement les mêmes données. »
- Identifiants de code et messages de commit en anglais.

## Ce qui a été vérifié avant ce plan

Un essai jetable sous Linux, avec Dart 3.14.5, `sqlite3` 3.9.5 et la source `sqlite3mc`, a montré que :
- le fichier ne contient ni l'en-tête SQLite ni les textes enregistrés ;
- une mauvaise clé donne l'erreur SQLite 26, « file is not a database », à la première lecture ;
- Argon2id (19 456 Kio, 2 passes) prend environ 0,4 s sur ce PC. La durée sur téléphone reste à mesurer.

`sqlcipher_flutter_libs` et `sqlite3_flutter_libs` ne sont plus utilisés : ne pas les ajouter.

## Décisions prises dans ce plan

1. **La clé de la base est aléatoire** (32 octets) et indépendante du mot de passe de sauvegarde. Ce module la reçoit en paramètre. Le lot 3 la rangera dans le coffre du téléphone.
2. **Un import remplace toutes les données.** Il n'y a pas de fusion.
3. **Une enveloppe ou une réserve s'archive, elle ne se supprime pas**, sinon l'historique perdrait son nom. L'archivage exige un solde nul, sinon l'argent sortirait de la règle d'or.
4. **Mauvais mot de passe et fichier abîmé donnent la même erreur.** Le chiffrement ne permet pas de les distinguer.

## Review Focus

1. **Import d'un fichier abîmé, tronqué ou d'une version future** : les données actuelles restent intactes (tâche 5).
2. **Appli tuée pendant une écriture de plusieurs mouvements** : tout est enregistré, ou rien (tâche 3).
3. **Clé perdue ou erronée à l'ouverture** : une erreur précise, sans écraser le fichier (tâche 2).
4. **Fin de période lancée deux fois de suite** : un seul mouvement (tâche 4).
5. **Note contenant des apostrophes, accents ou émojis** : restituée à l'identique (tâches 3 et 5).

## Fichiers

| Fichier | Responsabilité |
|---|---|
| `pubspec.yaml` (racine) | Espace de travail Dart et source `sqlite3mc` |
| `packages/budget_storage/lib/budget_storage.dart` | Exporte l'API publique |
| `lib/src/database.dart` | Tables Drift, version de schéma |
| `lib/src/open.dart` | Ouverture chiffrée, suppression des fichiers |
| `lib/src/mappers.dart` | Lignes ↔ objets du moteur |
| `lib/src/snapshot.dart` | `BudgetSnapshot` et son JSON |
| `lib/src/repository.dart` | Lectures et écritures |
| `lib/src/backup.dart` | Fichier de sauvegarde chiffré |

---

### Task 1: Préparer le moteur

**Files:** Modify: `packages/budget_engine/lib/src/day.dart`, `lib/src/journal.dart` ; Test: `test/day_test.dart`, `test/journal_test.dart`

**Interfaces:**
- Produces: `factory Day.parse(String iso)` ; `FormatException` si le texte n'est pas exactement `AAAA-MM-JJ` ou si la date n'existe pas. `Movement` refuse avec `ArgumentError` un type incompatible avec ses poches.

| Type | `from` | `to` |
|---|---|---|
| `opening`, `income` | nul | requis |
| `expense` | requis | nul |
| `transfer`, `closing` | requis | requis |
| `adjustment` | exactement un des deux | |

- [ ] **Step 1: Écrire les tests**

```dart
test('lecture d\'une date ISO', () {
  expect(Day.parse('2027-04-05'), Day(2027, 4, 5));
  expect(Day.parse(Day(2027, 12, 31).toString()), Day(2027, 12, 31));
  for (final bad in ['', '2027-4-5', '2027-02-30', '2027-04-05T00:00', ' 2027-04-05']) {
    expect(() => Day.parse(bad), throwsFormatException, reason: bad);
  }
});
test('type et poches incompatibles', () {
  expect(() => mv('x', MovementKind.expense, 1, from: food, to: fun), throwsArgumentError);
  expect(() => mv('x', MovementKind.income, 1, from: food), throwsArgumentError);
  expect(() => mv('x', MovementKind.transfer, 1, to: food), throwsArgumentError);
  expect(() => mv('x', MovementKind.closing, 1, from: food), throwsArgumentError);
  expect(() => mv('x', MovementKind.adjustment, 1, from: food, to: fun), throwsArgumentError);
});
```

- [ ] **Step 2:** Run: `dart test test/day_test.dart test/journal_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS, y compris les 146 tests existants.
- [ ] **Step 5: Commit** `feat(engine): parse days and validate movement ends`

---

### Task 2: Base chiffrée

**Files:** Create: `pubspec.yaml` (racine), `packages/budget_storage/pubspec.yaml`, `analysis_options.yaml`, `lib/budget_storage.dart`, `lib/src/database.dart`, `lib/src/open.dart` ; Modify: `packages/budget_engine/pubspec.yaml`, `.gitignore` ; Test: `test/open_test.dart`

**Interfaces:**
- Produces:

```dart
String generateDatabaseKey();                    // 32 octets de Random.secure(), en hexadécimal
Future<BudgetDatabase> openBudgetDatabase(File file, {required String key});
Future<void> deleteBudgetFiles(File file);       // base, -wal, -shm, -journal
sealed class StorageException implements Exception {}
final class WrongKeyException extends StorageException {}
final class CipherMissingException extends StorageException {}
```

**Configuration.** Le `pubspec.yaml` racine déclare `workspace: [packages/budget_engine, packages/budget_storage]` et :

```yaml
hooks:
  user_defines:
    sqlite3:
      source: sqlite3mc
```

Les deux modules ajoutent `resolution: workspace`.

**Tables**, `schemaVersion` 1 :

| Table | Colonnes |
|---|---|
| `movements` | `seq` auto-incrémenté, `id` unique, `kind`, `date`, `amount`, `from_kind`?, `from_id`?, `to_kind`?, `to_id`?, `note`?, `funds_from`?, `is_repayment`, `operation_id` indexé |
| `envelopes` | `id`, `name`, `position`, `created_on`, `essential`, `period`, `type`, `leftover`, `funding_kind`, `funding_value`?, `archived` |
| `reserves` | `id`, `name`, `target`, `due`, `repeat`, `archived` |
| `projects` | `id`, `name`, `target`, `planned_monthly`, `created_on`, `status`, `funding_kind`, `funding_value`? |
| `milestones` | `project_id` (clé étrangère, suppression en cascade), `position`, `name`, `amount` |
| `challenges` | `envelope_id` et `week_start` (clé), `week_end`, `reference`, `target`, `state` (`active`, `settled`, `dismissed`) |
| `advice_refusals` | `key`, `refused_on` |
| `settings` | une ligne, `id` = 1 : `start_day`, `closed_through`?, `shown_on`?, `shown_rule`?, `shown_target`?, `shown_amount`? |

**Ouverture.** Dans `setup` de `NativeDatabase` : vérifier que `PRAGMA cipher` renvoie une ligne, sinon `CipherMissingException` (même en version publiée, car Dart peut se rabattre sur le SQLite du système) ; refuser une clé qui n'est pas composée de 64 caractères hexadécimaux ; `PRAGMA key`, puis `PRAGMA foreign_keys = ON`. Lire ensuite `sqlite_master` : l'erreur 26 devient `WrongKeyException`.

- [ ] **Step 1: Créer l'espace de travail**, puis `dart pub get`. Expected: les deux modules sont résolus ensemble.
- [ ] **Step 2: Écrire les tests**, avec un dossier temporaire par test :

| Test | Attendu |
|---|---|
| écrire une enveloppe nommée `secret-loyer`, fermer, lire les octets | ni `SQLite format`, ni `secret-loyer` |
| rouvrir avec la même clé | l'enveloppe est présente |
| ouvrir avec une autre clé | `WrongKeyException`, et les octets du fichier sont inchangés |
| clé trop courte, puis contenant une apostrophe | `ArgumentError`, dont le message ne contient pas la clé |
| deux appels à `generateDatabaseKey` | 64 caractères hexadécimaux, différents |
| `deleteBudgetFiles`, puis second appel | plus aucun fichier, aucune erreur |

- [ ] **Step 3:** Run: `dart test test/open_test.dart`. Expected: FAIL.
- [ ] **Step 4: Implémenter `database.dart` et `open.dart`**, puis `dart run build_runner build`. Versionner le code généré.
- [ ] **Step 5: Exporter le schéma 1** avec `dart run drift_dev make-migrations`, comme référence des futures migrations.
- [ ] **Step 6:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 7: Commit** `feat(storage): open an encrypted budget database`

---

### Task 3: Instantané, lectures et mouvements

**Files:** Create: `lib/src/snapshot.dart`, `lib/src/mappers.dart`, `lib/src/repository.dart` ; Test: `test/repository_test.dart`, `test/fixtures.dart`

**Interfaces:**
- Consumes: `BudgetDatabase`, objets du moteur
- Produces:

```dart
enum ChallengeState { active, settled, dismissed }
final class StoredChallenge { final Challenge challenge; final ChallengeState state; }
final class BudgetSettings {
  const BudgetSettings({this.startDay = 1, this.closedThrough, this.shownOn, this.shown});
  final int startDay; final Day? closedThrough; final Day? shownOn; final Advice? shown;
}
final class BudgetSnapshot {
  final Journal journal;                         // dans l'ordre d'enregistrement
  final List<Envelope> envelopes, archivedEnvelopes;   // par position
  final List<Reserve> reserves, archivedReserves;      // par échéance
  final List<Project> projects;                        // par date de création
  final List<StoredChallenge> challenges;
  final Map<String, Day> refusedAdvice;
  final BudgetSettings settings;
  Project? get activeProject;
  Challenge? get activeChallenge;
  AdviceHistory get adviceHistory;
  static final BudgetSnapshot empty;
}
final class BudgetRepository {
  BudgetRepository(BudgetDatabase db);
  Future<BudgetSnapshot> load();                 // dans une transaction
  Stream<BudgetSnapshot> watch();                // valeur actuelle, puis après chaque changement
  Future<void> record(List<Movement> movements); // tout ou rien
  Future<void> replaceMovement(Movement m);
  Future<void> undoOperation(String operationId);
}
```

`replaceMovement` et `undoOperation` lèvent `ArgumentError` si rien ne correspond. `test/fixtures.dart` fournit `fullSnapshot()`, qui remplit chaque champ de chaque type au moins une fois, y compris les valeurs facultatives.

- [ ] **Step 1: Écrire les tests**, un par ligne :

| Test | Attendu |
|---|---|
| base neuve | `load()` donne des listes vides et `startDay` 1 |
| mouvement avec tous ses champs, note `L'école d'Ayélé 🎒` | restitué à l'identique |
| deux mouvements, le second avec un identifiant déjà pris | erreur, et le premier n'est pas enregistré |
| achat complété par le projet, puis `undoOperation` | les soldes d'avant l'achat |
| `replaceMovement` | l'ordre du journal ne change pas |
| opération ou mouvement inconnu | `ArgumentError` |
| `watch()` pendant un `record` de 3 mouvements | une valeur initiale, puis un état avec les 3, jamais 1 ou 2 |
| 5 000 mouvements | `load()` en moins de 500 ms sur le PC |

- [ ] **Step 2:** Run: `dart test test/repository_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** Un texte d'énumération inconnu en base lève `StateError` avec le nom de la colonne.
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(storage): load and record budget movements`

---

### Task 4: Enveloppes, réserves, projet et réglages

**Files:** Modify: `lib/src/repository.dart` ; Test: `test/entities_test.dart`

**Interfaces:**
- Produces, sur `BudgetRepository` :

```dart
Future<void> saveEnvelope(Envelope e);           // crée ou remplace
Future<void> archiveEnvelope(String id);
Future<void> saveReserve(Reserve r);
Future<void> archiveReserve(String id);
Future<void> saveProject(Project p);
Future<void> setStartDay(int startDay);          // 1 à 31
Future<void> refuseAdvice(String key, Day on);
Future<void> markAdviceShown(Advice advice, Day on);
Future<void> saveChallenge(Challenge c, ChallengeState state);
Future<void> closeEndedPeriods(Day today);
Future<void> payReserve(Reserve r, {required int amount, required Day on,
    String? note, required NewId newId});
```

**Règles**
- Archiver exige un solde nul, sinon `StateError`.
- `saveProject` refuse un second projet actif avec `StateError`. Un projet en pause ne compte pas comme actif.
- `saveChallenge` refuse un second défi `active` avec `StateError`.
- `closeEndedPeriods` lit, appelle `closePeriods` du moteur, enregistre les mouvements et met `closedThrough` à la veille d'`today`, dans une seule transaction. Si `closedThrough` est nul, il part de la veille de la plus ancienne enveloppe. Il ne recule jamais `closedThrough`, même si l'horloge du téléphone recule.
- `payReserve` enregistre le paiement et, dans la même transaction, remplace la réserve par la suivante ou l'archive.

- [ ] **Step 1: Écrire les tests**, un par ligne :

| Test | Attendu |
|---|---|
| chaque objet de `fullSnapshot()` enregistré, puis relu | champs identiques, dont les 5 paliers dans l'ordre |
| projet réenregistré avec 2 paliers au lieu de 5 | 2 paliers |
| archiver une enveloppe à 500 F, puis à 0 F | `StateError`, puis présente dans `archivedEnvelopes` |
| second projet actif, puis en pause | `StateError`, puis accepté |
| `closeEndedPeriods` le 2 mai, deux fois | un seul mouvement `close:loisirs:2027-04-30`, `closedThrough` au 1er mai |
| puis avec la date du 20 avril | rien ne change |
| réglage passé de « reporter » à « verser au projet » après la clôture d'avril | aucun versement pour avril |
| `payReserve` annuelle, puis ponctuelle | échéance suivante, puis réserve archivée |
| `payReserve` au-dessus du solde | erreur, base inchangée |
| `refuseAdvice` deux fois pour la même clé | la seconde date remplace la première |

- [ ] **Step 2:** Run: `dart test test/entities_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(storage): persist envelopes, reserves, projects and settings`

---

### Task 5: Sauvegarde chiffrée et suppression

**Files:** Create: `lib/src/backup.dart` ; Modify: `lib/src/snapshot.dart`, `lib/src/repository.dart` ; Test: `test/backup_test.dart`

**Interfaces:**
- Produces:

```dart
Map<String, Object?> snapshotToJson(BudgetSnapshot s);
BudgetSnapshot snapshotFromJson(Map<String, Object?> json); // FormatException si invalide
enum BackupError { notABackup, unsupportedVersion, wrongPasswordOrDamaged }
final class BackupException implements Exception { final BackupError error; }
Future<Uint8List> encodeBackup(BudgetSnapshot s, String password);  // ArgumentError si vide
Future<BudgetSnapshot> decodeBackup(Uint8List bytes, String password);
// sur BudgetRepository
Future<void> replaceAll(BudgetSnapshot s);       // une seule transaction
Future<void> deleteEverything();                 // replaceAll(BudgetSnapshot.empty)
```

**Format 1**, un objet JSON en UTF-8, les octets en base64 :

```json
{"format": "budget-backup", "version": 1,
 "kdf": {"name": "argon2id", "memory": 19456, "iterations": 2, "parallelism": 1, "salt": "…"},
 "nonce": "…", "mac": "…", "data": "…"}
```

- `data` : JSON de l'instantané, compressé en gzip, puis chiffré en AES-256-GCM. Sel de 16 octets et nonce de 12 octets, aléatoires à chaque export.
- Données authentifiées : le texte `budget-backup|1|argon2id|19456|2|1|<sel>`, construit avec les valeurs lues.
- À la lecture, refuser avec `notABackup` une mémoire supérieure à 65 536, plus de 10 passes ou un parallélisme supérieur à 4 : un fichier piégé pourrait sinon bloquer le téléphone.
- Dérivation et chiffrement dans `Isolate.run`, pour ne pas figer l'écran.
- `decodeBackup` valide tout l'instantané, règles du moteur comprises, avant de le renvoyer. L'appelant n'appelle `replaceAll` qu'ensuite.

- [ ] **Step 1: Écrire les tests**, un par ligne :

| Test | Attendu |
|---|---|
| `fullSnapshot()` : `replaceAll`, `load`, `encodeBackup`, `decodeBackup`, `replaceAll` dans une autre base, `load` | `snapshotToJson` identique au départ, soldes identiques |
| deux exports du même instantané | octets différents |
| contenu du fichier | aucun nom d'enveloppe lisible |
| mauvais mot de passe ; un octet de `data` modifié ; `iterations` modifié | `wrongPasswordOrDamaged` |
| fichier vide ; tronqué ; image PNG ; `memory` à 10 000 000 | `notABackup` |
| `version` 2 | `unsupportedVersion` |
| import raté dans une base remplie | `snapshotToJson(load())` inchangé |
| `replaceAll` avec un instantané qui échoue en cours d'écriture (deux défis identiques) | erreur, base inchangée |
| `deleteEverything` | `load()` égal à `BudgetSnapshot.empty` |
| mot de passe `Édith & 7 chèvres` | relu correctement |

- [ ] **Step 2:** Run: `dart test test/backup_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** Une seule version de JSON existe ; `version` décidera plus tard des conversions.
- [ ] **Step 4: Vérifier le lot.**

Run, depuis `packages/budget_storage` : `dart test && dart analyze && ! grep -rnE 'package:flutter|DateTime\.now|dart:html|HttpClient' lib`
Expected: tests verts, `No issues found!`, aucune ligne trouvée.

- [ ] **Step 5: Commit** `feat(storage): export and import encrypted backups`
