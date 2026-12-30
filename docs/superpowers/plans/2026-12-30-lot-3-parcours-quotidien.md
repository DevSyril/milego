# Lot 3 : parcours quotidien — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Une appli Android utilisable chaque jour : on configure son budget en moins de 3 minutes, on saisit une dépense en 3 gestes au plus, on répartit un revenu et on voit où on en est.

**Architecture:** L'appli Flutter `app/` observe un seul `BudgetSnapshot` par Riverpod. Des fonctions pures le transforment en vues prêtes à afficher, testées sans interface. Les écrans n'effectuent aucun calcul d'argent : ils appellent `budget_engine`, puis `BudgetRepository`.

**Tech Stack:** Flutter 3.50, Material 3, `flutter_riverpod` 3.5, `flutter_secure_storage` 11.2, `path_provider` 2.1, `intl`, `uuid` 4.7, et les modules `budget_engine` et `budget_storage`.

**Spec:** `docs/PRD.md`, sections 3, 4, 9.1 à 9.4, 10 et 11.

## Global Constraints

- Aucun accès réseau : la version publiée ne demande pas la permission `INTERNET`.
- « Aucun compte, numéro ou e-mail n'est demandé. »
- « Une dépense courante demande au plus 3 gestes en plus des chiffres. »
- « Taille de texte système respectée, contrastes AA, aucune information portée par la seule couleur. »
- Montants : `int`, affichés comme `1 300 F`, avec des espaces insécables.
- Interface en français, tutoiement, sans reproche : « Il manque 2 000 F », jamais « Tu as trop dépensé ».
- Aucun calcul d'argent dans un widget. Aucun montant, nom ou note dans un `print` ou une erreur affichée.
- Seul `lib/core/today.dart` lit l'horloge.
- Identifiants de code et messages de commit en anglais. Les commandes `flutter` se lancent depuis `app`.

## Prérequis

- Les outils en ligne de commande Android manquent (`flutter doctor`). Dans Android Studio : *SDK Manager > SDK Tools > Android SDK Command-line Tools*, puis `flutter doctor --android-licenses`.
- Un téléphone Android branché, débogage USB activé. À défaut, l'émulateur `Medium_Phone` permet d'avancer, mais les mesures de la tâche 1 restent à faire sur un vrai téléphone.

## Décisions prises dans ce plan

1. **Nom provisoire :** `Milego`, identifiant `com.devsyril.milego`. L'identifiant peut changer jusqu'à la première publication, pas après.
2. **Au démarrage, chaque enveloppe reçoit un montant fixe par mois.** C'est plus simple à imaginer qu'un pourcentage, qui reste disponible en modifiant l'enveloppe. La cotisation prévue devient le montant fixe du projet.
3. **Trois onglets :** Accueil, Enveloppes, Historique. L'onglet Projet, « Je peux me l'offrir ? » et la carte du coach arrivent au lot 4. L'accueil montre déjà la date d'arrivée du projet.
4. **Pas de date future** pour une dépense ou un revenu : l'argent serait compté comme disponible.
5. **L'écran d'export et d'import va au lot 5.** Si la base est illisible, le lot 3 propose de réessayer ou de repartir de zéro en gardant l'ancien fichier de côté.
6. **La mesure du temps de saisie passe au lot 5**, avec l'écran de statistiques : aucun testeur n'utilise l'appli avant.

## Review Focus

1. **Double appui rapide sur une enveloppe** : une seule dépense enregistrée (tâche 5).
2. **Appli laissée ouverte après minuit, ou rouverte le lendemain** : la date, le rythme et les fins de période se mettent à jour (tâche 3).
3. **Clé perdue ou base abîmée** : aucun fichier effacé sans accord (tâche 3).
4. **Texte agrandi à 200 % sur un petit écran** : tout reste lisible et accessible (tâches 5 à 9).
5. **Répartition modifiée au-delà de l'argent disponible** : confirmation impossible, avec le montant en trop (tâche 8).

## Fichiers

Dans `app/lib/` ; chaque fichier de logique a son test au même chemin sous `app/test/`.

