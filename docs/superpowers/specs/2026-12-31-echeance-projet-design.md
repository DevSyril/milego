# Échéance d'un projet et sablier

Approuvé le 31 décembre 2026.

## Pourquoi

Sentir le temps passer jusqu'à une date choisie, pour rester motivé à cotiser, et savoir si l'on sera prêt à temps.

## Ce que voit l'utilisateur

- **Échéance :** demandée pour tout nouveau projet, y compris au premier démarrage. Un projet plus ancien marche sans, avec un bouton « Choisir une échéance ».
- **Carte du projet et accueil :** un sablier et le compte à rebours en jours (« 128 jours », « Demain », « C'est aujourd'hui ») deviennent l'information principale. L'arrivée estimée passe dessous, avec l'avance ou le retard.
- **Sablier :** le sable descend selon le temps écoulé entre la création du projet et l'échéance. Il coule à l'ouverture et reste immobile si les animations sont réduites. Le texte dit toujours la même chose.
- **Cotisation conseillée :** le montant par mois qui permet d'arriver à temps, en sautant les suspensions. À moins de 30 jours, c'est le montant restant. Milego ne change jamais la cotisation tout seul.
- **Suspension et pause :** l'échéance ne bouge pas, le compte à rebours continue.
- **Échéance passée :** « Échéance passée », « depuis 3 jours », et le choix d'une nouvelle date. Le projet continue.
- **Objectif atteint :** plus de compte à rebours.
- **Rappels :** 7 jours et 1 jour avant l'échéance, à 9 h, sans montant. Aucun si l'objectif est atteint ou le projet en pause.
- **Calendrier :** l'échéance est un événement.
- **Sauvegarde :** l'échéance y est. Les anciennes sauvegardes s'importent toujours.

## Hors sujet

Changement automatique de la cotisation.

## Approches

- **Retenue :** l'échéance s'ajoute à l'arrivée estimée. Les deux dates se comparent.
- **Écartée :** remplacer l'arrivée estimée. On ne saurait plus si l'on est en retard.
- **Écartée :** déduire la cotisation de l'échéance. Milego changerait un montant sans accord.

## Réalisation

1. Moteur : `Project.deadline`, jours restants, part écoulée, cotisation conseillée.
2. Base au schéma 6 (`projects.deadline`, facultatif), sauvegarde.
3. Formulaire et premier démarrage.
4. Sablier, carte, détails, calendrier.
5. Essais sur le téléphone, avec Milego dev seulement, et PRD.
