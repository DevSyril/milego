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
- Plan du lot 5 : [`2026-12-30-lot-5-pret-pour-les-testeurs.md`](2026-12-30-lot-5-pret-pour-les-testeurs.md)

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
- **Lot 5 :** enregistrer localement la durée de chaque saisie, avec l'écran de statistiques. L'indicateur « ≤ 8 secondes » de la section 13 en dépend, mais aucune fonction du PRD ne le prévoit.
- **À chaque version publiée :** vérifier que l'APK ne demande pas `INTERNET`. Vérifié au lot 3 : aucune permission sensible, 21,3 Mo en arm64.
- **Lot 5 :** après un import, demander la permission des notifications si la sauvegarde contient des rappels. Elle n'est demandée qu'au premier rappel créé dans l'appli.
- **Lot 5 :** écran d'erreur, proposer d'importer une sauvegarde quand la base est illisible.
- **Lot 5 :** signer la version publiée avec une vraie clé. Elle utilise encore la clé de débogage.
- **Lot 5 :** mesurer l'ouverture avec 5 000 transactions sur l'appareil de référence. Candidat : Samsung Galaxy A51, Android 13, 3,6 Go de mémoire utilisable (question ouverte 4).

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

**Décision produit à prendre**

- **Achat accepté au-dessus de la semaine (9.4, 9.7) :** l'appli annonce maintenant le dépassement avant et après l'achat. L'accueil affiche ensuite « il manque 5 000 F » et le coach le signale, comme pour toute dépense trop forte. Faut-il l'afficher autrement quand l'achat a été accepté ?

**À vérifier**

- **Rappels après un redémarrage du téléphone.** Ils sont bien reprogrammés après une mise à jour de l'appli.

**À traiter dans les lots suivants**

- **Faire le point resté ouvert pendant un changement de mois :** « Confirmer » peut échouer sans message.
- **Projet créé sans cotisation prévue :** le coach dit « attend ta prochaine cotisation » dès le premier jour, alors que la carte du projet demande une cotisation prévue.
- **Réserve répétée, juste après son paiement :** « 0 F par mois » s'affiche jusqu'au mois suivant.
- **Défi :** annuler « Verser » rend l'argent, mais pas la carte du bilan.
- **Rappel :** ouvrir l'appli juste après l'heure prévue peut l'effacer avant qu'Android l'ait affiché.
- **Permission des notifications :** si la première programmation échoue, elle n'est pas demandée.
- **Projet qui a coûté plus que prévu :** l'écran de fin ne propose pas de le compléter.
- **« Demain » dans Faire le point :** la carte revient le jour même si l'appli est fermée puis rouverte.
- **Tests à ajouter :** double appui sur payer, terminer et faire le point ; panne d'enregistrement dans les écrans du lot 4 ; argent du mois suivant dans Faire le point ; annulation d'un ancien paiement de réserve.
