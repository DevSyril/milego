# Lot 4 : projet et coach — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fermer la boucle : chaque choix montre son effet sur le projet, les dépenses prévues se préparent, et un conseil par jour aide à avancer.

**Architecture:** Le moteur calcule déjà la prévision, l'achat, les conseils, les défis et le point hebdomadaire. Ce lot ajoute les écrans, les quelques données qui manquent (schéma 2, avec migration) et les rappels locaux. Comme au lot 3, des fonctions pures transforment le `BudgetSnapshot` en vues, et chaque action s'enregistre en une seule transaction.

**Tech Stack:** Lot 3, plus `flutter_local_notifications` 23.2 et `timezone` 0.11.

**Spec:** `docs/PRD.md`, sections 9.5 à 9.9 et 10.

## Global Constraints

- Contraintes du lot 3 : montants entiers, tutoiement sans reproche, aucun calcul d'argent dans un widget, aucun montant dans une erreur, horloge lue seulement par `core/today.dart`, texte à 200 % sur 360 × 640.
- **Aucune donnée existante ne se perd :** la version du lot 3 est installée sur un téléphone. Toute modification de la base passe par une migration testée.
- **Ne jamais lancer de test sur `com.devsyril.milego`** : `flutter test` désinstalle l'appli à la fin. Les essais utilisent `com.devsyril.milego.dev`.
- « Un conseil refusé ne revient pas avant 14 jours. » « Au plus un conseil par jour. »
- « Les réserves ne sont jamais utilisées dans le calcul » de l'achat.
- « L'économie n'est versée au projet qu'après confirmation. »
- Permissions autorisées : `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`. Ni `INTERNET`, ni alarme exacte.
- Une notification ne contient aucun montant.

## Décisions prises dans ce plan

1. **Les réserves vivent dans l'onglet Enveloppes**, dans une seconde section. Le PRD fixe quatre onglets : Accueil, Enveloppes, Projet, Historique.
2. **Reprise après une pause :** le projet repart comme un projet neuf. Le rythme prévu sert pendant trois mois, et les 35 jours de l'arrêt comptent depuis la reprise.
3. **Terminer un projet :** l'appli demande le prix payé. Il est enregistré comme une dépense du projet, et le reste revient dans « À répartir ».
4. **« Y repenser » rappelle le surlendemain à 18 h**, et non 48 heures plus tard à la minute près. Une alarme exacte demanderait une permission de plus.
5. **Les rappels de réserve arrivent à 9 h.** La permission est demandée au premier rappel utile, jamais au démarrage. Refusée, tout fonctionne, et les rappels restent visibles dans l'appli.
6. **« Faire le point » est proposé sur l'accueil**, 7 jours après le dernier point ou après le début du budget. « Plus tard » le masque jusqu'au lendemain.
7. **Prix d'un achat supérieur à la part de la semaine :** la réponse reste « Oui », avec « Les semaines suivantes seront réduites ».

## Review Focus

1. **Mise à jour depuis la version du lot 3** avec un budget réel : tout est retrouvé (tâche 3).
2. **Réponse d'achat périmée** : l'argent a bougé entre la réponse et « Enregistrer l'achat », ou deux jours plus tard (tâche 6).
3. **Défi terminé depuis plusieurs semaines**, ou dont l'enveloppe est vide : jamais de double versement ni de versement impossible (tâche 7).
4. **Réserve en retard, échéance passée ou un 31** (tâches 2 et 4).
5. **Notifications refusées, téléphone redémarré, données supprimées** : aucun rappel fantôme (tâche 9).

## Fichiers

| Fichier | Responsabilité |
|---|---|
| `app/lib/features/reserves/` | Section, détail, formulaire et paiement d'une réserve |
| `app/lib/features/project/` | Onglet Projet, formulaire, paliers, fin de projet |
| `app/lib/features/afford/` | « Je peux me l'offrir ? » et achats remis à plus tard |
| `app/lib/features/coach/` | Conseil du jour et défi |
| `app/lib/features/checkup/` | Faire le point |
| `app/lib/reminders/reminder_plan.dart` | Rappels à programmer, fonction pure |
| `app/lib/reminders/reminder_scheduler.dart` | Lien avec les notifications Android |

