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
- Plan du lot 3 : [`2026-12-30-lot-3-parcours-quotidien.md`](2026-12-30-lot-3-parcours-quotidien.md)

## Structure du dépôt

```
milego/
├── docs/
├── packages/budget_engine/   calculs, Dart pur (lot 1)
├── packages/budget_storage/  base chiffrée et sauvegarde, Dart pur (lot 2)
└── app/                      application Flutter (lots 3 à 5)
```

## Points à traiter dans les lots suivants

- **Lot 3, en premier :** essayer la base chiffrée sur un vrai téléphone et y mesurer la durée d'une sauvegarde. Le lot 2 ne la teste que sur PC.
- **Lot 3 :** ranger la clé de la base dans le coffre du téléphone et prévoir l'écran affiché si elle est perdue. Le lot 5 y ajoutera l'import d'une sauvegarde.
- **Lot 3 :** désactiver la sauvegarde automatique d'Android (`allowBackup="false"`). Sinon, les données partiraient vers Google Drive sans action de l'utilisateur, ce que l'anti-objectif 4 interdit.
- **Lot 5 :** enregistrer localement la durée de chaque saisie, avec l'écran de statistiques. L'indicateur « ≤ 8 secondes » de la section 13 en dépend, mais aucune fonction du PRD ne le prévoit.
- **Lot 3 :** vérifier que le manifeste Android final ne contient pas la permission `INTERNET`, y compris après fusion avec ceux des plugins.
- **Lot 5 :** mesurer l'ouverture avec 5 000 transactions sur l'appareil de référence, qui reste à choisir (question ouverte 4).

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

- **Démarrage (lot 3) :** répartir l'argent de départ avec des mouvements `allocation`, comme un revenu. Un simple transfert vers une enveloppe hebdomadaire compterait pour une seule semaine.
- **Annuler le paiement d'une réserve répétée (lot 4) :** l'argent revient, mais l'échéance reste à la date suivante. L'écran doit proposer de remettre l'ancienne date.
- **Horloge du téléphone avancée puis corrigée :** les périodes ne se clôturent plus jusqu'à la date erronée. Demander confirmation en cas de saut de date improbable.
- **Archivage :** archiver une enveloppe doit aussi terminer son défi. Enregistrer un mouvement sur une enveloppe archivée doit la rouvrir.
- **Import :** refuser aussi deux défis actifs, des identifiants d'enveloppe en double et des mouvements vers une enveloppe absente.
- **Achat hebdomadaire supérieur à la part de la semaine :** la réponse est « Oui », car l'enveloppe suffit. L'écran doit dire que les semaines suivantes seront réduites.
- **Test à ajouter :** arrêt brutal de l'appli pendant une écriture. La relecture l'a vérifié à la main.
