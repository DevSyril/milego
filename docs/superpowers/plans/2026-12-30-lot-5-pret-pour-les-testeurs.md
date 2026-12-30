# Lot 5 : prêt pour les testeurs — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Donner à 15 à 20 testeurs une appli qu'ils peuvent garder 30 jours sans perdre leur budget : sauvegarde, protection, mesures locales et version signée.

**Architecture:** Le format de sauvegarde chiffré existe depuis le lot 2. Ce lot ajoute ses écrans, une migration vers le schéma 3 (réglages de protection, dates de sauvegarde, mesures d'usage) et un verrou affiché par-dessus toute l'appli. Les accès au téléphone (fichiers, verrou) passent par une interface remplaçable en test, comme les rappels du lot 4.

**Tech Stack:** Lot 4, plus `flutter_file_dialog` 3.3 (sélecteur de fichiers d'Android, sans permission de stockage) et `local_auth` 3.0 avec `local_auth_android`.

**Spec:** `docs/PRD.md`, sections 9.10, 11, 13, 14 et 23.

## Global Constraints

- Contraintes des lots 3 et 4 : montants entiers, tutoiement sans reproche, aucun calcul d'argent dans un widget, aucun montant dans une erreur, horloge lue seulement par `core/today.dart`, texte à 200 % sur 360 × 640.
- **Aucune donnée existante ne se perd :** les schémas 1 et 2 sont déjà installés sur un téléphone. Toute modification de la base passe par une migration testée.
- **Ne jamais lancer de test sur `com.devsyril.milego`.** Les essais utilisent `com.devsyril.milego.dev`.
- Permissions ajoutées : `USE_BIOMETRIC` seulement. Toujours ni `INTERNET`, ni accès au stockage, ni alarme exacte.
- Le mot de passe de sauvegarde n'est jamais enregistré, ni écrit dans un journal ou une erreur.
- « La V1 n'envoie aucune télémétrie. »
- **Aucune clé de signature ni mot de passe dans Git.**

## Décisions prises dans ce plan

1. **Le verrou utilise celui du téléphone** (empreinte, visage, code ou schéma). Pas de code propre à Milego : oublié, il ferait perdre le budget.
2. **Le verrou se remet au lancement et après 1 minute hors de l'appli.** Si le téléphone n'a plus aucun verrou, Milego s'ouvre et désactive l'option, avec un message : sinon le budget serait inaccessible.
3. **Un import remplace tout**, après un aperçu et une confirmation. « Annuler » reste possible 6 secondes. Le verrou et le masquage restent ceux du téléphone, ils ne viennent pas du fichier.
4. **Mot de passe de sauvegarde :** 8 caractères au moins, saisi deux fois, avec une case « J'ai compris que personne ne peut le retrouver ».
5. **Rappel de sauvegarde** 30 jours après le dernier export, ou après le début du budget : une carte sur l'accueil et une notification à 18 h. « Plus tard » le repousse de 7 jours. Il ne fait jamais demander à lui seul la permission des notifications.
6. **Montants masqués :** un œil en haut de l'accueil remplace chaque montant de l'accueil par « ••• ». Les autres écrans ne changent pas (PRD 9.10).
7. **Mesures locales :** durée de chaque nouvelle saisie et usages de « Je peux me l'offrir ? ». Les cotisations viennent du journal. L'écran ne montre aucun montant, pour qu'un testeur puisse en envoyer une capture.
8. **Dépense oubliée dans une période clôturée :** l'argent que la clôture avait déplacé revient dans l'enveloppe, dans la limite de cette dépense et de ce que contient encore sa destination. L'appli le dit.
9. **Achat accepté au-dessus de la semaine :** l'accueil garde « il manque 5 000 F ». C'est la même règle que pour toute dépense (PRD 9.4), et le dépassement est annoncé avant l'achat.
10. **Distribution par APK direct**, en `arm64-v8a` et `armeabi-v7a` pour les téléphones modestes. Google Play attendra.

## Review Focus

1. **Import d'un fichier ancien, abîmé, trop gros ou forgé** : message clair, budget actuel intact (tâches 2 et 3).
2. **Import d'une sauvegarde de plusieurs mois** : périodes clôturées et rappels remis à jour, même sans relancer l'appli (tâche 3).
3. **Verrou et sélecteur de fichiers** : choisir un fichier pendant plus d'une minute ne fait pas perdre l'écran d'export ou d'import (tâche 6).
4. **Changement de clé de signature** : personne ne perd son budget en passant à la version signée (tâche 9).
5. **Base illisible, puis import** : l'ancien fichier est gardé de côté, et seulement après la lecture réussie de la sauvegarde (tâche 4).

## Fichiers

| Fichier | Responsabilité |
|---|---|
| `app/lib/features/backup/` | Export, import, carte de rappel |
| `app/lib/data/backup_files.dart` | Lien avec le sélecteur de fichiers d'Android |
| `app/lib/lock/` | Verrou : interface, règle de temps, écran |
| `app/lib/core/masking.dart` | Masquage des montants |
| `app/lib/features/stats/` | Statistiques locales |
| `docs/testeurs.md` | Guide d'installation et questions des entretiens |

---

### Task 1: Défauts reportés

**Files:** Modify: `packages/budget_engine/lib/src/{operations,coach,reserves}.dart`, `packages/budget_storage/lib/src/repository.dart`, `app/lib/features/{checkup,coach,project,reserves}/`, `app/lib/reminders/`, leurs tests

**Interfaces:**
- Produces: `List<Movement> correctClosings(Movement expense, Journal journal)` : les clôtures de cette enveloppe à remplacer, montant réduit.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| « Faire le point » ouvert le 30 avril, confirmé le 1er mai | nouvel écart affiché, rien d'enregistré sans nouvelle confirmation |
| projet créé aujourd'hui sans cotisation prévue | aucun conseil « attend ta prochaine cotisation » avant 35 jours |
| réserve annuelle de 90 000 F payée ce mois-ci | « Prochaine part le mois prochain », pas « 0 F par mois » |
| « Verser » le bilan d'un défi, puis « Annuler » | argent rendu et carte du bilan revenue |
| appli ouverte à 9 h 02, rappel de 9 h pas encore affiché | rappel conservé jusqu'à 10 h |
| première programmation en erreur, puis réussie | permission demandée une fois |
| fin d'un projet de 60 000 F payé 70 000 F | bouton « Compléter le projet » de 10 000 F |
| reste de 5 000 F d'avril clôturé vers « À répartir », puis dépense de 3 000 F datée du 30 avril | clôture réduite à 2 000 F, aucun dépassement affiché |
| même dépense, « À répartir » déjà vide | clôture inchangée, dépassement signalé |
| `receiveIncome` avec une répartition supérieure à l'argent disponible | `ArgumentError` |
| double appui sur payer, terminer, faire le point | une seule opération |
| panne d'enregistrement dans chaque écran du lot 4 | message, saisie conservée |
| annuler un ancien paiement de réserve, suivi d'un autre | échéance inchangée |
| règle d'or, 300 suites d'opérations, corrections de clôture comprises | toujours vraie |

- [ ] **Step 2:** Run: `dart test` dans les deux modules et `flutter test` dans `app`. Expected: FAIL pour les nouveaux comportements.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** mêmes commandes, puis `dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `fix: settle the points left by earlier lots`

---

### Task 2: Schéma 3 et contrôle des sauvegardes

**Files:** Modify: `packages/budget_storage/lib/src/{database,snapshot,snapshot_json,mappers,repository}.dart` ; Create: base de référence `test/v2.db`

**Interfaces:**
- Produces:

```dart
enum UsageKind { entry, afford }
final class UsageEvent { final UsageKind kind; final Day on; final int? millis; }
// BudgetSettings : bool isLocked, bool hidesAmounts, Day? exportedOn, Day? backupLaterOn
// BudgetSnapshot : List<UsageEvent> usage
Future<void> recordUsage(UsageEvent e);
Future<void> setLocked(bool v);
Future<void> setHidesAmounts(bool v);
Future<void> markExported(Day on);
Future<void> postponeBackup(Day on);
/// Remplace tout, sauf le verrou et le masquage de ce téléphone.
Future<void> importBudget(BudgetSnapshot s);
```

- Une sauvegarde du lot 2 ou du lot 4 reste lisible : les champs absents prennent leur valeur par défaut.

- [ ] **Step 1: Produire `v2.db`** avec le code de `main` (9dfe383) **avant** toute modification.
- [ ] **Step 2: Écrire les tests**

| Test | Attendu |
|---|---|
| migrations 1 → 3 et 2 → 3, bases chiffrées réelles | mêmes données, réglages par défaut |
| migration interrompue | ancienne base intacte |
| aller-retour export puis import avec mesures et dates | identique |
| sauvegarde sans les nouveaux champs | acceptée |
| deux défis actifs, identifiant d'enveloppe en double, mouvement vers une poche absente, deux projets actifs | `BackupError.notABackup` |
| `importBudget` sur un téléphone verrouillé | verrou conservé |
| « Tout supprimer » | mesures et dates effacées |

- [ ] **Step 3:** Run: `dart test`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 4: Commit** `feat(storage): add schema 3 with protection settings and usage`

---

### Task 3: Exporter et importer

**Files:** Create: `app/lib/data/backup_files.dart`, `app/lib/features/backup/{export_screen,import_screen,backup_view}.dart` ; Modify: `features/settings/settings_screen.dart`, `data/period_keeper.dart`, `pubspec.yaml`

**Interfaces:**
- Consumes: `encodeBackup`, `decodeBackup`, `importBudget`, `markExported`
- Produces:

```dart
abstract interface class BackupFiles {
  /// Faux si l'utilisateur renonce.
  Future<bool> save(String name, Uint8List bytes);
  /// Null si l'utilisateur renonce. Lève [BackupTooLarge] au-delà de 20 Mo.
  Future<Uint8List?> pick();
}
final class BackupPreview { final Day? exportedOn; final int movements; final int total; }
```

**Règles**
- Nom du fichier : `milego-2027-04-10.milego`. La date d'export est écrite dans la sauvegarde.
- La sauvegarde est relue avec le mot de passe avant d'être proposée à l'enregistrement. `markExported` seulement si le fichier est enregistré.
- Import : fichier, mot de passe, aperçu (« Sauvegarde du 10 avril : 214 mouvements, 85 000 F »), puis « Remplacer mon budget ».
- Messages : « Ce fichier n'est pas une sauvegarde Milego. », « Cette sauvegarde vient d'une version plus récente. Mets Milego à jour. », « Mot de passe incorrect, ou fichier abîmé. »
- Après un import, les périodes se clôturent sans relancer l'appli, avec la question de date du lot 3 si plus de 62 jours sont passés. Si la sauvegarde contient des rappels de réserve ou d'achat, la permission est demandée.
- La copie que le sélecteur laisse dans le cache est effacée après lecture.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| export, « Tout supprimer », import | mêmes soldes, même historique |
| mots de passe différents, trop court, case non cochée | bouton inactif |
| l'utilisateur renonce à enregistrer | `exportedOn` inchangé, écran conservé |
| mauvais mot de passe, fichier étranger, version future, 21 Mo | chaque message, budget intact |
| import, puis « Annuler » | ancien budget complet |
| sauvegarde vieille de 40 jours | période clôturée, rappels recalculés |
| pendant le chiffrement (3 s sur téléphone) | indicateur visible, second appui sans effet |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/backup`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 3: Essai sur téléphone** avec Milego dev : export dans Téléchargements, import du même fichier, cache vide ensuite.
- [ ] **Step 4: Commit** `feat(app): export and import an encrypted backup`

---

### Task 4: Repartir d'une sauvegarde

**Files:** Modify: `features/setup/{setup_screen,recovery_screen}.dart`, `features/backup/import_screen.dart`

- Démarrage : « J'ai déjà une sauvegarde » sous la première question.
- Base illisible : « Importer une sauvegarde ». L'ancien fichier est mis de côté **après** la lecture réussie de la sauvegarde, jamais avant.

- [ ] **Step 1: Écrire les tests** : import depuis le démarrage ; base abîmée puis import réussi, ancien fichier gardé ; base abîmée puis mauvais mot de passe, fichier d'origine à sa place ; coffre en panne puis import.
- [ ] **Step 2:** Run: `flutter test test/features/setup test/data`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 3: Commit** `feat(app): start again from a backup`

---

### Task 5: Rappel de sauvegarde

**Files:** Create: `features/backup/backup_card.dart` ; Modify: `reminders/reminder_plan.dart`, `reminders/reminder_keeper.dart`, `features/home/home_screen.dart`

**Interfaces:** Produces: `Day backupDueOn(BudgetSnapshot s, Day today)` ; `Reminder` gagne `bool asksPermission`.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| 29, puis 30 jours après le début ou l'export | carte absente, puis présente |
| « Plus tard » | revient 7 jours après |
| export réussi | carte et notification repoussées de 30 jours |
| nouveau budget | notification programmée, permission non demandée |
| première réserve ensuite | permission demandée |
| texte de la notification | aucun montant : « Pense à sauvegarder ton budget » |

- [ ] **Step 2:** Run: `flutter test test/features/backup test/reminders`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 3: Commit** `feat(app): remind of the backup every month`

---

### Task 6: Verrou

**Files:** Create: `app/lib/lock/{authenticator,lock_gate}.dart` ; Modify: `app.dart`, `features/settings/settings_screen.dart`, `MainActivity.kt` (`FlutterFragmentActivity`), `AndroidManifest.xml`, `res/values*/styles.xml` (thème `Theme.AppCompat.DayNight`)

**Interfaces:**
- Produces:

```dart
enum AuthResult { success, refused, noPhoneLock, unavailable }
abstract interface class Authenticator {
  Future<bool> hasPhoneLock();
  Future<AuthResult> authenticate();
}
bool mustLock({required DateTime leftAt, required DateTime now}); // 1 minute
```

**Règles**
- L'écran de verrou est posé **par-dessus** l'appli : la saisie en cours, l'export et l'import sont retrouvés ensuite. Rien derrière lui n'est lisible par un lecteur d'écran.
- Dès que l'appli passe en arrière-plan, un écran neutre la couvre : l'aperçu des applis récentes ne montre pas les montants.
- Activer l'option demande de s'authentifier d'abord. Sans verrou de téléphone, l'option est inactive et l'explique.
- Textes de la fenêtre Android en français.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| lancement verrouillé | aucun montant dans l'arbre visible ni dans la sémantique avant le succès |
| 59 s, puis 60 s hors de l'appli | ouverte, puis verrouillée |
| saisie en cours, retour après 5 minutes | texte retrouvé après déverrouillage |
| refus | bouton « Déverrouiller », pas de boucle |
| téléphone sans verrou | ouverture, option désactivée, message |
| horloge reculée hors de l'appli | verrouillée |
| fenêtre du verrou ou du sélecteur de fichiers | pas de second verrou immédiat |

- [ ] **Step 2:** Run: `flutter test test/lock`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 3: Essai sur téléphone** avec Milego dev : empreinte, code, applis récentes.
- [ ] **Step 4: Commit** `feat(app): lock the budget with the phone's own lock`

---

### Task 7: Montants masqués

**Files:** Create: `app/lib/core/masking.dart` ; Modify: `features/home/`, `features/coach/`, `features/checkup/checkup_card.dart`, `features/afford/postponed_card.dart`

**Interfaces:** Produces: `String maskAmounts(String text)` remplace tout montant écrit par `formatFrancs` ; `AmountText`, lu « montant masqué » par un lecteur d'écran.

- [ ] **Step 1: Écrire les tests** : `maskAmounts('Il manque 15 000 F, 800 F/jour')` sans aucun chiffre ; accueil masqué avec projet, enveloppe à découvert, conseil, défi et achat remis à plus tard : aucun montant, ni à l'écran ni dans la sémantique ; choix conservé après réouverture ; autres onglets inchangés ; texte à 200 %.
- [ ] **Step 2:** Run: `flutter test test/core test/features/home`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 3: Commit** `feat(app): hide the amounts on the home screen`

---

### Task 8: Statistiques locales

**Files:** Create: `features/stats/{stats_view,stats_screen}.dart` ; Modify: `features/entry/entry_screen.dart`, `features/afford/afford_screen.dart`, `features/settings/settings_screen.dart`, `docs/PRD.md` (section 13)

**Interfaces:** Produces: `UsageStats statsOf(BudgetSnapshot s, Day today)` avec `entriesPerWeek`, `medianEntryMillis`, `affordCount`, `contributionCount`.

- La durée va de l'ouverture de la saisie à l'enregistrement. Une modification ne compte pas. Un usage de « Je peux me l'offrir ? » compte une fois par ouverture ayant affiché une réponse.
- Une mesure qui échoue ne bloque jamais une dépense.
- L'écran précise : « Ces chiffres restent sur ton téléphone. »

- [ ] **Step 1: Écrire les tests** : médiane de 4, 6 et 20 s = 6 s ; semaines comptées depuis le début du budget ; deux réponses dans la même ouverture = 1 usage ; remboursement au projet non compté comme cotisation ; aucune somme à l'écran ; panne d'enregistrement de la mesure, dépense gardée.
- [ ] **Step 2:** Run: `flutter test test/features/stats`. Expected: FAIL, puis implémenter. Expected: PASS.
- [ ] **Step 3: Commit** `feat(app): measure usage on the phone only`

---

### Task 9: Accessibilité et version des testeurs

**Files:** Create: `app/test/accessibility_test.dart`, `docs/testeurs.md` ; Modify: `app/android/app/build.gradle.kts`, `.gitignore`, `app/pubspec.yaml` (version `1.0.0+2`)

- [ ] **Step 1: Test d'accessibilité** de chaque écran, en clair et en sombre : `textContrastGuideline`, `androidTapTargetGuideline`, `labeledTapTargetGuideline`, et aucun débordement à 200 %. Corriger les écarts.
- [ ] **Step 2: Signature.** `build.gradle.kts` lit `android/key.properties`, ignoré par Git. Sans ce fichier, un APK publiable refuse de se construire, sauf avec `-Pdev`.
- [ ] **Step 3: La clé est créée par l'utilisateur**, qui tape lui-même la commande et garde le mot de passe et une copie du fichier hors de ce PC. Perdue, aucune mise à jour ne pourra plus être installée.
- [ ] **Step 4: Passage à la version signée.** Android refuse d'installer une appli signée par une autre clé : il faut désinstaller, ce qui efface le budget. Ordre à suivre sur le téléphone de l'utilisateur, **par lui** : installer la nouvelle version avec l'ancienne clé, exporter, vérifier le fichier dans Téléchargements, désinstaller, installer la version signée, importer.
- [ ] **Step 5: `docs/testeurs.md`** : installer l'APK, premier budget, sauvegarde, capture des statistiques, questions des entretiens à 7 et 30 jours.
- [ ] **Step 6:** Run: `flutter build apk --release --split-per-abi`. Expected: APK `arm64-v8a` et `armeabi-v7a`, signés par la nouvelle clé (`apksigner verify --print-certs`), permissions conformes.
- [ ] **Step 7: Commit** `feat(app): prepare the testers' version`

---

### Task 10: Vérification de la V1

**Files:** Create: `app/integration_test/backup_test.dart` ; Modify: `docs/PRD.md` (section 14), la feuille de route

- [ ] **Step 1:** Run: `flutter test integration_test -d <téléphone>` avec Milego dev, écran maintenu allumé. Expected: PASS.
- [ ] **Step 2: Mise à jour réelle** du lot 4 vers le lot 5 dans l'émulateur, puis export et import. Expected: mêmes soldes et même historique.
- [ ] **Step 3: Rappels après un redémarrage du téléphone. Demander avant de redémarrer.**
- [ ] **Step 4: Lancement** avec 5 000 mouvements, version publiable renommée `.dev`. Expected: moins de 2 secondes.
- [ ] **Step 5: Relire chaque critère des sections 9.1 à 9.10** et noter le test qui le couvre. La règle d'or est vérifiée après **chaque** `MovementKind`.
- [ ] **Step 6: Mode avion**, de l'installation à l'export, et démarrage chronométré en moins de 3 minutes : à faire à la main par l'utilisateur.
- [ ] **Step 7: Cocher la section 14** du PRD, seulement pour ce qui a été vérifié.
- [ ] **Step 8: Commit** `docs: record what the first version was checked against`