---

### Task 1: Version de développement, mesures et petits défauts du lot 3

**Files:** Modify: `app/android/app/build.gradle.kts`, `app/android/app/src/main/AndroidManifest.xml`, `app/lib/features/entry/{entry_screen,overspend,overspend_sheet}.dart`, `app/lib/features/envelopes/envelope_screen.dart`, `app/lib/data/period_keeper.dart`, leurs tests, `docs/superpowers/plans/2026-12-30-v1-feuille-de-route.md`

- [ ] **Step 1: Séparer la version de développement.** Dans `buildTypes`, `debug { applicationIdSuffix = ".dev" }`. Nom affiché : `Milego dev`, par `manifestPlaceholders`.
- [ ] **Step 2: Vérifier la séparation** sans rien installer. Run: `flutter build apk --debug`, puis `aapt2 dump badging`. Expected: `com.devsyril.milego.dev`. En version publiable : `com.devsyril.milego`.
- [ ] **Step 3: Mesurer sur téléphone.** Run: `flutter test integration_test/storage_test.dart -d <appareil>`, puis `daily_test.dart`. Expected: PASS, et `dumpsys package com.devsyril.milego` montre la même date d'installation avant et après. Noter les durées et le modèle dans la feuille de route.
- [ ] **Step 4: Écrire les tests des défauts**

| Test | Attendu |
|---|---|
| dépense, budget ouvert le 1er avril | le sélecteur commence le 1er avril ; « Hier » absent le premier jour |
| couvrir avec Transport, hebdomadaire à 10 000 F | « Les semaines suivantes seront réduites » |
| archiver une enveloppe à −500 F, une fois couverte | la confirmation d'archivage s'affiche |
| archiver, puis déplacer 300 F sur 500 F | « Il reste 200 F dans Loisirs, elle n'est pas archivée » |
| minuit passe pendant « Nous sommes bien le… », réponse Oui | clôture faite pour la nouvelle date |

- [ ] **Step 5:** Run: `flutter test`. Expected: FAIL sur ces tests.
- [ ] **Step 6: Implémenter**, et bloquer l'orientation en portrait (`android:screenOrientation="portrait"`).
- [ ] **Step 7:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 8: Commit** `feat(app): add a development build and fix lot 3 leftovers`

---

### Task 2: Compléments du moteur

**Files:** Modify: `packages/budget_engine/lib/src/{models,project_forecast,allocation,operations}.dart`, `docs/PRD.md` ; Test: fichiers correspondants et `test/golden_rule_test.dart`

**Interfaces:**
- Produces:

```dart
// Project
final Day? resumedOn;                       // dernière reprise après une pause
Day get activeSince;                        // resumedOn ?? createdOn
Project copyWith({...});                    // tous les champs sauf id et createdOn
// Reserve
final int dueDay;                           // jour voulu, 1 à 31 ; par défaut due.day
Reserve? previous();                        // échéance précédente, null sans répétition
// operations
List<Movement> finishProject({required Project project, required int paid,
    required Journal journal, required Day on, required NewId newId});
List<Movement> settleChallenge({required Challenge challenge, required Project project,
    required Journal journal, required Day today, required NewId newId});
```

**Règles**
- `forecastProject` remplace `createdOn` par `activeSince` pour l'arrêt, la fenêtre et les trois premiers mois.
- `Reserve.next()` et `previous()` visent `dueDay`, ramené au dernier jour d'un mois trop court.
- `proposeAllocation` ne propose jamais au projet plus que ce qui lui manque, en montant fixe comme en pourcentage.
- `finishProject` refuse `paid` supérieur au solde ou négatif. `paid` à 0 rend tout à « À répartir ». Tous les mouvements forment une opération.
- `settleChallenge` lève `StateError` avant la fin de la semaine du défi. Il verse `challengeTransferable`, et renvoie une liste vide si ce montant est nul.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| projet de 2026, en pause, repris le 1er avril, vu le 10 avril | rythme prévu, pas à l'arrêt |
| même projet sans cotisation, vu le 5 puis le 6 mai | en route à 34 jours, à l'arrêt à 35 |
| réserve trimestrielle du 31 mars | 30 juin, puis 30 septembre, puis 31 décembre |
| `previous()` après `next()` | la réserve d'origine, y compris pour un 29 février annuel |
| projet à 495 000 F sur 500 000 F, 30 000 F fixes | 5 000 F proposés |
| projet à 60 000 F, payé 45 000 F | dépense de 45 000 F, 15 000 F vers « À répartir » |
| défi à 5 000 F de référence, 3 500 F dépensés, enveloppe à 1 000 F | 1 000 F versés |
| défi réglé un dimanche, puis le lundi | `StateError`, puis versement |
| règle d'or : 300 suites aléatoires, graine fixe, de toutes les opérations, modification et suppression comprises | `journal.total` égal à la somme des poches après chacune |

