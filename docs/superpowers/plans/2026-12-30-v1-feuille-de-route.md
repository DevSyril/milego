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
- Plan du lot 3 : [`2026-12-30-lot-3-parcours-quotidien.md`](2026-12-30-lot-3-parcours-quotidien.md), codé, à vérifier sur téléphone
- Plan du lot 4 : [`2026-12-30-lot-4-projet-et-coach.md`](2026-12-30-lot-4-projet-et-coach.md)

## Structure du dépôt

```
milego/
├── docs/
├── packages/budget_engine/   calculs, Dart pur (lot 1)
├── packages/budget_storage/  base chiffrée et sauvegarde, Dart pur (lot 2)
└── app/                      application Flutter (lots 3 à 5)
```

## Points à traiter dans les lots suivants

- **Dès qu'un téléphone est disponible :** lancer `flutter test integration_test` avec la version de développement (lot 4, tâche 1), noter les durées et chronométrer le démarrage (moins de 3 minutes). Dans l'émulateur, en mode débogage, avec 5 000 mouvements : ouverture et chargement 0,22 s, export 1,2 s, import 0,7 s.
- **Lot 5 :** enregistrer localement la durée de chaque saisie, avec l'écran de statistiques. L'indicateur « ≤ 8 secondes » de la section 13 en dépend, mais aucune fonction du PRD ne le prévoit.
- **À chaque version publiée :** vérifier que l'APK ne demande pas `INTERNET`. Vérifié au lot 3 : aucune permission sensible, 21,3 Mo en arm64.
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
- Reprise d'un projet en pause : signalé à l'arrêt immédiatement.
- `buy` : revérifier le calcul s'il est ancien, notamment avec le rappel à 48 heures.
- `receiveIncome` : refuser une répartition supérieure à l'argent disponible.
- Défi : attendre la fin de la semaine et empêcher un double versement.
- Réserve trimestrielle du 31 : l'échéance glisse au 30.
- Test de la règle d'or : ajouter modification, suppression, prélèvements, paiement de réserve et défi.

## Constats de la relecture du lot 2

- **Annuler le paiement d'une réserve répétée (lot 4) :** l'argent revient, mais l'échéance reste à la date suivante. L'écran doit proposer de remettre l'ancienne date.
- **Archivage :** enregistrer un mouvement sur une enveloppe archivée doit la rouvrir.
- **Import :** refuser aussi deux défis actifs, des identifiants d'enveloppe en double et des mouvements vers une enveloppe absente.
- **Achat hebdomadaire supérieur à la part de la semaine :** la réponse est « Oui », car l'enveloppe suffit. L'écran doit dire que les semaines suivantes seront réduites.
- **Test à ajouter :** arrêt brutal de l'appli pendant une écriture. La relecture l'a vérifié à la main.

## Constats de la relecture du lot 3

- **Emprunter à une enveloppe hebdomadaire :** prendre toute la part de la semaine réduit aussi les semaines suivantes. La feuille de dépassement doit le dire.
- **Projet sans cotisation prévue :** il affiche « Projet à l'arrêt » dès le premier jour. Inviter plutôt à indiquer une cotisation.
- **Projet presque atteint :** la répartition propose toute la cotisation, même au-delà de l'objectif.
- **Dépense datée d'avant le début du budget :** elle est acceptée, alors que l'argent de départ en tenait déjà compte. Limiter la date au premier jour du budget.
- **Mode paysage :** la saisie y est trop étroite. Bloquer l'appli en portrait, ou placer le pavé à côté des enveloppes.
- **Archivage :** une enveloppe à découvert est archivée sans confirmation une fois couverte. Si le montant déplacé est réduit, l'archivage s'arrête sans explication.
- **Minuit pendant la question « Nous sommes bien le… » :** la clôture attend le jour suivant ou la prochaine ouverture.
