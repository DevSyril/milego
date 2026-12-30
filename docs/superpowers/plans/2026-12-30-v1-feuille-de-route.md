# Feuille de route de la V1, « La boucle »

**Spec :** [`docs/PRD.md`](../../PRD.md), partie B.

La V1 couvre plusieurs sous-systèmes. Chacun a son propre plan, et chaque lot donne un résultat testable. Le plan détaillé d'un lot est écrit à la fin du lot précédent, car il dépend des interfaces réellement livrées.

| Lot | Contenu | Sections du PRD | Terminé quand |
|---|---|---|---|
| **1. Moteur de calcul** | Journal, périodes, répartition, réserves, projet, achat, coach | Calculs de 9.3 à 9.9, section 5 | Les exemples chiffrés du PRD passent en tests, sans Flutter |
| **2. Données** | Base Drift chiffrée, dépôts, export et import chiffrés, suppression totale | 9.10 (fichier), 11 | Un export suivi d'un import restitue les mêmes données |
| **3. Parcours quotidien** | Démarrage, saisie, accueil, enveloppes, revenus, dépassement, historique | 9.1 à 9.4, 10 | On installe, on configure en moins de 3 minutes et on saisit une dépense en 3 gestes, chiffres exclus |
| **4. La boucle** | Projet et paliers, réserves, « Je peux me l'offrir ? », coach, défi, Faire le point, notifications | 9.5 à 9.9 | Tous les critères de 9.5 à 9.9 sont vérifiés sur un téléphone |
| **5. Prêt pour les testeurs** | Verrouillage, montants masqués, rappel mensuel de sauvegarde, statistiques locales, accessibilité, performance | 9.10, 11, 13, 14, 23 | La liste de la section 14 est entièrement cochée |

```
Lot 1 ──> Lot 2 ──> Lot 3 ──> Lot 4 ──> Lot 5
```

Plan du lot 1 : [`2026-12-30-lot-1-moteur-de-calcul.md`](2026-12-30-lot-1-moteur-de-calcul.md)

## Structure du dépôt

```
milego/
├── docs/
├── packages/budget_engine/   Dart pur (lot 1)
└── app/                      application Flutter (lots 2 à 5)
```

## Points à traiter dans les lots suivants

- **Lot 2 :** choisir la bibliothèque de chiffrement SQLite d'après sa documentation du moment, puis l'essayer sur un vrai téléphone avant d'écrire les dépôts.
- **Lot 3 :** enregistrer localement la durée de chaque saisie. L'indicateur « ≤ 8 secondes » de la section 13 en dépend, mais aucune fonction du PRD ne le prévoit.
- **Lot 3 :** vérifier que le manifeste Android final ne contient pas la permission `INTERNET`, y compris après fusion avec ceux des plugins.
- **Lot 5 :** mesurer l'ouverture avec 5 000 transactions sur l'appareil de référence, qui reste à choisir (question ouverte 4).

## Constats de la relecture du lot 1

**Décisions produit à prendre avant les lots 3 et 4.** Le code suit le PRD sur ces points.

1. **Date d'arrivée instable les trois premiers mois (9.6).** Pour 500 000 F et 30 000 F versés le 1er de chaque mois, la date passe du 1er mai 2028 (vue le 1er février) au 28 juin 2029 (vue le 28 février), puis au 8 avril 2028 (vue le 1er mars).
2. **Enveloppe hebdomadaire alimentée par un salaire mensuel (9.3, 9.4).** Tout le montant du mois est traité comme disponible pour une seule semaine.
3. **Salaire reçu juste avant le début du mois budgétaire (9.3).** Il est rattaché au mois qui se termine : le loyer du mois suivant n'est pas proposé.
4. **Argent retiré du projet puis remis (9.6).** Le remboursement compte comme une nouvelle cotisation et avance la date à tort.

**À traiter dans les lots suivants**

- Dépense oubliée ajoutée dans une période déjà clôturée : l'enveloppe affiche un faux dépassement.
- Mouvements datés dans le futur : comptés comme disponibles.
- Reprise d'un projet en pause : signalé à l'arrêt immédiatement.
- `buy` : revérifier le calcul s'il est ancien, notamment avec le rappel à 48 heures.
- `receiveIncome` : refuser une répartition supérieure à l'argent disponible.
- Défi : attendre la fin de la semaine et empêcher un double versement.
- Réserve trimestrielle du 31 : l'échéance glisse au 30.
- `Movement` : vérifier que le type et les poches concordent, surtout à l'import.
- `Day` : ajouter la lecture d'une date ISO.
- Test de la règle d'or : ajouter modification, suppression, prélèvements, paiement de réserve et défi.
- Base de données (lot 2) : stocker `operationId` et la date `closedThrough`.