| Fichier | Responsabilité |
|---|---|
| `main.dart`, `app.dart` | Lancement, thème, langue, choix du premier écran |
| `core/money.dart`, `core/dates.dart` | Mise en forme et lecture |
| `core/today.dart` | Date du jour et ses changements |
| `core/theme.dart` | Thèmes clair et sombre |
| `core/amount_pad.dart` | Pavé numérique partagé |
| `data/key_store.dart` | Clé de la base dans le coffre Android |
| `data/launcher.dart` | Ouverture, clôture des périodes, cas d'erreur |
| `data/providers.dart` | Providers partagés |
| `features/setup/` | Démarrage |
| `features/entry/` | Saisie, modification, dépassement |
| `features/home/` | Accueil |
| `features/envelopes/` | Liste, détail, édition, déplacement |
| `features/income/` | Revenu et répartition |
| `features/history/` | Historique |
| `features/settings/` | Réglages |

**Tests d'écran.** `app/test/support.dart` fournit `pumpApp(tester, {BudgetSnapshot? snapshot, Day? today, double textScale = 1, Size size = const Size(360, 640)})`. Il utilise un vrai `BudgetRepository` sur `NativeDatabase.memory()` et une date fixe. La base est fermée à la fin de chaque test.

---

### Task 1: Appli minimale et base chiffrée sur téléphone

**Files:** Create: `app/` (par `flutter create`), `app/lib/data/key_store.dart`, `app/android/app/src/main/res/xml/data_extraction_rules.xml`, `app/integration_test/storage_test.dart` ; Modify: `pubspec.yaml` (racine), `.gitignore`, `app/android/app/src/main/AndroidManifest.xml`

**Interfaces:**
- Produces:

```dart
abstract interface class DatabaseKeyStore {
  Future<String?> read();
  Future<void> write(String key);
}
final class SecureKeyStore implements DatabaseKeyStore {}  // flutter_secure_storage, entrée 'database_key'
```

- [ ] **Step 1: Vérifier les prérequis.** Run: `flutter doctor && flutter devices`. Expected: chaîne Android sans erreur et un appareil Android.
- [ ] **Step 2: Créer l'appli.** `flutter create --platforms=android --org com.devsyril --project-name milego app`. Ajouter `app` à l'espace de travail et `resolution: workspace` à son `pubspec.yaml`, puis les dépendances.
- [ ] **Step 3: Fermer les sorties de données.** Dans le manifeste principal : `android:allowBackup="false"` et `android:dataExtractionRules`, qui exclut tout de la sauvegarde cloud **et** du transfert entre appareils.
- [ ] **Step 4: Écrire le test d'intégration** `storage_test.dart` : générer une clé, l'écrire et la relire avec `SecureKeyStore`, créer la base, enregistrer 5 000 mouvements, rouvrir et comparer le total. Vérifier que le fichier ne contient pas `SQLite format`. Afficher trois durées : ouverture et chargement, export, import.
- [ ] **Step 5:** Run: `flutter test integration_test/storage_test.dart -d <appareil>`. Expected: PASS. Noter les durées et le modèle dans la feuille de route. Au-delà d'une seconde pour l'ouverture et le chargement, s'arrêter et le signaler : le PRD demande moins de 2 secondes pour tout le lancement.
- [ ] **Step 6: Vérifier la version publiée.** Run: `flutter build apk --release`, puis `aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk` (dans `build-tools` du SDK). Expected: pas de `android.permission.INTERNET`. Noter la taille de l'APK.
- [ ] **Step 7: Commit** `feat(app): open the encrypted database on Android`

---

### Task 2: Mise en forme, date du jour et thème

**Files:** Create: `core/money.dart`, `core/dates.dart`, `core/today.dart`, `core/theme.dart`, `core/amount_pad.dart`

**Interfaces:**
- Produces:

```dart
String formatFrancs(int amount);                  // '1 300 F', '-2 000 F'
String formatDay(Day d, {required Day today});    // 'aujourd'hui', 'hier', '14 mai', '14 mai 2028'
final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);
ThemeData buildTheme(Brightness brightness);
class AmountPad extends StatelessWidget {         // touches 0-9, 000, effacer
  const AmountPad({required int value, required ValueChanged<int> onChanged});
}
const maxAmount = 999999999;
```