- [ ] **Step 2:** Run: `dart test`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `dart test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Mettre à jour le PRD** (version 0.4) : décisions 2, 3, 4 et 7, et l'échéance d'un 31.
- [ ] **Step 6: Commit** `feat(engine): resume projects, finish them and settle challenges`

---

### Task 3: Schéma 2 et migration

**Files:** Modify: `packages/budget_storage/lib/src/{database,mappers,snapshot,snapshot_json,repository}.dart`, `test/fixtures.dart` ; Create: `drift_schemas/budget/drift_schema_v2.json`, `test/drift/` (généré), `test/migration_test.dart`, `test/v1.db` (base chiffrée produite par le code du lot 3)

**Interfaces:**
- Produces:

```dart
final class PostponedPurchase {
  final String id; final String? name; final int price; final String envelopeId; final Day remindOn;
}
// BudgetSnapshot
final List<PostponedPurchase> postponed;    // triés par date
// BudgetSettings
final Day? reconciledOn;                    // dernier « Faire le point »
// BudgetRepository
Future<void> postpone(PostponedPurchase p);
Future<void> dropPostponed(String id);
Future<void> recordPurchase(List<Movement> movements, {String? postponedId});
Future<void> reconcileBudget(List<Movement> movements, Day on);
Future<void> settleChallenge(Challenge c, List<Movement> movements);   // état settled
Future<void> closeProject(Project p, List<Movement> movements);        // p porte le nouvel état
Future<void> revert({..., Reserve? reserve, Project? project});         // remis dans la même transaction
```

- Colonnes ajoutées : `projects.resumed_on` nullable, `reserves.due_day` obligatoire (repris de `due` à la migration), `settings.reconciled_on` nullable. Table ajoutée : `postponed_purchases`.
- `deleteEverything` et `replaceAll` couvrent la nouvelle table.
- Une sauvegarde sans ces champs reste lisible, avec les valeurs par défaut. La version du format reste 1 : aucun écran n'a encore produit de fichier.

- [ ] **Step 1: Produire `test/v1.db`** avec le code du commit `94678ee` et `fullSnapshot()`, clé de test, avant toute modification.
- [ ] **Step 2: Écrire les tests**

| Test | Attendu |
|---|---|
| `v1.db` ouverte avec le nouveau code | `describe` identique à celui d'origine ; `dueDay` égal au jour de l'échéance |
| structure après migration | identique au schéma 2 de référence (`SchemaVerifier`) |
| migration interrompue par une erreur | base toujours en version 1 et lisible |
| aller-retour base et sauvegarde avec tous les nouveaux champs | `describe` identique |
| sauvegarde du lot 2, sans les nouveaux champs | lue, valeurs par défaut |
| `settleChallenge` appelé deux fois | `StateError` la seconde, un seul versement |
| `closeProject` avec un mouvement en double | erreur, état du projet inchangé |
| `recordPurchase` avec `postponedId` | achat enregistré et rappel retiré |

- [ ] **Step 3:** Run: `dart test`. Expected: FAIL.
- [ ] **Step 4: Implémenter.** `schemaVersion` 2, `dart run drift_dev make-migrations`, puis `stepByStep` dans une transaction.
- [ ] **Step 5:** Run: `dart test && dart analyze`, puis `flutter test` dans `app`. Expected: PASS.
- [ ] **Step 6: Commit** `feat(storage): add schema 2 with postponed purchases and checkups`

---

### Task 4: Réserves

**Files:** Create: `app/lib/features/reserves/{reserve_view,reserve_section,reserve_screen,reserve_form,pay_reserve_screen}.dart` ; Modify: `features/envelopes/envelopes_screen.dart`, `features/history/history_screen.dart`

**Interfaces:**
- Consumes: `reserveMonthlyShare`, `reserveDue`, `payReserve`, `Reserve.previous`, `revert(reserve:)`
- Produces: `ReserveLine reserveLineOf(BudgetSnapshot s, Reserve r, Day today)` avec `saved`, `share`, `due`, `daysLeft`, `isComplete`.

**Règles**
- Ligne : « Rentrée · 45 000 F sur 90 000 F · 15 000 F par mois ». Terminée : « Prête ». Échéance passée : « Échéance passée », jamais un nombre de jours négatif.
- Le formulaire refuse une échéance passée, sauf si elle ne change pas.
- « Payer » demande le montant réel. S'il dépasse la réserve, l'écran propose de compléter d'abord avec `MoveMoneyScreen`.
- Annuler un paiement tout de suite remet l'argent **et** l'échéance. Depuis l'historique, si la réserve se répète et qu'il s'agit de son dernier paiement : « Remettre l'échéance au 30 juin ? »
- Supprimer une réserve qui contient de l'argent propose d'abord de le déplacer.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| créer « Rentrée », 90 000 F, dans 6 mois budgétaires | « 15 000 F par mois », et proposée au revenu suivant |
| payer 80 000 F sur 90 000 F, sans répétition | 10 000 F à répartir, réserve archivée |
| payer une réserve annuelle, puis « Annuler » | argent et échéance d'origine |
| supprimer ce paiement depuis l'historique, réponse Oui | échéance précédente |
| payer 95 000 F sur 90 000 F | « Il manque 5 000 F », rien d'enregistré |
| échéance hier | « Échéance passée », part égale à tout ce qui manque |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/reserves`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): prepare dated expenses with reserves`

---

### Task 5: Onglet Projet

**Files:** Create: `app/lib/features/project/{project_view,project_screen,project_form,finish_project_screen}.dart` ; Modify: `features/shell.dart`, `features/home/{home_view,home_screen}.dart` ; Delete: `features/home/create_project_screen.dart` (remplacé par `project_form.dart`)

**Interfaces:**
- Consumes: `forecastProject`, `finishProject`, `closeProject`, `MoveMoneyScreen`
- Produces:

```dart
final class ProjectView { final ProjectCard card; final int remaining;
  final List<MilestoneLine> milestones; final List<Contribution> recent; }
