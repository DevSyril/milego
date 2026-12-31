# Projets vivants — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Donner à chaque projet une description, des photos et vidéos, un calendrier d'avancement et des suspensions datées, et parcourir les projets en carrousel.

**Architecture:** Le moteur reçoit les suspensions et en déduit tout à partir de la date du jour : aucun travail programmé ne « réveille » un projet. La base passe au schéma 5 ; les fichiers des médias vivent hors de la base et seules leurs fiches y sont. Des fonctions pures transforment le `BudgetSnapshot` en vues, comme dans le reste de l'app.

**Tech Stack:** Flutter 3.50, Riverpod, Drift, plus `image_picker` ^1.2.4 et `video_player` ^2.14.1.

**Spec:** `docs/superpowers/specs/2026-12-31-projets-vivants-design.md`

## Global Constraints

- Ni `INTERNET`, ni permission de stockage ou de médias dans l'APK publié.
- Montants entiers en francs, tutoiement sans reproche, aucun calcul d'argent dans un widget, aucun montant dans une erreur. L'horloge n'est lue que par `core/today.dart`.
- Texte à 200 % sur 360 × 640 sans débordement ; aucune information portée par la seule couleur ; animations coupées si `Motion.isReduced`.
- Toute modification de la base passe par une migration testée. Une ancienne sauvegarde s'importe toujours.
- 3 projets actifs au plus (`maxActiveProjects`), suspendus compris. 10 médias au plus par projet.
- Ne jamais lancer de test sur `com.devsyril.milego`, seulement sur `com.devsyril.milego.dev`.
- `app/lib/features/envelopes/archive_pocket.dart` a une modification de l'utilisateur non enregistrée : ne pas l'écraser. Pour la tâche 7, n'ajouter à l'index que nos lignes.
- Icônes : seulement celles de `MilegoIcons`. `calendar`, `play`, `pause`, `plus`, `trash2`, `arrowLeft`, `chevronRight` existent ; la flèche « précédent » est `chevronRight` retournée.

## Commandes de vérification

La suite de l'app prend environ 6 min d'un bloc. À la fin de chaque tâche, lancer **en même temps** :

```bash
(cd packages/budget_engine && dart test)
(cd packages/budget_storage && dart test)
(cd app && flutter test --no-pub --total-shards 2 --shard-index 0)
(cd app && flutter test --no-pub --total-shards 2 --shard-index 1)
```

Pas plus de deux parts : la machine a 4 cœurs. Si une part échoue pour une raison d'outil (verrou, fichier de build), relancer cette part seule avant de conclure. Pendant une tâche, lancer seulement le fichier de test concerné. Puis `dart analyze` à la racine : `No issues found!`.

## Décisions prises dans ce plan