- Le séparateur est l'espace fine insécable (U+202F), y compris avant `F`.
- `TodayNotifier` se met à jour à la reprise de l'appli et par un minuteur réglé sur le prochain minuit. Il reçoit l'horloge par `clockProvider`, remplaçable en test.
- Thème Material 3, couleur de base `0xFF0B6B4F`, chiffres à largeur fixe pour les montants. Un état d'alerte associe toujours une icône et un texte.
- `AmountPad` ignore un chiffre qui dépasserait `maxAmount`.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| `formatFrancs` de 0, 800, 1300, 1234567, −2000 | `0 F`, `800 F`, `1 300 F`, `1 234 567 F`, `-2 000 F`, avec U+202F |
| `formatDay` du jour, de la veille, du 14 mai, de l'année suivante | `aujourd'hui`, `hier`, `14 mai`, `14 mai 2028` |
| minuit passe, appli ouverte | `todayProvider` donne le lendemain |
| retour au premier plan trois jours plus tard | la nouvelle date |
| pavé : 1, 2, 000, effacer | 1, 12, 12000, 1200 |
| pavé à `maxAmount`, puis 1 | valeur inchangée |

- [ ] **Step 2:** Run: `flutter test test/core`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && flutter analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): add formatting, current day and theme`

---

### Task 3: Lancement et cas d'erreur

**Files:** Create: `data/launcher.dart`, `data/providers.dart`, `features/setup/recovery_screen.dart`, `test/support.dart` ; Modify: `main.dart`, `app.dart`

**Interfaces:**
- Consumes: `DatabaseKeyStore`, `openBudgetDatabase`, `BudgetRepository.closeEndedPeriods`
- Produces:

```dart
sealed class LaunchResult {}
final class LaunchReady extends LaunchResult { final BudgetRepository repository; }
final class LaunchUnreadable extends LaunchResult {}       // clé absente ou erronée, base abîmée
Future<LaunchResult> launch({required File file, required DatabaseKeyStore keys});
Future<void> setAsideDatabase(File file, Day today);       // renomme en budget-<date>.unreadable.db
bool isSuspiciousJump(Day? closedThrough, Day today);      // plus de 62 jours d'écart
final repositoryProvider = Provider<BudgetRepository>(...); // remplacé après le lancement
final snapshotProvider = StreamProvider<BudgetSnapshot>(...);
final newIdProvider = Provider<NewId>(...);                // uuid v4
```

**Règles**
- Sans fichier : réutiliser la clé rangée ou en créer une, et la ranger **avant** de créer la base.
- Fichier présent sans clé, `WrongKeyException` ou `DatabaseException` 11 : `LaunchUnreadable`. Aucun fichier n'est modifié et aucune clé n'est créée.
- L'écran d'erreur propose « Réessayer » et « Repartir de zéro ». Le second demande confirmation et met l'ancien fichier de côté sans l'effacer.
- `closeEndedPeriods` est appelé au lancement et à chaque changement de `todayProvider`. Si `isSuspiciousJump`, demander d'abord « Nous sommes bien le 3 janvier 2030 ? ». En cas de refus, ne rien clôturer.
- Aucune enveloppe et aucun mouvement : ouvrir le démarrage. Sinon, l'accueil.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| premier lancement, puis second | clé rangée, même clé, `LaunchReady` |
| le coffre échoue à l'écriture | l'erreur remonte et aucun fichier n'est créé |
| fichier présent, coffre vide | `LaunchUnreadable`, fichier inchangé, coffre toujours vide |
| fichier présent, autre clé | `LaunchUnreadable`, fichier inchangé |
| « Repartir de zéro », puis confirmer | nouvel écran de démarrage, ancien fichier présent sous son nouveau nom |
| passage du 30 avril au 1er mai, appli ouverte, loisirs « verser au projet » à 4 000 F | une clôture de 4 000 F |
| saut de 62 jours, puis de 63 | pas de question, puis question |

