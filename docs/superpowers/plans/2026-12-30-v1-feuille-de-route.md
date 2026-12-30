# Feuille de route de la V1, « La boucle »

**Spec :** [`docs/PRD.md`](../../PRD.md), partie B.

La V1 couvre plusieurs sous-systèmes. Chacun a son propre plan, et chaque lot donne un résultat testable. Le plan détaillé d'un lot est écrit à la fin du lot précédent, car il dépend des interfaces réellement livrées.

| Lot | Contenu | Sections du PRD | Terminé quand |
|---|---|---|---|
| **1. Moteur de calcul** | Journal, périodes, répartition, réserves, projet, achat, coach | Calculs de 9.3 à 9.9, section 5 | Les exemples chiffrés du PRD passent en tests, sans Flutter |
| **2. Données** | Base Drift chiffrée, dépôts, export et import chiffrés, suppression totale | 9.10 (fichier), 11 | Un export suivi d'un import restitue les mêmes données |
| **3. Parcours quotidien** | Démarrage, saisie, accueil, enveloppes, revenus, dépassement, historique | 9.1 à 9.4, 10 | On installe, on configure en moins de 3 minutes et on saisit une dépense en 3 gestes, chiffres exclus |
| **4. La boucle** | Projet et paliers, réserves, « Je peux me l'offrir ? », coach, défi, Faire le point, notifications | 9.5 à 9.9 | Tous les critères de 9.5 à 9.9 sont vérifiés sur un téléphone |
| **5. Prêt pour les testeurs** | Écran d'export et d'import, verrouillage, montants masqués, rappel mensuel de sauvegarde, statistiques locales, accessibilité, performance | 9.10, 11, 13, 14, 23 | La liste de la section 14 est entièrement cochée |

```
Lot 1 ──> Lot 2 ──> Lot 3 ──> Lot 4 ──> Lot 5
```

- Plan du lot 1, terminé : [`2026-12-30-lot-1-moteur-de-calcul.md`](2026-12-30-lot-1-moteur-de-calcul.md)
- Plan du lot 2, terminé : [`2026-12-30-lot-2-donnees.md`](2026-12-30-lot-2-donnees.md)
- Plan du lot 3, terminé : [`2026-12-30-lot-3-parcours-quotidien.md`](2026-12-30-lot-3-parcours-quotidien.md)
- Plan du lot 4, terminé : [`2026-12-30-lot-4-projet-et-coach.md`](2026-12-30-lot-4-projet-et-coach.md)
- Plan du lot 5, code terminé : [`2026-12-30-lot-5-pret-pour-les-testeurs.md`](2026-12-30-lot-5-pret-pour-les-testeurs.md)

## Structure du dépôt

```
milego/
├── docs/
├── packages/budget_engine/   calculs, Dart pur (lot 1)
├── packages/budget_storage/  base chiffrée et sauvegarde, Dart pur (lot 2)
└── app/                      application Flutter (lots 3 à 5)
```

## Points à traiter dans les lots suivants

- **Dès qu'un téléphone est disponible :** lancer `flutter test integration_test` avec la version de développement (lot 4, tâche 1), noter les durées et chronométrer le démarrage (moins de 3 minutes). Fait le 30 décembre 2026 sur un Samsung Galaxy A51 (Android 13), en mode débogage, avec 5 000 mouvements : ouverture et chargement 0,7 s, export 3,3 s, import 1,5 s. Le parcours quotidien passe aussi. Il reste à chronométrer le démarrage à la main. Version publiable du lot 4, même téléphone, 5 000 mouvements : accueil affiché en 1,0 s environ (objectif : 2 s).
- **À chaque version publiée :** vérifier que l'APK ne demande pas `INTERNET`. Vérifié au lot 3 : aucune permission sensible, 21,3 Mo en arm64.

## Constats de la relecture du lot 1

**Décisions produit, réglées dans le PRD 0.3 et dans le moteur**

1. **Date d'arrivée instable (9.6) :** la cotisation prévue sert de rythme pendant trois mois calendaires.
2. **Enveloppe hebdomadaire (9.3, 9.4) :** le montant fixe est exprimé par semaine, et l'argent du mois est partagé entre les semaines.
3. **Salaire en avance (9.3) :** dans les 5 derniers jours du mois, il peut compter pour le mois suivant.
4. **Argent remis dans le projet (9.6) :** un remboursement ne compte pas dans le rythme.

**À traiter dans les lots suivants**

- Dépense oubliée ajoutée dans une période déjà clôturée : l'enveloppe affiche un faux dépassement.
- Mouvements datés dans le futur : comptés comme disponibles.
- `receiveIncome` : refuser une répartition supérieure à l'argent disponible.

## Constats de la relecture du lot 2