final class MilestoneLine { final String name; final int amount; final bool isReached; final Day? arrival; }
ProjectView? projectViewOf(BudgetSnapshot s, Day today);
```

**Règles**
- L'écran montre la date, le rythme utilisé en toutes lettres (« 1 000 F par jour, selon ta cotisation prévue »), ce qui manque, les paliers et les 10 derniers mouvements.
- Date d'un palier : même rythme que le projet, sur ce qui manque pour l'atteindre.
- « Cotiser » ouvre `MoveMoneyScreen` vers le projet et annonce les jours gagnés (`daysGained`) avant la confirmation, sauf pour un remboursement.
- Projet sans cotisation prévue ni rythme : « Indique une cotisation pour voir ta date d'arrivée », et non « à l'arrêt ». À l'arrêt : « Cotiser » et « Ajuster le projet ».
- Au plus 5 paliers, de montants croissants et inférieurs à l'objectif.
- Pause, reprise (`resumedOn`), fin et archivage. Une fin s'annule pendant 6 secondes, argent et état compris. Archiver demande un solde nul.
- Un nouveau projet n'est possible que sans projet actif ni en pause.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| palier de 100 000 F, solde 40 000 F, 1 000 F par jour | dans 60 jours |
| cotiser 12 000 F à 1 000 F par jour | « Ton projet avance de 12 jours » avant la confirmation |
| sixième palier | bouton d'ajout absent |
| palier de 600 000 F sur 500 000 F | refusé, « Moins que l'objectif : 500 000 F » |
| pause, puis reprise 40 jours plus tard | « En pause », puis une date |
| terminer avec 45 000 F payés sur 60 000 F, puis « Annuler » | 15 000 F à répartir, puis projet actif à 60 000 F |
| projet neuf sans cotisation prévue | invitation à en indiquer une, pas « à l'arrêt » |
| après la fin | « Créer un projet » |
| texte à 200 %, quatre onglets | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/project test/features/home`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): follow, adjust and finish a project`

---

### Task 6: « Je peux me l'offrir ? »

**Files:** Create: `app/lib/features/afford/{afford_view,afford_screen,postponed_card}.dart` ; Modify: `features/home/home_screen.dart`

**Interfaces:**
- Consumes: `checkAffordability`, `buy`, `recordPurchase`, `postpone`, `dropPostponed`
- Produces: `AffordAnswer affordAnswerOf(BudgetSnapshot s, Envelope e, int price, Day today)` avec `plan`, `title`, `lines`, `canBuy`.

| Cas | Titre | Détail |
|---|---|---|
| `yes` | « Oui » | « Il te restera 800 F par jour jusqu'au 31. » |
| `yesWithTradeoff` | « Oui, avec un arbitrage » | « 5 000 F viennent de À répartir. » |
| `delaysProject` | « Possible, mais ton projet recule de 12 jours » | « 12 000 F viennent de ton projet. » |
| `notNow` | « Pas maintenant » | « Il manque 7 000 F. » |

**Règles**
- Le projet peut être actif ou en pause. Sans rythme : « Possible, avec 12 000 F de ton projet », sans jours.
- L'appli recalcule la réponse juste avant d'enregistrer. Si elle a changé, elle montre la nouvelle réponse et n'enregistre rien.
- L'achat est une seule opération : une seule ligne d'historique, une seule annulation.
- « Y repenser » enregistre l'achat remis à plus tard. À partir de sa date, l'accueil affiche « Toujours envie de Casque ? » avec « Voir » et « Laisser tomber ». « Voir » recalcule avec l'argent du jour.
- Enveloppe archivée entre-temps : « Voir » demande d'en choisir une autre.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| les quatre cas du tableau, avec les chiffres du PRD | titre et détail exacts |
| enveloppe hebdomadaire, prix au-dessus de la semaine | « Les semaines suivantes seront réduites » |
| une réserve de 50 000 F, rien ailleurs | « Pas maintenant » |
| achat complété par le projet, puis « Annuler » | tous les soldes d'origine |
| argent dépensé ailleurs entre la réponse et l'achat | nouvelle réponse, aucun mouvement |
| double appui sur « Enregistrer l'achat » | un seul achat |
| « Y repenser » le 10, vu le 11 puis le 12 avril | rien, puis la carte |
| « Voir », puis acheter | carte disparue |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/afford`. Expected: FAIL.
- [ ] **Step 3: Implémenter.** Bouton « Je peux me l'offrir ? » en bas de l'accueil, à côté de `+`.
- [ ] **Step 4:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): answer can I afford it`

---

### Task 7: Coach et défi

**Files:** Create: `app/lib/features/coach/{advice_view,coach_card,challenge_card}.dart` ; Modify: `features/home/home_screen.dart`

**Interfaces:**
- Consumes: `evaluateRules`, `adviceOfTheDay`, `markAdviceShown`, `refuseAdvice`, `proposeChallenge`, `saveChallenge`, `settleChallenge`, `challengeSavings`, `challengeTransferable`
- Produces: `AdviceView adviceViewOf(BudgetSnapshot s, Advice a, Day today)` avec `text`, `actionLabel` ; `Advice? todaysAdvice(BudgetSnapshot s, Day today)`.

| Règle | Texte | Action |
|---|---|---|
| `lateReserve` | « Il manque 15 000 F pour Rentrée ce mois-ci. » | « Compléter » : `MoveMoneyScreen` prérempli, au plus ce que contient « À répartir » |
| `fastEnvelope` | « Loisirs part vite. 600 F par jour suffisent jusqu'au 30. » | « Voir l'enveloppe » |
| `stalledProject` | « Moto attend ta prochaine cotisation. » | « Cotiser » et « Ajuster » |
| `unusualRise` | « 3 000 F de plus que d'habitude en Loisirs la semaine dernière. » | « Lancer un défi » |
| `smallExpenses` | « Beaucoup de petites dépenses en Loisirs : 9 000 F en 3 semaines. » | « Lancer un défi » |
| `likelyLeftover` | « Il restera sans doute 4 000 F dans Loisirs. » | « Verser au projet » : montant modifiable |

**Règles**
- « Pas maintenant » appelle `refuseAdvice`. Le conseil affiché est enregistré une fois par jour, jamais pendant la construction d'un widget.
- « Lancer un défi » montre la semaine, la référence et l'objectif avant « J'accepte ».
- Pendant le défi : « 2 000 F sur 4 000 F, jusqu'à dimanche ». Dépassé : « Objectif dépassé, l'économie peut encore compter ».
- Après la semaine : le bilan, une fois. Avec une économie : « 1 500 F économisés. Les verser au projet ? », avec les jours gagnés, « Verser » ou « Garder ». Sans économie : « Pas d'économie cette fois. » et « Fermer ».
- « Garder » et « Fermer » passent le défi à `settled`, sans mouvement. Sans projet actif, « Verser » n'apparaît pas.
- Un défi terminé depuis longtemps reste à clore avant d'en proposer un autre.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| chaque règle | texte et action exacts |
| deux conseils possibles | un seul affiché, le plus prioritaire |
| refuser, puis 13 et 14 jours plus tard | absent, puis de retour |
| conseil résolu dans la journée | carte vide jusqu'au lendemain |
| accepter un défi un mercredi | il commence le lundi suivant |
| bilan : 1 500 F, « Verser », double appui | un versement, défi réglé |
| bilan trois semaines plus tard, enveloppe à 1 000 F | 1 000 F proposés |
| aucune donnée de 4 semaines | aucun défi |
| Alimentation, essentielle, en hausse | aucun conseil de réduction |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/coach`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): give one advice a day and run weekly challenges`

---

### Task 8: Faire le point

**Files:** Create: `app/lib/features/checkup/{checkup_view,checkup_card,checkup_screen}.dart` ; Modify: `features/home/home_screen.dart`, `features/history/history_view.dart`

**Interfaces:**
- Consumes: `reconciliationGap`, `reconcile`, `reconcileBudget`
- Produces: `bool isCheckupDue(BudgetSnapshot s, Day today)` ; `CheckupDraft` avec `actual`, `gap`, `draws`, `missingAfterDraws`, `withDraw(Pocket, int)`.

**Règles**
- L'écran demande « Combien as-tu vraiment ? », **sans montrer le total de l'appli avant la saisie**, pour ne pas influencer la réponse.
- Écart nul : « Tout est juste. » Positif : « 3 000 F retrouvés », vers « À répartir ». Négatif : « 5 000 F de dépenses non notées ».
- Négatif : « À répartir » d'abord, puis choix des autres poches, avec le retard du projet affiché. « Plus tard » laisse « À répartir » négatif.
- Historique : « Dépenses non notées » ou « Argent retrouvé », à la place de « Faire le point ».
- Aussi accessible depuis les réglages. Un point sans écart enregistre quand même sa date.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| exemple du PRD : 50 000 F, dont 8 000 à répartir, 45 000 F réels | à répartir 3 000 F |
| 3 000 F retrouvés | à répartir augmenté, aucune répartition |
| manque de 10 000 F, à répartir 8 000 F, 2 000 F pris dans Loisirs | à répartir 0 F, Loisirs réduit de 2 000 F |
| même manque, « Plus tard » | à répartir −2 000 F, signalé |
| écart nul | aucun mouvement, prochaine proposition 7 jours après |
| proposition à 6, puis 7 jours | absente, puis présente |
| manque dans Loisirs | la règle « part vite » n'en tient pas compte |
| « Annuler » | soldes d'origine |
| texte à 200 % | aucun débordement |

- [ ] **Step 2:** Run: `flutter test test/features/checkup`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): reconcile the budget once a week`