- [ ] **Step 2:** Run: `flutter test test/data`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && flutter analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): launch safely and close ended periods`

---

### Task 4: Démarrage

**Files:** Create: `features/setup/setup_plan.dart`, `features/setup/setup_screen.dart` ; Modify: `packages/budget_engine/lib/src/operations.dart`, `packages/budget_storage/lib/src/repository.dart` ; Test: aussi `packages/budget_engine/test/operations_test.dart` et `packages/budget_storage/test/entities_test.dart`

**Interfaces:**
- Produces:

```dart
// budget_engine : l'argent de départ est réparti comme un revenu
List<Movement> openBudget({required int available, Map<Pocket, int> amounts = const {},
    required Day on, required NewId newId});
// budget_storage : tout le démarrage en une transaction
Future<void> startBudget({required List<Movement> movements,
    required List<Envelope> envelopes, Project? project});
// app
final class EnvelopeTemplate { final String name; final bool essential; final EnvelopeType type; }
const envelopeTemplates = <EnvelopeTemplate>[...];
final class SetupPlan {
  final int available; final Map<EnvelopeTemplate, int?> envelopes; // montant mensuel facultatif
  final String? projectName; final int? projectTarget; final int? projectMonthly;
  AllocationProposal proposal(Day today);
}
```

| Modèle | Essentielle | Type |
|---|---|---|
| Alimentation | oui | au fil des jours |
| Transport | non | au fil des jours |
| Loyer | oui | paiement unique |
| Santé | oui | au fil des jours |
| Communication | non | au fil des jours |
| Famille | non | au fil des jours |
| Loisirs | non | au fil des jours |

**Écrans**, un par étape, avec retour possible sans perte :
1. « Combien d'argent as-tu aujourd'hui ? » Zéro est accepté.
2. « Où va ton argent ? » Modèles à cocher, montant par mois facultatif, enveloppe personnalisée. Au moins une enveloppe.
3. « Tu économises pour quoi ? » Nom, montant, cotisation par mois. « Plus tard » passe l'étape.
4. « Voici ta répartition. » Résultat de `proposeAllocation` et ce qui reste à répartir. « Commencer » enregistre tout.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| moteur : `openBudget` 100 000 avec loyer 40 000 | une ouverture et une `allocation`, même `operationId`, À répartir 60 000 |
| moteur : `amounts` supérieur à `available` | `ArgumentError` |
| `startBudget` avec deux enveloppes de même identifiant | erreur, base toujours vide |
| parcours complet : 100 000 F, loyer 40 000, alimentation 30 000, moto 500 000 à 20 000 par mois | accueil affiché, À répartir `10 000 F`, projet à 20 000 F |
| argent insuffisant : 50 000 F | loyer 40 000, alimentation 10 000 |
| « Plus tard » au projet | aucun projet, accueil affiché |
| 0 F et une enveloppe sans montant | accueil affiché, aucun mouvement |
| aucune enveloppe cochée | « Continuer » inactif |
| retour à l'étape 1 | les choix sont conservés |

- [ ] **Step 2:** Run: `flutter test test/features/setup`, et `dart test` dans les deux modules. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: les mêmes, puis `flutter analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): set up a budget in four steps`

---

### Task 5: Saisir une dépense et couvrir un dépassement

**Files:** Create: `features/entry/entry_order.dart`, `features/entry/entry_screen.dart`, `features/entry/overspend.dart`, `features/entry/overspend_sheet.dart`

**Interfaces:**
- Consumes: `spend`, `move`, `envelopeAvailable`, `dailyPace`, `ProjectForecast.daysLost`, `BudgetRepository.record`, `undoOperation`, `replaceMovement`
- Produces:

```dart
List<Envelope> envelopesByUse(BudgetSnapshot s, Day today); // dépenses des 30 derniers jours, puis position
final class CoverSource { final Pocket pocket; final String name; final int amount; final int? projectDelayDays; }
List<CoverSource> coverSources(BudgetSnapshot s, Envelope overspent, Day today);
class EntryScreen extends ConsumerStatefulWidget { const EntryScreen({Movement? editing}); }
Future<void> showOverspendSheet(BuildContext context, Envelope envelope);
```

**Saisie.** Le bouton `+` ouvre le pavé. Toucher une enveloppe enregistre et ferme : un geste pour ouvrir, un pour enregistrer. « Détails » déplie la note et la date, limitée à aujourd'hui. Les enveloppes sont inactives tant que le montant est nul.

**Après l'enregistrement.** Un message montre l'effet et « Annuler » pendant 6 secondes : « Alimentation : 1 200 F par jour jusqu'au 31. » Pour un paiement unique : « Loyer : il reste 5 000 F. »

**Dépassement.** Si `envelopeAvailable` devient négatif, la feuille « Il manque 2 000 F dans Loisirs » propose chaque source avec ce qu'elle peut couvrir, au plus le manque :
- « À répartir », les autres enveloppes selon `envelopeAvailable`, les réserves, puis le projet ;
- le projet affiche « ton projet recule de 2 jours » avant la confirmation ;
- si une source ne suffit pas, la feuille reste ouverte avec le manque restant ;
- « Plus tard » ferme, et l'enveloppe reste signalée.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| ordre : transport utilisé 5 fois, alimentation 2 fois, loisirs jamais | transport, alimentation, loisirs |
| une dépense vieille de 31 jours | ne compte plus dans l'ordre |
| `+`, 1, 5, 0, 0, Transport | une dépense de 1 500 F datée d'aujourd'hui, retour à l'accueil |
| deux appuis rapides sur Transport | une seule dépense |
| « Annuler » | plus aucune dépense |
| montant nul | enveloppes inactives |
| « Détails » : note et hier | enregistrées |
| dépense de 5 000 F sur loisirs à 3 000 F | feuille « Il manque 2 000 F dans Loisirs » |
| couvrir avec À répartir à 500 F, puis transport | deux transferts, 500 et 1 500 F, puis feuille fermée |
| couvrir avec le projet au rythme de 1 000 F par jour | « recule de 2 jours » visible avant la confirmation |
| « Plus tard » | loisirs à −2 000 F, signalé sur l'accueil |
| modification d'une dépense de 1 500 à 1 000 F | même identifiant, soldes recalculés |
| texte à 200 %, écran 360 × 640 | aucun débordement, pavé et enveloppes atteignables |

- [ ] **Step 2:** Run: `flutter test test/features/entry`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** Un indicateur `_saving` bloque les appuis pendant l'enregistrement.
- [ ] **Step 4:** Run: `flutter test && flutter analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): record expenses and cover overspending`

---

### Task 6: Accueil

**Files:** Create: `features/home/home_view.dart`, `features/home/home_screen.dart` ; Modify: `app.dart`

**Interfaces:**
- Consumes: `forecastProject`, `evaluateRules`, `envelopeAvailable`, `dailyPace`
- Produces:

```dart
enum EnvelopeFlag { none, fast, overspent }
final class EnvelopeLine { final Envelope envelope; final int available; final int? pace; final EnvelopeFlag flag; }
final class ProjectCard { final String name; final ForecastStatus status; final Day? arrival;
  final bool usesPlannedRate; final int percent; }           // 0 à 100, arrondi à l'inférieur