1. **Principal suspendu :** le plus ancien projet actif non suspendu le remplace le temps de l'arrêt (accueil, coach, restes d'enveloppes, défis). Le réglage enregistré ne change pas : il redevient donc principal tout seul. S'il n'y en a pas d'autre, il reste affiché, et les restes vont dans « À répartir ».
2. **Une seule suspension en cours ou à venir** par projet. Les anciennes restent dans le calendrier.
3. **À la reprise**, le projet repart comme un projet neuf, règle actuelle du PRD 9.6. Pendant l'arrêt, la date utilise donc la cotisation prévue ; sans cotisation prévue, il n'y a pas de date.
4. **Mettre en pause sans date** met fin à la suspension. Terminer ou archiver aussi.
5. **Photos** réduites à 1600 px, qualité 80. **Vidéos** de 100 Mo au plus. **Description** de 500 caractères au plus.
6. **Sauvegarde** limitée à 64 Mo (20 aujourd'hui). Au-delà, l'export le dit au lieu de créer un fichier que l'app refuserait.
7. **Fichiers orphelins** effacés au lancement seulement, pour qu'« Annuler » marche toujours. « Tout effacer » les efface aussitôt.

## Review Focus

1. **App restée fermée pendant toute la suspension :** à l'ouverture, le projet est repris et les restes d'une période finie pendant l'arrêt sont dans « À répartir » (tâche 1).
2. **Annuler un import** alors que le budget remplacé avait des photos : elles sont toujours là (tâche 5).
3. **Sauvegarde piégée** dont l'identifiant de photo est un chemin (`../budget.db`) : refusée, rien n'est écrit (tâche 3).
4. **Fichier de photo absent ou illisible :** une case neutre, jamais d'erreur rouge, et l'export réussit sans elle (tâches 5 et 7).
5. **Projet dont l'arrivée est dans 30 ans, ou sans date :** le calendrier s'ouvre sur aujourd'hui et reste fluide (tâche 6).

## Fichiers

| Fichier | Responsabilité |
|---|---|
| `packages/budget_engine/lib/src/models.dart` | `Suspension`, champs et transitions de `Project` |
| `packages/budget_engine/lib/src/project_forecast.dart` | Date d'arrivée qui tient compte de l'arrêt |
| `packages/budget_storage/lib/src/{database,mappers,snapshot,snapshot_json,repository,backup}.dart` | Schéma 5, fiches des médias, photos dans la sauvegarde |
| `app/lib/data/media_files.dart` | Fichiers des médias, choix dans la galerie, nettoyage |
| `app/lib/features/project/project_carousel.dart` | Carrousel et points |
| `app/lib/features/project/project_card_face.dart` | Une carte : couverture et avancement |
| `app/lib/features/project/calendar_view.dart` | Événements par jour, fonction pure |
| `app/lib/features/project/project_calendar.dart` | Calendrier par mois |
| `app/lib/features/project/project_media.dart` | Grille, ajout, affichage en grand |
| `app/lib/features/project/suspend_screen.dart` | Choix des deux dates |

---

### Task 1: Suspensions dans le moteur

**Files:** Modify: `packages/budget_engine/lib/src/{models,project_forecast,allocation,operations,coach}.dart` ; Test: `packages/budget_engine/test/suspension_test.dart`

**Interfaces — Produces:**

```dart
/// From [start], until the day the project starts again.
final class Suspension { Suspension(this.start, this.until); final Day start; final Day until;
  bool contains(Day day); int get days; }            // until exclu ; until > start sinon ArgumentError

// Project
final String description;                            // '' par défaut, 500 caractères au plus sinon ArgumentError
final List<Suspension> suspensions;                  // triées, sans chevauchement sinon ArgumentError
Suspension? suspensionOn(Day today);                 // en cours, sinon à venir, sinon null
bool isSuspendedOn(Day day);
bool isRunningOn(Day day);                           // isActive && !isSuspendedOn
Day activeSinceOn(Day today);                        // remplace activeSince
Project suspend(Day start, Day until, {required Day today}); // remplace celle en cours ou à venir
Project endSuspension(Day today);
Project pause(Day today);                            // endSuspension + paused
Project resume(Day today);                           // active + resumedOn
// copyWith gagne description et suspensions

enum ForecastStatus { onTrack, stalled, reached, inactive, suspended }
// ProjectForecast
Day? arrivalOf(int missing);                         // jour où [missing] francs de plus sont réunis
```

- [ ] **Step 1: Écrire les tests.** Projet : objectif 100 000, 30 000 prévus par mois (30 jours), créé le 1er avril 2027, 40 000 déjà réunis le 1er avril (reste 60 jours), aujourd'hui 10 avril.

| Cas | Attendu |
|---|---|
| `Suspension(d, d)` ; deux suspensions qui se chevauchent ; description de 501 caractères | `ArgumentError` |
| suspendu du 10 avril au 10 mai, le 9 mai puis le 10 mai | `isSuspendedOn` vrai puis faux ; `isActive` toujours vrai |
| prévision pendant cet arrêt | `suspended`, arrivée = 10 mai + 60 jours |
| prévision, suspension à venir du 20 avril au 20 mai (30 jours) | `onTrack`, arrivée = 10 avril + 90 jours |
| suspension à venir qui commence après l'arrivée | arrivée inchangée |
| suspendu, cotisation prévue 0 | `suspended`, arrivée `null` |
| suspendu, objectif réuni | `reached` |
| `daysLost(30000)` pendant l'arrêt | 30 |
| `daysLost` d'un retrait qui repousse l'arrivée au-delà d'une suspension à venir de 30 jours | jours du retrait + 30 |
| 40 jours d'arrêt sans cotisation, vu le lendemain de la reprise | `onTrack`, pas `stalled` ; `activeSinceOn` = jour de reprise |
| `endSuspension` le 20 avril, commencée le 10 ; le jour même du début ; avant le début | raccourcie au 20 avril ; retirée ; retirée |
| `suspend` avec un début avant aujourd'hui | `ArgumentError` |
| nouvelle suspension après une ancienne finie | les deux sont gardées |
| `pause` pendant une suspension, puis `resume` le lendemain | suspendu : non ; `resumedOn` = ce lendemain |
| `proposeAllocation` pendant l'arrêt, montant fixe puis pourcentage | aucun montant pour le projet, le reste non réparti |
| idem avec `forNextMonth`, reprise avant le mois prochain | le projet reçoit sa part |
| `closePeriods`, reste vers le projet, période finie pendant l'arrêt, `today` après la reprise | versé à `unallocated` |
| même cas, période finie avant l'arrêt | versé au projet |
| `evaluateRules` pendant l'arrêt | ni `stalledProject`, ni `likelyLeftover` |

- [ ] **Step 2:** Run: `dart test test/suspension_test.dart`. Expected: échec de compilation, `Suspension` inconnu.
- [ ] **Step 3: Implémenter.** Remplacer `isActive` par `isRunningOn` : dans `proposeAllocation` avec la date `from`, dans `closePeriods` avec la date `end`, dans `evaluateRules` avec `today`. Dans la prévision, un nombre de jours de cotisation devient une date ainsi :

```dart
/// The day reached after [days] days of saving, suspensions skipped.
Day _after(Project p, Day today, int days) {
  var day = today;
  var left = days;
  for (final s in p.suspensions) {
    if (s.until <= day) continue;
    final before = s.start > day ? s.start.daysSince(day) : 0;
    if (left <= before) break;
    left -= before;
    day = s.until;
  }
  return day.addDays(left);
}
```

`arrival`, `arrivalOf`, `daysLost` et `daysGained` passent tous par elle : `daysLost` est l'écart entre deux dates, pas entre deux nombres de jours. Pendant l'arrêt, le rythme est la cotisation prévue.

- [ ] **Step 4:** Run: `dart test`. Expected: tout passe, les 188 tests existants compris.
- [ ] **Step 5: Commit** `feat(engine): suspend a project between two days`

### Task 2: Schéma 5

**Files:** Modify: `packages/budget_storage/lib/src/{database,mappers,snapshot,snapshot_json,repository}.dart` et fichiers générés, `packages/budget_storage/test/{fixtures,migration_test,repository_test,entities_test}.dart` ; Create: `test/v4.db`, `drift_schemas/budget/drift_schema_v5.json`

**Interfaces — Consumes:** tâche 1. **Produces:**

```dart
enum MediaKind { photo, video }
final class ProjectMedia { ProjectMedia({required String id, required String projectId,
  required MediaKind kind, required int position}); }   // id : ^[A-Za-z0-9-]{1,64}$ sinon ArgumentError
const maxProjectMedia = 10;

// BudgetSnapshot
final List<ProjectMedia> media;                      // triés par projet puis position
List<ProjectMedia> mediaOf(String projectId);
List<Project> activeProjectsOn(Day today);           // en marche (principal d'abord), puis suspendus
Project? mainProjectOn(Day today);                   // décision 1
// BudgetRepository
Future<void> addMedia(String projectId, List<(String id, MediaKind kind)> added); // StateError au-delà de 10
Future<void> removeMedia(String id);
Future<void> restoreMedia(ProjectMedia m);           // à sa position
```

`activeProjects` et `mainProject` restent, sans date, pour ce qui est enregistré : place parmi les 3 et réglage.

- [ ] **Step 1: Créer `v4.db` avant tout changement de schéma :** écrire `fullSnapshot()` avec la clé `testKey` dans `test/v4.db`, comme les trois autres. Vérifier que `migration_test` relit ce fichier au schéma 4.
- [ ] **Step 2: Écrire les tests.**
  - `fullSnapshot({int schema = 5})` : pour le schéma 5, Moto a une description avec accent et emoji, deux suspensions, deux photos et une vidéo. `describe` les écrit toutes.
  - `migration_test` : schémas `[1, 2, 3, 4]` retrouvés à l'identique et validés au schéma 5. La migration interrompue utilise `ALTER TABLE projects ADD COLUMN description TEXT`.
  - `addMedia` : 10 acceptés, le 11e lève `StateError` et n'écrit rien. `removeMedia` puis `restoreMedia` rend le même ordre.
  - Principal suspendu, deux autres actifs : `mainProjectOn` = le plus ancien des autres ; après `until`, le principal d'origine ; `settings.mainProjectId` inchangé. Seul projet, suspendu : lui-même.
  - Trois projets dont un suspendu : un quatrième actif lève `StateError`.
  - `closeEndedPeriods` utilise `mainProjectOn(today)`.
- [ ] **Step 3:** Run: `dart test`. Expected: échec de compilation.
- [ ] **Step 4: Implémenter.** Tables `Suspensions(projectId, position, start, until)` sur le modèle de `Milestones`, et `ProjectMediaItems(id, projectId, kind, position)`. Colonne `projects.description`, texte, vide par défaut. Dans `from4To5`, créer les tables puis ajouter la colonne en dernier. Penser à `replaceAll`. Générer avec `dart run drift_dev make-migrations` puis `dart run build_runner build`.
- [ ] **Step 5: JSON.** `description`, `suspensions` et `media` sont facultatifs à la lecture. `_check` refuse un média d'un projet inconnu, un identifiant en double et plus de 10 médias par projet.
- [ ] **Step 6:** Run: `dart test`. Expected: tout passe.
- [ ] **Step 7: Commit** `feat(storage): keep descriptions, suspensions and media`

### Task 3: Photos dans la sauvegarde

**Files:** Modify: `packages/budget_storage/lib/src/backup.dart`, `packages/budget_storage/test/backup_test.dart`, `app/lib/data/backup_files.dart`, `app/lib/features/backup/{export_screen,import_screen,backup_view}.dart`, `app/test/support.dart`, `app/test/features/backup/backup_test.dart`

**Interfaces — Consumes:** tâche 2. **Produces:**

```dart
final class BackupContent { const BackupContent(this.budget, [this.photos = const {}]);
  final BudgetSnapshot budget; final Map<String, Uint8List> photos; }
Future<Uint8List> encodeBackup(BackupContent content, String password);
Future<BackupContent> decodeBackup(Uint8List bytes, String password);
// BackupCodec suit les mêmes types
const maxBackupBytes = 64 * 1024 * 1024;             // backup_files.dart
```

- [ ] **Step 1: Écrire les tests.**
  - Aller-retour avec deux photos et une vidéo : photos identiques octet par octet, fiche de la vidéo absente.
  - Une fiche de photo sans octets, et une photo d'un projet terminé ou archivé, ne sont pas écrites.
  - Une sauvegarde faite avant ce lot se lit, sans photo.
  - Identifiant `../budget.db` dans `media` ou `photos` : `BackupError.notABackup`. Photo sans fiche : ignorée.
  - Écran d'export : fichier de plus de 64 Mo, texte « Tes photos sont trop lourdes pour une sauvegarde. Retires-en quelques-unes. », `save` jamais appelé.
- [ ] **Step 2:** Run les deux fichiers de test. Expected: échec de compilation.
- [ ] **Step 3: Implémenter.** Clé `photos` (identifiant → base64) à côté du budget dans le contenu chiffré ; la version du format reste 1, car les anciennes apps ignorent les clés inconnues. L'écran d'export reçoit des photos vides jusqu'à la tâche 5.
- [ ] **Step 4:** Run les deux fichiers. Expected: tout passe.
- [ ] **Step 5: Commit** `feat(backup): carry the photos of the projects`

### Task 4: Suspendre un projet dans l'app

**Files:** Create: `app/lib/features/project/suspend_screen.dart`, `app/test/features/project/suspend_test.dart` ; Modify: `project_view.dart`, `project_tile.dart`, `project_details.dart`, `project_actions.dart`, `home_view.dart`, `coach/{advice_view,challenge_card,coach_card}.dart`, `income/{income_draft,income_screen}.dart`, `envelopes/move_money_screen.dart`, `afford/afford_view.dart`

**Interfaces — Consumes:** tâches 1 et 2. **Produces:**

```dart
class SuspendScreen extends ConsumerStatefulWidget { const SuspendScreen(this.project); } // Rises
List<Project> openProjects(BudgetSnapshot s, Day today);   // activeProjectsOn, puis en pause
Project? followedProject(BudgetSnapshot s, Day today);
String? projectNameIn(BudgetSnapshot s, Pocket? pocket, Day today);
// ProjectCard gagne : final Day? resumesOn;
```

- [ ] **Step 1: Écrire les tests** (`testDay` = 10 avril 2027) :
  - Projet › « Suspendre pour une période » : début « Aujourd'hui », reprise vide, bouton « Suspendre » inactif. Choisir le 10 mai : texte « Ton projet reprendra tout seul le 10 mai. », puis enregistrer.
  - La carte montre « Suspendu », « Reprend le 10 mai » et la date d'arrivée repoussée ; « Reprendre maintenant » remplace « Cotiser ».
  - `goTo` le 10 mai : « Cotiser » est revenu, sans aucune action.
  - Changer le début après la reprise vide la date de reprise.
  - Une suspension à venir s'affiche « Suspendu du 20 avril au 20 mai » et propose « Modifier la suspension » et « Annuler la suspension ».
  - Trois projets actifs dont un suspendu : « Nouveau projet » demande toujours d'en mettre un en pause.
  - Principal suspendu : l'accueil montre l'autre projet, puis de nouveau le principal après la reprise.
  - Revenu pendant l'arrêt : le projet n'est pas dans la répartition. Défi réussi sans projet en marche : pas de versement proposé.
  - « Mettre en pause » pendant une suspension : « En pause », sans date.
- [ ] **Step 2:** Run: `flutter test test/features/project/suspend_test.dart`. Expected: échec.
- [ ] **Step 3: Implémenter.** Remplacer partout dans `app/lib` : `mainProject` par `mainProjectOn(today)`, sauf dans la condition de « En faire le projet principal », qui compare au réglage enregistré ; `activeProjects` par les projets `isRunningOn(today)`, sauf dans `_makeRoom` et dans le total des pourcentages de `envelope_form.dart`. `pause` et `resume` du moteur remplacent les `copyWith` de statut. Dates choisies avec le sélecteur que l'app utilise déjà, de `today` à `today + 5 ans`.
- [ ] **Step 4:** Lancer toutes les vérifications. Expected: tout passe.
- [ ] **Step 5: Commit** `feat(app): suspend a project for a while`

### Task 5: Fichiers des médias

**Files:** Create: `app/lib/data/media_files.dart`, `app/test/data/media_files_test.dart` ; Modify: `app/pubspec.yaml`, `app/lib/app.dart`, `settings_screen.dart`, `export_screen.dart`, `import_screen.dart`, `app/test/support.dart`, `AndroidManifest.xml`

**Interfaces — Consumes:** tâches 2 et 3. **Produces:**

```dart
abstract interface class MediaFiles {
  Future<void> keep(String id, File picked);         // copie, puis efface le fichier temporaire
  Future<void> write(String id, Uint8List bytes);
  Future<Uint8List?> read(String id);                // null si absent
  File file(String id);
  ImageProvider image(String id);
  Future<void> sweep(Set<String> kept);              // efface les autres
}
final class PickedMedia { const PickedMedia(this.file, this.kind); final File file; final MediaKind kind; }
abstract interface class MediaPicker {
  Future<List<PickedMedia>> pick({required int limit});
  Future<List<PickedMedia>> lost();                  // choix perdus si Android a fermé l'app
}
final mediaFilesProvider, mediaPickerProvider;
Set<String> keptMedia(BudgetSnapshot s);             // médias des projets actifs ou en pause
```

`support.dart` gagne `MemoryMediaFiles` et `MemoryMediaPicker`, exposés par `TestApp.media` et `TestApp.picker`.

- [ ] **Step 1: Écrire les tests**, sur un dossier temporaire :
  - `keep` puis `read` rend les octets, et le fichier temporaire n'existe plus. `read` d'un inconnu rend `null`.
  - `sweep({'a'})` garde `a`, efface `b`, et ne touche à rien hors du dossier `media`.
  - Au lancement, les fichiers d'un projet terminé sont effacés. Rien n'est effacé tant qu'un fichier `.unreadable.db` est gardé : ce budget peut encore être retrouvé.
  - Export puis import : photo retrouvée. Annuler l'import : la photo du budget remplacé est toujours lisible.
  - Fichier absent : l'export réussit sans cette photo.
  - « Tout effacer » vide aussitôt le dossier.
- [ ] **Step 2:** Run le fichier de test. Expected: échec de compilation.
- [ ] **Step 3: Implémenter.** Dossier `media` à côté de `budget.db`, un fichier par identifiant, sans extension. Sélecteur : `ImagePicker().pickMultipleMedia(maxWidth: 1600, maxHeight: 1600, imageQuality: 80, limit: limit, requestFullMetadata: false)`, coupé à `limit` au retour, car d'anciens téléphones l'ignorent. Import : écrire les photos, puis le budget.
- [ ] **Step 4:** L'écran d'export affiche « Les photos de tes projets sont dans la sauvegarde, pas les vidéos. » s'il y a au moins une vidéo.
- [ ] **Step 5: Permissions.** Run: `flutter build apk --release`, puis `aapt2 dump permissions` sur l'APK. Expected: les mêmes qu'avant ce lot. Si `ACCESS_NETWORK_STATE` est arrivé avec le lecteur vidéo, le retirer avec `tools:node="remove"`, et vérifier la lecture à la tâche 8.
- [ ] **Step 6:** Lancer toutes les vérifications, puis **Commit** `feat(app): keep photos and videos of projects`

### Task 6: Carrousel, description et calendrier

**Files:** Create: `project_carousel.dart`, `project_card_face.dart`, `calendar_view.dart`, `project_calendar.dart`, `test/features/project/{carousel,calendar}_test.dart` ; Modify: `project_screen.dart`, `project_form.dart`, `project_details.dart`, `home_screen.dart`, `test/features/project/several_projects_test.dart` ; Delete: `project_page.dart`

**Interfaces — Consumes:** tâches 1, 2, 4, 5. **Produces:**

```dart
final selectedProjectProvider;                       // NotifierProvider<…, String?> ; null = le premier
class ProjectCarousel extends StatefulWidget { const ProjectCarousel({required List<Widget> cards,
  required int selected, required ValueChanged<int> onSelected}); }

enum CalendarMark { created, contribution, withdrawal, milestoneReached, milestoneExpected,
  suspended, resumed, arrival }
final class CalendarEvent { final CalendarMark mark; final String text; final int? amount; }
final class ProjectCalendarView { final Map<Day, List<CalendarEvent>> events;
  final List<Suspension> suspensions; final Day firstMonth; final Day lastMonth; }
ProjectCalendarView calendarViewOf(BudgetSnapshot s, Project p, Day today);
```

- [ ] **Step 1: Tests de `calendarViewOf` :**
  - Versement, retrait et remboursement au bon jour, un événement par mouvement.
  - Palier à 30 000 avec versements de 20 000 le 1er et de 15 000 le 5 : atteint le 5. Un retrait le fait repasser dessous : plus « atteint », mais « prévu ». Il est franchi de nouveau : la dernière date compte.
  - Palier prévu et arrivée après une suspension : repoussés comme la prévision. Sans rythme : ni l'un ni l'autre.
  - `firstMonth` = mois du premier événement ; `lastMonth` = mois le plus tardif entre aujourd'hui, l'arrivée et la fin de la suspension. Arrivée en 2057 : `events` ne contient que les vrais événements.
- [ ] **Step 2: Tests des écrans :**
  - Trois projets : « Projet principal » sur la première carte, « 1 sur 3 » lu par TalkBack. Glisser : la carte suivante est choisie, et « Cotiser » vise son projet. La liste « Autres projets » n'existe plus.
  - Un seul projet : pleine largeur, sans points. Aucun projet : écran actuel inchangé.
  - « En faire le projet principal » : sa carte passe en premier et reste choisie. Terminer le projet choisi : la première carte est choisie. Créer un projet : le nouveau est choisi. Toucher le projet de l'accueil : le principal est choisi.
  - Description saisie dans le formulaire, affichée sous les actions avec ses retours à la ligne ; vide : aucune section. 500 caractères au plus.
  - Calendrier : ouvert sur le mois d'aujourd'hui, semaine à partir du lundi. Toucher un jour marqué montre son détail dessous. Flèches inactives au premier et au dernier mois. « Aujourd'hui » revient au mois courant.
  - TalkBack sur un jour : « 5 avril, versement, palier atteint ». Légende visible sous la grille, une forme par type et pas seulement une couleur ; jours suspendus reliés par une bande hachurée.
  - Texte à 200 % en 360 × 640 avec des noms de 40 caractères : aucun débordement, carrousel compris.
- [ ] **Step 3:** Run les deux fichiers. Expected: échec de compilation.
- [ ] **Step 4: Implémenter le carrousel.** Défilement horizontal d'une `Row` de cartes sous `IntrinsicHeight`, et non un `PageView`, qui impose une hauteur fixe. Physique propre qui s'arrête sur chaque carte. Largeur d'une carte : écran moins les marges moins 24, pour laisser voir la suivante. Les cartes sont posées sur l'aplat vert ; fond `MilegoColors.shade` à 28 % ; couverture 16:9 en haut s'il y a une photo. Animation réduite : saut direct.
- [ ] **Step 5: Implémenter le calendrier et la description.** Ordre sous le carrousel : actions, description, médias (tâche 7), calendrier, paliers, derniers mouvements, autres actions.
- [ ] **Step 6:** Lancer toutes les vérifications. Regarder en clair et en sombre une capture des écrans de test. Expected: tout passe.
- [ ] **Step 7: Commit** `feat(app): browse projects as cards, with a calendar each`

### Task 7: Photos et vidéos dans l'app

**Files:** Create: `app/lib/features/project/project_media.dart`, `app/test/features/project/media_test.dart` ; Modify: `project_details.dart`, `project_card_face.dart`, `finish_project_screen.dart`, texte d'archivage dans `project_details.dart`

**Interfaces — Consumes:** `mediaFilesProvider`, `mediaPickerProvider`, `addMedia`, `removeMedia`, `restoreMedia`, `showUndo`. **Produces:** `class ProjectMediaSection extends ConsumerWidget { const ProjectMediaSection(this.project); }`

- [ ] **Step 1: Écrire les tests :**
  - Sans média : « Ajouter des photos ou des vidéos ». Choisir deux photos et une vidéo : trois cases, la première photo en couverture.
  - Vidéo en premier, photo ensuite : la couverture est la photo. Seulement des vidéos : pas de couverture.
  - 9 médias : le sélecteur reçoit `limit: 1`. 10 médias : le bouton disparaît, « 10 sur 10 » reste.
  - Vidéo de plus de 100 Mo : « Cette vidéo est trop lourde : 100 Mo au plus. », les autres fichiers sont ajoutés.
  - Base pleine (`failWrites`) : message d'échec habituel, aucune case ajoutée.
  - Renoncer dans la galerie : rien ne change.
  - Toucher une photo l'ouvre en grand, avec zoom et « Retirer » ; « Annuler » la remet à sa place.
  - Fichier illisible : case neutre « Photo introuvable ». Vidéo illisible : « Cette vidéo ne peut pas être lue. »
  - Choix perdus (`lost`) : pas ajoutés sans demander, car le projet visé est inconnu ; ils sont effacés au nettoyage.
  - Terminer ou archiver un projet qui a des médias : « Ses photos et vidéos seront effacées de Milego. Celles de ta galerie restent. »
- [ ] **Step 2:** Run le fichier. Expected: échec de compilation.
- [ ] **Step 3: Implémenter.** Grille de 3 colonnes, 2 à partir de 150 % de texte ; images décodées à la taille de la case (`ResizeImage`). Copier le fichier avant d'écrire la fiche. Une case de vidéo montre `play` et « Vidéo », sans image tirée de la vidéo. Le lecteur ne démarre pas seul et s'arrête quand l'app passe derrière.
- [ ] **Step 4:** Lancer toutes les vérifications. Expected: tout passe.
- [ ] **Step 5: Commit** `feat(app): add photos and videos to a project`

### Task 8: Vérification sur téléphone et documents

**Files:** Modify: `docs/PRD.md` (9.6, 19.3 et tableau des permissions), `docs/testeurs.md`, `app/integration_test/storage_test.dart`

- [ ] **Step 1:** Ajouter au test d'intégration la migration de `v4.db` vers 5, l'écriture et la relecture d'une photo.
- [ ] **Step 2:** Si un téléphone est branché, installer `com.devsyril.milego.dev` et vérifier : choix dans la galerie, lecture d'une vidéo, retour de la galerie avec le verrou activé, export puis import avec photos, carrousel fluide avec 10 photos. Sans téléphone, le dire et laisser cette étape ouverte.
- [ ] **Step 3:** Mettre à jour les documents, lancer toutes les vérifications, puis **Commit** `docs: describe suspensions, media and the project calendar`
