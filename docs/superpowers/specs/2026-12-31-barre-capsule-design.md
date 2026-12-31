# Barre de navigation : la capsule flottante

**But :** un bas d'écran plus léger et plus moderne. Avant, une barre pleine largeur et le bouton + flottant au-dessus prenaient deux rangées sur chaque onglet.

## Ce qu'on voit

- Une capsule `surface` flottante de 60, et le + rond de 60 à côté, sur la même ligne.
- Seul l'onglet ouvert montre son nom, dans une pastille `menthe`. Les autres n'ont que leur icône.
- La pastille glisse d'un onglet à l'autre. Rien ne glisse avec « Supprimer les animations ».
- « Je peux me l'offrir ? » reste sur l'accueil, seul au-dessus de la barre.
- Le contenu défile derrière et s'efface en fondu, sur tous les onglets. Aucune ombre portée, comme dans le reste de l'app.

## Règles

- Chaque onglet se touche sur au moins 48 × 48. TalkBack lit son nom, sa place et s'il est ouvert. Un appui long affiche le nom.
- Le nom rétrécit de 15 % au plus. S'il ne tient toujours pas (texte agrandi, écran de 320), aucun onglet n'a de nom et la pastille passe en `action` pour rester bien visible.
- Une fois la page défilée jusqu'au bout, le dernier élément est au-dessus de la barre et des boutons.

## Pistes écartées

- **Barre nue, tous les noms visibles :** la plus sobre, mais le + reste au-dessus.
- **+ au centre :** tous les noms visibles, mais trop serrée sur un petit écran.

Capsule choisie par l'utilisateur sur maquette, le 31 décembre 2026.