final class HomeView { final ProjectCard? project; final int unallocated; final List<EnvelopeLine> envelopes; }
HomeView homeViewOf(BudgetSnapshot s, Day today);
```

- `fast` reprend la règle `fastEnvelope` du moteur : l'écran ne la recalcule pas.
- `usesPlannedRate` affiche « Estimation selon ta cotisation prévue », car la date peut être optimiste les trois premiers mois. Ajouter pour cela `bool get isPlanned` à `Rate` dans le moteur.
- Textes d'état : « Arrivée estimée : 14 mai », « Projet à l'arrêt », « Objectif atteint », « En pause ».
- Ligne d'enveloppe : `1 300 F/jour`, ou `40 000 F` pour un paiement unique, « part vite » ou « il manque 2 000 F » avec une icône. Un rythme nul avec de l'argent restant affiche le solde, pas `0 F/jour`.
- Toucher « il manque » ouvre la feuille de dépassement. Toucher « À répartir » propose de déplacer de l'argent, ou d'ajouter un revenu s'il est vide.
- Boutons : `+` pour une dépense, « Argent reçu » pour un revenu, réglages en haut.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| enveloppe à 12 000 F, 9 jours restants | `1 300 F/jour` |
| loyer à 40 000 F | `40 000 F`, sans « /jour » |
| 500 F pour 9 jours | `500 F` |
| loisirs à −2 000 F | « il manque 2 000 F », avec icône, toucher ouvre la feuille |
| 16 000 F sur 30 000 F dépensés au 10 avril | « part vite » |
| projet de 40 jours | date et « Estimation selon ta cotisation prévue » |
| projet de 4 mois | date sans cette mention |
| aucun projet | « Créer un projet », pas de carte vide |
| dépense enregistrée | la ligne change sans recharger |
| texte à 200 %, clair et sombre | aucun débordement ; `textContrastGuideline`, `androidTapTargetGuideline` et `labeledTapTargetGuideline` respectés |

- [ ] **Step 2:** Run: `flutter test test/features/home`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** « Créer un projet » réutilise l'étape 3 du démarrage.
- [ ] **Step 4:** Run: `flutter test && flutter analyze`, et `dart test` dans `budget_engine`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): show the home screen`

