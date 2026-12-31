# Projets : description, médias, calendrier, carrousel et suspension

**Pourquoi :** rester motivé en voyant ce pour quoi on économise. (Notre lecture du besoin, approuvée avec le design.)

**Approuvé le 31 décembre 2026.** Complète `2026-12-30-plusieurs-projets-design.md`.

## Règles
- **Carrousel :** dans l'onglet Projet, une carte par projet en cours, le principal en premier, puis les autres actifs, puis ceux en pause. Glisser change tout le contenu dessous. Il remplace la liste « Autres projets ». L'accueil garde le seul projet principal.
- **Description :** texte libre et facultatif, dans le formulaire du projet.
- **Photos et vidéos :** 10 au plus par projet, choisies dans la galerie sans permission d'accès à celle-ci. La première photo sert de couverture. Les copies restent dans l'espace privé de l'app, sans le chiffrement du budget.
- **Calendrier :** une vue par mois avec les versements, les retraits, les paliers (atteints ou estimés), les suspensions et l'arrivée estimée. Toucher un jour affiche le détail. Aucune saisie supplémentaire.
- **Suspension :** une date de début (aujourd'hui par défaut) et une date de reprise.
  - Pendant ce temps, le projet ne reçoit aucune part des revenus et son argent ne bouge pas.
  - Il reprend tout seul à la date de reprise.
  - Il garde sa place parmi les 3 projets actifs, et redevient principal s'il l'était.
  - La date d'arrivée tient compte de l'arrêt.
  - La pause sans date de fin reste possible, avec ses règles actuelles.

## Sauvegarde
- Les photos, réduites, sont dans le fichier de sauvegarde. Les vidéos n'y sont pas : l'app le dit au moment de l'export.
- Une ancienne sauvegarde, sans ces données, s'importe toujours.
- Seuls les projets en cours ou en pause gardent leurs médias. Ceux d'un projet terminé ou archivé, devenus invisibles, sont effacés de l'app au lancement suivant ; l'app le dit avant de terminer ou d'archiver. Les originaux de la galerie ne sont jamais touchés.

## Contraintes
- Toujours ni `INTERNET`, ni permission de stockage.
- « Masquer les montants » garde sa portée actuelle : l'accueil et le bilan. L'onglet Projet, calendrier compris, montre les montants comme aujourd'hui.
- Taille de texte du système, TalkBack et animations réduites respectés. Aucune information portée par la seule couleur.

## Hors périmètre
- Carrousel sur l'accueil, retouche d'images, prise de vue dans l'app, partage de projets, versements planifiés dans le calendrier.

## Approches pour les médias
- **Retenue :** photos sauvegardées, vidéos non. Le fichier reste facile à envoyer.
- **Écartée, tout sauvegarder :** rien n'est perdu, mais le fichier peut peser des centaines de Mo et l'export est lent.
- **Écartée, ne rien sauvegarder :** plus simple, mais toutes les images sont perdues avec le téléphone.

## Laissé à la réalisation
- Taille des photos réduites, limite de poids des vidéos, longueur de la description, bibliothèques, noms de champs.