---

### Task 9: Rappels

**Files:** Create: `app/lib/reminders/{reminder_plan,reminder_scheduler}.dart` ; Modify: `app/pubspec.yaml`, `app/android/app/build.gradle.kts`, `app/android/app/src/main/AndroidManifest.xml`, `app/lib/app.dart`, `features/reserves/reserve_form.dart`, `features/afford/afford_screen.dart`

**Interfaces:**
- Produces:

```dart
final class Reminder { final int id; final DateTime at; final String title; final String body; }
List<Reminder> remindersOf(BudgetSnapshot s, DateTime now);
abstract interface class ReminderScheduler {
  Future<bool> askPermission();
  Future<void> replaceAll(List<Reminder> reminders);
}
```

**Règles**
- Réserve : 7 jours et 1 jour avant l'échéance, à 9 h. « Rentrée arrive dans 7 jours. » Achat remis à plus tard : à sa date, à 18 h. « Toujours envie de Casque ? » Sans nom : « Ton achat remis à plus tard ». Jamais de montant.
- Sur l'écran verrouillé, le contenu reste masqué (`NotificationVisibility.private`).
- Les rappels passés sont ignorés. À chaque changement du budget, la liste est recalculée, et reprogrammée seulement si elle a changé.
- Heure : `TZDateTime.from(at, tz.UTC)`, sans base de fuseaux ni autre paquet. Mode `inexactAllowWhileIdle`.
- Android : `isCoreLibraryDesugaringEnabled`, `desugar_jdk_libs` 2.1.4, `compileSdk` 37, `RECEIVE_BOOT_COMPLETED` et les deux récepteurs du plugin.
- Une erreur du plugin ne bloque jamais l'enregistrement du budget.