---

### Task 7: Enveloppes

**Files:** Create: `features/envelopes/envelopes_screen.dart`, `features/envelopes/envelope_screen.dart`, `features/envelopes/envelope_form.dart`, `features/envelopes/move_money_screen.dart` ; Modify: `packages/budget_storage/lib/src/repository.dart`

**Interfaces:**
- Consumes: `saveEnvelope`, `archiveEnvelope`, `move`
- Produces: `class MoveMoneyScreen { const MoveMoneyScreen({Pocket? from, Pocket? to, int? amount}); }` ; `Future<void> reorderEnvelopes(List<String> ids)` sur `BudgetRepository`.

**Règles**
- Le formulaire montre d'abord le nom, l'usage (au fil des jours ou paiement unique) et le montant. « Plus d'options » contient la période, essentielle, le pourcentage et la fin de période.
- Le libellé suit la période : « par mois » ou « par semaine ».
- Si les pourcentages dépassent 100 %, projet compris : « Il reste 20 % à attribuer », et l'enregistrement est impossible.
- Archiver une enveloppe non vide propose d'abord de déplacer son solde. Archiver termine aussi son défi actif, avec l'état `dismissed`, dans la même transaction.
- `MoveMoneyScreen` ne propose que des sources positives. Depuis le projet, il montre le retard avant la confirmation.
- Vers le projet, si `repayable` est positif : « Est-ce un remboursement ? », avec `repayProject` en cas de oui. Si le montant dépasse ce qui a été retiré, seule cette part est un remboursement, le reste est une cotisation, le tout dans la même opération.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| créer « Cadeaux », 10 000 F par mois | visible dans la liste, en dernier |
| passer Transport en hebdomadaire | libellé « par semaine » |
| pourcentages à 80 %, puis saisie de 30 % | « Il reste 20 % à attribuer », enregistrement inactif |
| réordonner | ordre conservé après rechargement |
| archiver avec 500 F | proposition de déplacer 500 F, puis enveloppe archivée |
| archiver loisirs avec un défi actif | plus de défi actif |
| déplacer 2 000 F du projet vers alimentation | retard affiché, puis transfert |
| remettre 3 000 F après un retrait de 2 000 F, réponse oui | 2 000 F en remboursement et 1 000 F en cotisation |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/envelopes` et `dart test` dans `budget_storage`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** Pour la même opération, ajouter à `repayProject` le paramètre facultatif `int contribution = 0`.
- [ ] **Step 4:** Run: les mêmes, puis `flutter analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): manage envelopes and move money`

---

### Task 8: Revenus et répartition

**Files:** Create: `features/income/income_draft.dart`, `features/income/income_screen.dart`

**Interfaces:**
- Consumes: `proposeAllocation`, `canFundNextMonth`, `nextBudgetMonth`, `receiveIncome`
- Produces:

```dart
final class IncomeDraft {
  IncomeDraft.propose(BudgetSnapshot s, {required int income, required Day today, bool forNextMonth = false});
  final int income; final Map<Pocket, int> amounts;
  int get unallocatedAfter;
  int get excess;                                 // montant en trop, 0 si la répartition est possible
  IncomeDraft withAmount(Pocket pocket, int amount);
}
```

**Écran.** Montant, puis répartition proposée avec un montant modifiable par ligne et « À répartir » recalculé en bas. Une ligne à zéro reste visible pour pouvoir la remplir. Dans les 5 derniers jours du mois budgétaire : « Cet argent est pour quel mois ? », avec les deux mois nommés ; changer de réponse recalcule la proposition. Si une enveloppe est à découvert après l'enregistrement, l'accueil continue de le signaler.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| 150 000 F, loyer 40 000, alimentation 50 %, projet 20 %, sans réserve | 40 000, 55 000, 22 000 ; À répartir 33 000 |
| loyer modifié à 50 000 | les autres lignes ne bougent pas, À répartir 23 000 |
| montants supérieurs de 1 000 F au disponible | `excess` 1 000, « 1 000 F en trop », confirmation inactive |
| À répartir à −3 000 et revenu de 10 000 | proposition calculée sur 7 000 |
| 29 avril, « mai » choisi | mouvements avec `fundsFrom` au 1er mai |
| 10 avril | la question du mois n'apparaît pas |
| confirmation, puis « Annuler » | revenu et répartition supprimés ensemble |
| double appui sur « Confirmer » | un seul revenu |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/income`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** `excess` = somme des montants − (`income` + solde de « À répartir »), minimum 0.
- [ ] **Step 4:** Run: `flutter test && flutter analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): receive and allocate income`

