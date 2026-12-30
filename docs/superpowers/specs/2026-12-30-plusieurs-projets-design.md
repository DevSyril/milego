# Plusieurs projets à la fois

**Pourquoi :** on économise souvent pour plusieurs choses en même temps. L'app n'acceptait qu'un projet actif. Avance la section 19.3 du PRD, sans les projets partagés.

## Règles
- **3 projets actifs au plus.** Les projets en pause ne comptent pas. Au-delà, l'app propose d'en mettre un en pause.
- **Un projet principal** parmi les actifs. Il est affiché sur l'accueil et suivi par le coach ; il reçoit les restes d'enveloppes et les économies des défis.
- S'il est terminé, archivé ou mis en pause, le plus ancien projet actif prend sa place et la garde, même si l'autre reprend. Annuler rend sa place à l'ancien.
- **Revenu :** chaque projet actif garde son montant fixe ou son pourcentage. Quand l'argent manque, le principal passe avant les autres. Le total des pourcentages, projets compris, reste à 100 au plus.
- **« Je peux me l'offrir ? » :** l'enveloppe, puis « À répartir », puis **un seul** projet : le principal, ou un autre choisi d'un toucher. Le choix n'apparaît que si un projet doit compléter et que plusieurs sont suivis.
- **Textes :** « ton projet » tant qu'il n'y en a qu'un, son nom dès qu'il y en a plusieurs.
- Cotiser, retirer, couvrir un dépassement : possibles avec chaque projet.

## Écrans
- **Onglet Projet :** le principal en grand, comme avant. Dessous, « Autres projets » : nom, date d'arrivée ou état, pourcentage. Toucher ouvre la page du projet, avec les mêmes actions et « En faire le projet principal ».
- **« Nouveau projet »** est toujours proposé dans l'onglet.

## Données
- Schéma 4 : `settings.main_project_id`, vide au départ (le plus ancien actif est alors le principal). Même champ `mainProjectId`, facultatif, dans la sauvegarde.
- Une sauvegarde avec plusieurs projets actifs est refusée par les versions précédentes de l'app.

## Approches
- **Retenue :** un principal et un seul projet mis à contribution par achat. La réponse reste lisible.
- **Écartée :** puiser dans tous les projets à la suite. L'app dirait plus souvent « possible », mais un achat retarderait trois projets.