- [ ] **Step 1: Écrire les tests**

| Test | Attendu |
|---|---|
| réserve dans 10 jours | deux rappels, à J−7 et J−1, à 9 h |
| réserve dans 3 jours | un rappel |
| réserve payée, supprimée ou archivée | aucun |
| tous les textes | aucun chiffre suivi de `F` |
| changement sans effet sur les rappels | `replaceAll` pas rappelé |
| « Tout supprimer » | `replaceAll([])` |
| première réserve, puis seconde | permission demandée une seule fois |
| permission refusée, plugin en erreur | réserve enregistrée quand même |

- [ ] **Step 2:** Run: `flutter test test/reminders`. Expected: FAIL.
- [ ] **Step 3: Implémenter.**
- [ ] **Step 4:** Run: `flutter test && dart analyze`. Expected: PASS.
- [ ] **Step 5: Essai sur téléphone**, version de développement : une notification programmée à 2 minutes arrive, y compris après un redémarrage. **Demander avant de redémarrer le téléphone.**
- [ ] **Step 6: Commit** `feat(app): remind of reserves and postponed purchases`

---

### Task 10: Vérification du lot

**Files:** Create: `app/integration_test/loop_test.dart` ; Modify: `docs/superpowers/plans/2026-12-30-v1-feuille-de-route.md`

- [ ] **Step 1: Parcours de la boucle** : réserve, achat complété par le projet, conseil, défi, point hebdomadaire, fin du projet, fermeture, réouverture, mêmes soldes. Run: `flutter test integration_test -d <appareil>`. Expected: PASS.
- [ ] **Step 2: Mise à jour réelle**, dans l'émulateur : installer la version publiable de `94678ee`, saisir un budget, installer la nouvelle par-dessus avec `adb install -r`. Expected: mêmes soldes et même historique.
- [ ] **Step 3: Vérifications finales.**
  - `dart test` dans les deux modules, `flutter test` dans `app`. Expected: PASS.
  - `grep -rn 'DateTime.now' app/lib`. Expected: seulement `core/today.dart`.
  - Permissions de l'APK publiable. Expected: celles des contraintes globales, pas `INTERNET`.
  - Temps de lancement sur téléphone avec 5 000 mouvements, version publiable renommée `.dev`. Expected: moins de 2 secondes.
- [ ] **Step 4: Relire chaque critère des sections 9.5 à 9.9** et noter le test qui le couvre dans la feuille de route.
- [ ] **Step 5: Mettre à jour la feuille de route** et retirer les points réglés.
- [ ] **Step 6: Commit** `test(app): cover the whole loop`