---

### Task 9: Historique, réglages et vérification du lot

**Files:** Create: `features/history/history_view.dart`, `features/history/history_screen.dart`, `features/settings/settings_screen.dart`, `app/integration_test/daily_test.dart` ; Modify: `docs/superpowers/plans/2026-12-30-v1-feuille-de-route.md`

**Interfaces:**
- Produces:

```dart
final class HistoryEntry { final String operationId; final Day date; final String title;
  final String? note; final int amount; final Movement? editable; final bool removable; }
List<HistoryEntry> historyOf(BudgetSnapshot s);   // une ligne par opération, la plus récente d'abord
```

**Règles**
- Une opération est une seule ligne : un achat complété par le projet, un revenu et sa répartition.
- Une dépense seule se modifie et se supprime. Un revenu ou un déplacement se supprime. Une clôture de période et l'ouverture du budget ne se suppriment pas.
- Une suppression s'annule pendant 6 secondes : réenregistrer les mêmes mouvements.
- Une enveloppe archivée garde son nom.
- Après la modification ou la suppression, un nouveau dépassement ouvre la feuille de la tâche 5. C'est aussi le cas d'une dépense ajoutée dans un mois déjà clôturé.
- Réglages : jour de début du mois, puis « Tout supprimer », qui demande de taper `SUPPRIMER` et ramène au démarrage.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| revenu réparti en 3 | une ligne, du montant du revenu |
| dépense d'une enveloppe archivée | son nom est affiché |
| clôture de période | visible, sans action de suppression |
| supprimer une dépense, puis « Annuler » | même contenu, même identifiant |
| supprimer un revenu déjà dépensé | l'enveloppe à découvert est signalée |
| 5 000 mouvements | la liste s'affiche, seules les lignes visibles sont construites |
| jour de début passé à 25 | les jours restants changent sur l'accueil |
| « Tout supprimer » sans le mot exact, puis avec | bouton inactif, puis écran de démarrage et base vide |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/history test/features/settings`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && flutter analyze`. Expected: PASS.
- [ ] **Step 5: Parcours sur téléphone.** `daily_test.dart` : démarrage, dépense, dépassement couvert, revenu, fermeture, réouverture, mêmes soldes. Run: `flutter test integration_test -d <appareil>`. Expected: PASS.
- [ ] **Step 6: Vérifications finales.**
  - `dart test` dans `budget_engine` et `budget_storage`. Expected: PASS.
  - `grep -rn 'DateTime.now' app/lib`. Expected: seulement `core/today.dart`.
  - Permissions de l'APK publié, comme à la tâche 1. Expected: pas d'`INTERNET`.
  - Essai manuel en mode avion, chronométré : démarrage en moins de 3 minutes.
- [ ] **Step 7: Mettre à jour la feuille de route** et retirer les points réglés par ce lot.
- [ ] **Step 8: Commit** `feat(app): add history and settings`