- **Archivage :** enregistrer un mouvement sur une enveloppe archivée doit la rouvrir.
- **Import :** refuser aussi deux défis actifs, des identifiants d'enveloppe en double et des mouvements vers une enveloppe absente.
- **Test à ajouter :** arrêt brutal de l'appli pendant une écriture. La relecture l'a vérifié à la main.

## Lot 4 : critères du PRD et tests

`moteur` = `packages/budget_engine/test`, `appli` = `app/test/features`. Le parcours complet est dans `app/integration_test/loop_test.dart`.

| Critère | Tests |
|---|---|
| 9.5 Part mensuelle, part manquée, arrondi | moteur `reserves_test` |
| 9.5 Échéance répétée sans glissement du 31 | moteur `closing_the_loop_test` ; appli `reserves` |
| 9.5 Rappels à J−7 et J−1 | `app/test/reminders` ; arrivée vérifiée sur le Galaxy A51 |
| 9.6 Rythme, date, projet à l'arrêt, retraits, remboursements | moteur `project_forecast_test`, `income_rules_test` |
| 9.6 Un seul projet, pause, reprise, paliers, fin | moteur `closing_the_loop_test` ; appli `project` |
| 9.7 Les quatre réponses, retard en jours, réserves exclues, semaine dépassée | moteur `affordability_test` ; appli `afford` |
| 9.7 Enregistrer l'achat, y repenser | appli `afford` |
| 9.8 Six règles, priorité, un conseil par jour, 14 jours | moteur `coach_test` ; appli `coach` |
| 9.8 Défi : objectif, bilan, versement confirmé, jours gagnés | moteur `challenge_test`, `closing_the_loop_test` ; appli `coach` |
| 9.9 Écart, autre poche, « Plus tard », coach non faussé | moteur `operations_test`, `coach_test` ; appli `checkup` |

**Mise à jour réelle**, vérifiée dans l'émulateur : un budget saisi avec la version publiable du lot 3 est retrouvé à l'identique après l'installation du lot 4 par-dessus.

## Constats de la relecture du lot 4

Réglés au lot 5, tâche 1, sauf un : après « Demain » dans Faire le point, la carte revient le jour même si l'appli est fermée puis rouverte. Un achat accepté au-dessus de la semaine s'affiche sur l'accueil comme toute dépense trop forte.

## Lot 5 : critères du PRD et tests

| Critère | Tests |
|---|---|
| 9.1 Démarrage, projet facultatif, aucun compte | appli `setup` |
| 9.2 Deux gestes en plus des chiffres, note, date, ordre, modifier, annuler | appli `entry`, `history` ; `app/integration_test/daily_test.dart` |
| 9.3 Ordre de répartition, arrondis, revenu en avance, montant négatif | moteur `allocation_test`, `income_rules_test` ; appli `income` |
| 9.4 Périodes, rythme, fin de période, dépassement, dépense oubliée | moteur `operations_test`, `late_expense_test` ; appli `entry`, `envelopes` |
| 9.10 Verrou | `app/test/lock` ; code du téléphone, aperçu masqué et bouton Retour vérifiés dans l'émulateur |
| 9.10 Montants masqués | `app/test/core/masking_test.dart` |
| 9.10 Export, import, suppression | stockage `backup_test` ; appli `backup`, `settings` ; `app/integration_test/backup_test.dart` sur le Galaxy A51 ; sélecteur de fichiers d'Android vérifié dans l'émulateur |
| 5 Règle d'or après chaque type d'opération | moteur `golden_rule_test`, `late_expense_test` |
| 13 Statistiques locales | appli `stats` |
| Accessibilité de chaque écran, clair et sombre | `app/test/accessibility_test.dart` |

**Vérifié le 30 décembre 2026**

- **Mise à jour réelle**, dans l'émulateur : un budget saisi avec le lot 4 est retrouvé à l'identique avec le lot 5.
- **Lancement**, version publiable, Galaxy A51, 5 000 mouvements : première image en 0,8 s, budget chargé en 0,5 s environ (objectif : 2 s).
- **APK :** 23,1 Mo en arm64. Ni Internet, ni stockage. Le même numéro de version pour chaque fichier.

**À faire à la main**

- Rappels après un redémarrage du téléphone.
- Déverrouillage par empreinte.
- Mode avion, de l'installation à l'export.
- Démarrage chronométré, en moins de 3 minutes.
- Icône de l'appli : c'est encore celle de Flutter.

## Constats de la relecture du lot 5

- **Geste Retour d'Android 16 sur l'écran de verrouillage :** il ferme l'écran d'export ou d'import caché derrière. Aucun montant ne se voit.
- **Fichier forgé, avec un bon mot de passe mais sans budget dedans :** aucun message. Le budget reste intact.
- **Fichier choisi dont la copie échoue :** la copie partielle peut rester dans le cache.
