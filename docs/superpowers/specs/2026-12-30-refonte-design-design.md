# Milego : refonte du design

| | |
|---|---|
| Date | 30 décembre 2026 |
| Statut | Implémenté sur la branche `refonte-design`, sauf ce que l'annexe C laisse à vérifier |
| Portée | Apparence, mise en page, navigation, mouvement, identité, accueil du premier lancement |
| Hors portée | Calculs, stockage, nouvelles fonctions, copie des textes existants (sauf section 11) |

**Lecture :** toutes les tailles sont en dp, les textes en sp, les durées en ms. Quand une valeur est donnée, elle est décidée. Les maquettes montrent l'intention à 390 × 844 ; en cas d'écart, ce document l'emporte.

---

## 1. Direction : « La sacoche »

**Milego veut dire sacoche, portefeuille.** Le design prend ce sens au pied de la lettre, mais en donne une forme utile :

- **La sacoche** contient tout l'argent. C'est le logo, le splash et l'écran de bienvenue.
- **Les enveloppes** sont dedans. Chaque enveloppe de l'utilisateur est dessinée comme une vraie enveloppe ouverte : papier blanc, doublure colorée, un objet qui dépasse.
- **La couture** est le chemin vers le projet : fil plein pour ce qui est réuni, points de couture pour ce qui reste.
- **Le fermoir**, une pastille orange, marque la position du projet. **L'orange ne sert qu'à lui.** Quand il avance, le projet avance ; quand il recule, on voit le retard.

Le reste est silencieux : fond gris-vert très clair, surfaces blanches, un seul vert profond, aucun contour décoratif, aucune ombre portée, une seule police.

### Ce qui vient des références

- L'aplat de couleur plein écran, puis repris dans la carte principale.
- Les objets qui représentent les dépenses, à la place d'icônes dans des ronds.
- Les très grands titres, les grands rayons, l'absence d'ombre.
- La pastille pleine sur l'onglet actif.
- Une réponse à « Je peux me l'offrir ? » qui se **voit** avant de se lire.
- Le rythme des animations : objets posés un par un, bouton qui devient l'écran suivant, montants qui défilent.

### Ce qui n'est volontairement pas repris

- Le bleu électrique, la balançoire, les photos détourées, les textes et le logo de Heft.
- Les actions Envoyer, Demander, Cartes et tout ce qui évoque une banque ou une IA.
- Les durées de démonstration : la balançoire de la vidéo prend 2,5 s ; ici, aucune réponse n'attend une animation.

### Directions étudiées

| Direction | Idée | Verdict |
|---|---|---|
| **La sacoche** (vert palme, enveloppes doublées, couture) | Le nom, le mécanisme des enveloppes et le projet tiennent dans un même objet | **Retenue.** Seule à être propre à Milego, et elle garde le vert actuel |
| Le bond (aplat indigo, trajectoire d'une balle) | Le projet vu comme une course | Écartée : trop proche du bleu de Heft, et ignore le sens du nom. Ses arches survivent dans la couture |
| Bissap (aplat magenta profond) | Couleur très identitaire en Afrique de l'Ouest | Écartée : le rouge se lit comme une alerte dans une appli d'argent |

Un logo de sacoche classique (rabat et fermoir) a été dessiné et écarté : il ressemble à l'icône portefeuille de n'importe quelle appli.

---

## 2. Couleurs

Contrastes calculés selon WCAG 2.1. Texte : 4,5 au moins. Élément graphique porteur de sens : 3 au moins.

### 2.1 Rôles

| Jeton | Clair | Sombre | Usage |
|---|---|---|---|
| `fond` | `#EEF2F0` | `#0A1310` | Fond de tous les écrans |
| `surface` | `#FFFFFF` | `#15201C` | Cartes, champs, barre d'onglets, feuilles |
| `surfaceEnveloppe` | `#FFFFFF` | `#1B2823` | Poche avant d'une enveloppe |
| `surfaceCreuse` | `#E3EAE6` | `#22302A` | Segments vides, réponse « Pas maintenant », boutons désactivés |
| `encre` | `#0B1F18` | `#ECF4F0` | Texte principal |
| `encreDouce` | `#4A5D55` | `#A4B7AF` | Texte secondaire |
| `palme` | `#00573D` | `#00573D` | Aplat : splash, bienvenue, carte projet, verrou. **Identique dans les deux thèmes** |
| `surPalme` | `#FFFFFF` | `#FFFFFF` | Texte sur l'aplat |
| `surPalmeDoux` | `#C4E5D6` | `#C4E5D6` | Texte secondaire sur l'aplat |
| `action` | `#00573D` | `#86DDB7` | Bouton principal, sélection, texte cliquable |
| `surAction` | `#FFFFFF` | `#00301F` | Texte sur `action` |
| `menthe` | `#D3EFE1` | `#123F2E` | Bouton secondaire, réponse « Oui » |
| `surMenthe` | `#00573D` | `#ECF4F0` | Texte d'un bouton secondaire |
| `lilas` | `#E4DFFB` | `#302A52` | Réponse « Oui, avec un arbitrage » |
| `mangue` | `#FFE8C7` | `#4A3310` | Réponse « Possible, mais… » |
| `encreTeinte` | `#0B1F18` | `#ECF4F0` | Texte sur menthe, lilas et mangue |
| `encreTeinteDouce` | `#4A5D55` | `#C9D6D0` | Texte secondaire sur ces fonds |
| `fermoir` | `#DE5410` | `#FF9F66` | Position du projet, hors aplat |
| `fermoirSurPalme` | `#FF7A2F` | `#FF7A2F` | Position du projet, sur l'aplat |
| `partEnveloppe` | `#5B8012` | `#A9D56A` | Part prise dans l'enveloppe (section 7.4) |
| `erreur` | `#B3261E` | `#FFB4AB` | Manque, champ invalide |
| `surErreur` | `#FFFFFF` | `#601410` | Texte sur `erreur` |
| `controle` | `#7C8F87` | `#7F938A` | Bord d'une case ou d'un interrupteur éteint |
| `question` | `#0B1F18` | `#2B3C35` | Bouton « Je peux me l'offrir ? », texte blanc |
| `message` | `#0B1F18` | `#ECF4F0` | Fond du message « Annuler » ; texte `#FFFFFF` / `#0B1F18`, action `#86DDB7` / `#00573D` |

### 2.2 Contrastes vérifiés

| Paire | Clair | Sombre |
|---|---|---|
| `encre` sur `fond` / `surface` | 15,2 / 17,2 | 16,9 / 15,0 |
| `encreDouce` sur `fond` / `surface` / `surfaceCreuse` | 6,2 / 7,0 / 5,8 | 9,0 / 7,9 / 6,5 |
| `encreDouce` sur `surfaceEnveloppe` | 7,0 | 7,3 |
| `surPalme` / `surPalmeDoux` sur `palme` | 8,6 / 6,4 | 8,6 / 6,4 |
| `surAction` sur `action` | 8,6 | 9,0 |
| `action` sur `fond` / `surface` | 7,7 / 8,6 | 11,7 / 10,4 |
| `surMenthe` sur `menthe` | 7,1 | 10,6 |
| `encreTeinte` sur menthe / lilas / mangue | 14,1 / 13,3 / 14,4 | 10,6 / 11,9 / 10,6 |
| `encreTeinteDouce` sur menthe / lilas / mangue | 5,8 / 5,4 / 5,9 | 7,9 / 8,9 / 7,9 |
| `erreur` sur `surface` / `fond` / `surfaceCreuse` | 6,5 / 5,8 / 5,4 | 9,9 / 11,1 / 8,1 |
| `fermoirSurPalme` sur `palme` (graphique) | 3,3 | 3,3 |
| `fermoir` sur `mangue` / `lilas` (graphique) | 3,3 / 3,0 | 5,9 / 6,6 |
| `partEnveloppe` sur `mangue` / `lilas` (graphique) | 3,9 / 3,6 | 7,0 / 7,9 |
| Couture à venir (blanc à 55 %) sur `palme` (graphique) | 3,8 | 3,8 |
| `controle` sur `surface` / `fond` (graphique) | 3,4 / 3,0 | 5,1 / 5,8 |
| Blanc sur `question` | 17,2 | 11,7 |
| Action du message sur `message` | 10,7 | 7,7 |

**Règles**
- L'orange n'est jamais une couleur de texte, de bouton ou d'alerte.
- Une couleur ne porte jamais seule une information : « part vite » garde son icône et son texte, un manque aussi.
- Aucun `ColorScheme.fromSeed` : renseigner le `ColorScheme` à la main depuis ces jetons, et mettre les rôles propres à Milego dans une `ThemeExtension` nommée `MilegoColors`. `surfaceTint` est transparent.

### 2.3 Doublures des enveloppes

Purement décoratives : le nom est toujours écrit.

| Objet | Clair | Sombre |
|---|---|---|
| `food` | `#F6A98F` | `#8E4632` |
| `transport` | `#9DBDF6` | `#2D4F92` |
| `rent` | `#F3CF78` | `#836419` |
| `health` | `#8FD6B5` | `#1F6B4C` |
| `phone` | `#BDB1F5` | `#54479B` |
| `family` | `#F4A9BC` | `#8A3F55` |
| `fun` | `#BEDB86` | `#55722A` |
| `other` | `#D3B48C` | `#6E5535` |
| `reserve` | `#F6A98F` | `#8E4632` |

---

## 3. Typographie : Outfit

**Outfit** partout, choix de l'utilisateur. Aucune autre police.

### 3.1 Ce que contient le fichier

Vérifié dans `Outfit[wght].ttf`, version 1.100, dépôt `google/fonts`, dossier `ofl/outfit` (SHA-256 `fc7287273e66929776e2ba54f144fe699080bec29f61bf649d70d871468aeade`).

| Point | Constat | Conséquence |
|---|---|---|
| Licence | SIL OFL 1.1, sans nom réservé | Sous-ensemble modifié permis sous le même nom. Embarquer `OFL.txt` |
| Accents français, « », ’, …, →, • | Tous présents | Rien à faire |
| Espace fine insécable `U+202F` | **Absente**, or `core/money.dart` l'utilise dans chaque montant | L'ajouter au sous-ensemble, largeur 190/1000. Sinon Android la prend dans une autre police, avec une largeur variable |
| Chiffres tabulaires `tnum` | **Présents** : 10 chiffres à 590/1000 dans les quatre graisses | Alignement et défilement stables, sans astuce |
| Chiffres par défaut | Proportionnels : le 1 fait 378, le 0 fait 666 (gras) | Toujours activer `tnum` sur un montant |

Mesuré dans Flutter à 64 sp : `11 111 F`, `48 000 F` et `99 999 F` font tous 250,88 de large avec `tnum`, contre 183 à 265 sans. La hauteur de ligne ne change pas avec l'espace ajoutée.

### 3.2 Fichiers à embarquer

Quatre fichiers statiques d'environ 40 Ko : `Outfit-Regular` (400), `-Medium` (500), `-SemiBold` (600), `-Bold` (700). Ils sont produits par le script de l'annexe A. Aucune autre graisse.

### 3.3 Échelle

| Style | Taille / ligne | Graisse | Approche | `tnum` | `TextTheme` | Usage |
|---|---|---|---|---|---|---|
| `dateXL` | 72 / 72 | 700 | −0,02 em, mots +0,04 | non | `displayLarge` | Date, onglet Projet |
| `montantXL` | 64 / 64 | 700 | 0 | oui | `displayMedium` | Montant saisi |
| `dateL` | 60 / 60 | 700 | −0,02 em, mots +0,04 | non | extension | Date, accueil |
| `montantL` | 48 / 50 | 700 | 0 | oui | `displaySmall` | Prix, solde d'une enveloppe |
| `titreXL` | 41 / 44 | 700 | −0,012 em, mots +0,06 | non | `headlineLarge` | Bienvenue |
| `titreL` | 34 / 37 | 700 | −0,01 em, mots +0,05 | non | `headlineMedium` | Étapes du démarrage, titres d'onglet |
| `titreM` | 28 / 31 | 700 | −0,008 em, mots +0,04 | oui | `headlineSmall` | Réponse, résultat, dialogue |
| `titreS` | 22 / 27 | 700 | −0,005 em, mots +0,03 | oui | `titleLarge` | Titre de section |
| `montantM` | 26 / 30 | 700 | 0 | oui | extension | « À répartir » |
| `montantS` | 20 / 24 | 700 | 0 | oui | `titleMedium` | Montant dans une liste ou une enveloppe |
| `barre` | 19 / 24 | 600 | 0 | non | `titleSmall` | Titre de barre |
| `bouton` | 17 / 22 | 600 | 0 | oui | `labelLarge` | Boutons, noms dans une liste |
| `corps` | 16 / 23 | 400 | 0 | oui | `bodyLarge` | Texte courant |
| `corpsS` | 15 / 21 | 400 | 0 | oui | `bodyMedium` | Texte secondaire |
| `legende` | 13,5 / 18 | 500 | +0,01 em | oui | `bodySmall` | Étiquette de champ, notes |
| `onglet` | 12,5 / 16 | 500 (600 actif) | 0 | non | `labelMedium` | Barre d'onglets |

**Règles**
- L'approche se resserre à peine dans les titres, jamais sous 22 sp, et l'espace entre les mots s'élargit (« mots » dans le tableau) : dans « Sache ce que tu peux t'offrir », les mots doivent se détacher d'un coup d'œil.
- **Jamais d'approche négative sur un montant** : les chiffres tabulaires d'Outfit sont déjà resserrés, les zéros se toucheraient.
- `TextLeadingDistribution.even` partout, pour que les capitales accentuées (« À répartir ») respirent.
- Taille du système respectée. Pour les styles de 34 sp et plus seulement, l'agrandissement est plafonné à 1,5 : à 200 %, ils restent plus grands que tout le reste.
- `montantXL`, `montantL`, `dateXL` et `dateL` sont dans un `FittedBox(scaleDown)` aligné à gauche (centré pour la saisie).
- Phrases en casse normale. Aucune étiquette en capitales.

---

## 4. Espacement, formes, icônes, illustrations

**Espacement :** 4, 8, 12, 16, 20, 24, 32, 40. Marge d'écran : 24, réduite à 16 si la largeur est inférieure à 360. Entre deux cartes : 12. Avant un titre de section : 28, après : 12.

**Rayons**

| Jeton | Valeur | Usage |
|---|---|---|
| `r9` | 9 | Case à cocher |
| `r14` | 14 | Champ dans une carte |
| `r18` | 18 | Choix, message, champ seul |
| `r20` | 20 | Boutons, ligne de modèle |
| `r22` | 22 | Bas d'une enveloppe, bouton + |
| `r24` | 24 | Cartes |
| `r32` | 32 | Carte projet, panneau de réponse, haut d'une feuille, dialogue |
| `r36` | 36 | Bas de l'aplat de l'onglet Projet |
| rond | – | Boutons d'icône, fermoir |

**Élévation :** aucune. Les plans se séparent par la couleur. Le bas de l'accueil se fond dans `fond` par un dégradé de 64 de haut, sous les boutons flottants. Aucun `BackdropFilter`.

**Icônes :** Lucide (licence ISC, une partie MIT, avis à embarquer), trait de 2, bouts ronds, en 24. Elles sont dans une police réduite à 42 signes (14,5 Ko), classe `MilegoIcons` (annexe A). Taille 22 dans un bouton rond, 23 dans la barre d'onglets, 20 dans un bouton, 16 dans une note. Les libellés `semanticLabel` et `tooltip` actuels sont conservés.

| Rôle | Actuelle | Nouvelle |
|---|---|---|
| Onglets | `home`, `mail_outline`, `savings`, `receipt_long` | `house`, `mail`, `flag`, `receipt-text` |
| Masquer, réglages | `visibility`, `settings` | `eye` / `eye-off`, `settings` |
| Ajouter, effacer un chiffre | `add`, `backspace` | `plus`, `delete` |
| Argent reçu | `south_west` | `arrow-down-left` |
| Part vite, manque | `trending_up`, `error_outline` | `trending-up`, `circle-alert` |
| Actions, ordre | `more_vert`, `drag_handle` | `ellipsis-vertical`, `grip-vertical` |

### 4.1 Illustrations

Neuf objets, dessinés à plat dans une boîte de 100 × 100 : trois tons par matière (base, ombre à gauche, reflet), aucun contour, aucun dégradé, lumière en haut à droite. Leur source SVG est en annexe B. **Rien d'autre n'est illustré** : pas de personnage, pas de scène, pas d'illustration d'erreur.

Le projet n'a pas d'illustration : son nom est libre, et un mauvais objet serait pire que rien. La couture le représente.

| Fichier | Objet | Reconnu par le nom de l'enveloppe |
|---|---|---|
| `food` | Tomate, pain, feuilles | aliment, nourriture, repas, manger, marche |
| `transport` | Casque de moto | transport, zem, moto, taxi, essence, carburant |
| `rent` | Clé | loyer, maison, logement |
| `health` | Gélule et plaquette | sante, pharmacie, medicament, hopital |
| `phone` | Téléphone et message | communication, telephone, internet, forfait |
| `family` | Photo | famille, enfant, parent |
| `fun` | Ballon | loisir, sortie, sport, foot |
| `other` | Étiquette | tout autre nom |
| `reserve` | Calendrier | toutes les réserves |

`artOf(String name)` : passer en minuscules, retirer les accents, puis chercher un **début de mot**. Fonction pure, testée, sans rien enregistrer. Une enveloppe renommée change simplement d'objet.

**Rendu :** `vector_graphics` 1.3.2, avec `vector_graphics_compiler` 1.3.10 en transformation d'asset. Les neuf fichiers ont été compilés et affichés avec ces versions sous Flutter 3.50.4. La marque, la couture, l'enveloppe et la frise de réponse sont des `CustomPainter`, car elles s'animent.

---

## 5. Mouvement

**Principe : le mouvement montre ce qui a changé, ou il n'existe pas.** Aucune apparition en fondu au défilement, aucune boucle décorative.

### 5.1 Ce que montre la vidéo

| Moment | Mesure | Repris ainsi |
|---|---|---|
| Objets qui tombent à l'accueil | 6 objets en 1,1 s, un départ toutes les 130 ms environ, chute de 250 ms | 3 enveloppes, 100 ms d'écart |
| Bouton qui devient l'écran | 450 ms, le texte s'efface d'abord, le contenu arrive dans les 100 dernières ms | 380 ms |
| Montants qui défilent | 0,9 s, 80 % du chemin dans le premier tiers | 500 ms |
| Balançoire | 330 ms par objet, 2,5 s au total | Remplacée par un bond unique de 420 ms |
| Étapes du plan | environ 150 ms d'écart | Paliers : 60 ms d'écart |

### 5.2 Jetons

| Nom | Valeur | Usage |
|---|---|---|
| `appui` | 90 ms, `Curves.easeOut` | Échelle 0,97 au toucher, retour 160 ms |
| `court` | 160 ms, `sortie` | Sélection, case, changement de couleur |
| `moyen` | 260 ms, `sortie` | Écran, dépliage, feuille |
| `long` | 420 ms, `bascule` | Fermoir, aplat vers carte |
| `compteur` | 500 ms, `Curves.easeOutExpo` | Montant qui change |
| `sortie` | `Cubic(0.22, 1, 0.36, 1)` | Ce qui arrive |
| `entree` | `Cubic(0.4, 0, 1, 1)` | Ce qui part, 160 ms |
| `bascule` | `Cubic(0.3, 0, 0.1, 1)` | Ce qui se transforme |
| `ressortFermoir` | masse 1, raideur 420, amortissement 26 (rapport 0,63) | Le fermoir se pose, dépasse de 8 % environ |
| `ressortPoche` | masse 1, raideur 380, amortissement 32 (rapport 0,82) | Enveloppe ou objet qui se range |

### 5.3 Mouvements nommés

| Mouvement | Description | Vibration | Mouvement réduit |
|---|---|---|---|
| **Fermoir** | Le fermoir parcourt la couture de l'ancienne à la nouvelle position, en suivant les arches, en `long`, puis `ressortFermoir` sur l'échelle (1 → 1,15 → 1) | `lightImpact` à l'arrivée | Nouvelle position immédiate |
| **Compteur** | Le montant va de l'ancienne à la nouvelle valeur | aucune | Nouvelle valeur immédiate |
| **Rangement** | Après une dépense, l'objet de l'enveloppe descend de 10 puis remonte, `ressortPoche` | aucune | Rien |
| **Ouverture** | « Je peux me l'offrir ? » grandit jusqu'à l'écran : texte effacé en 80 ms, rectangle en 380 ms `bascule`, contenu en fondu à partir de 240 ms | `selectionClick` | Fondu de 120 ms |
| **Montée** | Dépense et formulaires montent du bas, 240 ms `sortie` ; retour 180 ms `entree` | aucune | Fondu de 120 ms |
| **Avancée** | Autre écran : arrive de 32 à droite, en fondu, `moyen` | aucune | Fondu de 120 ms |
| **Onglet** | Fondu croisé de 160 ms, la pastille grandit de 0,6 à 1 en largeur | `selectionClick` | Changement immédiat |
| **Rideau** | L'aplat du splash se réduit à la carte projet (section 6.3) | aucune | Fondu de 120 ms |

Autres vibrations : `selectionClick` à chaque touche du pavé et à chaque choix ; `lightImpact` quand une dépense est enregistrée ; `mediumImpact` quand un palier est atteint ou un projet terminé. Aucune vibration pour une erreur.

### 5.4 Règles techniques

- **Rien ne retarde une saisie.** Le pavé répond dès la première image de l'écran Dépense. Toucher une enveloppe enregistre d'abord ; le compteur et le rangement se jouent ensuite, sur l'accueil.
- `Milego.reduit(context)` lit `MediaQuery.disableAnimationsOf`. Toute animation passe par ce test. Android l'active avec « Supprimer les animations ».
- Un compteur ne se joue que si la valeur change pendant que l'écran est affiché ou au retour d'une action. **Jamais à l'ouverture de l'appli.** Montants masqués : pas de compteur.
- Pendant un compteur, `semanticsLabel` donne déjà la valeur finale.
- Seuls les `Transform`, les `FadeTransition` et les `CustomPainter` (via `repaint:`) s'animent. Pas de `setState` par image, pas d'ombre ni de flou animés. Chaque zone animée est dans un `RepaintBoundary`.
- Aucune animation infinie, sauf l'attente du splash et l'indicateur de travail : `pumpAndSettle` doit se terminer.
- Retour prédictif d'Android : ne pas le bloquer. `PopScope` reste comme aujourd'hui.

---

## 6. Identité

### 6.1 La marque

Un **m** qui est aussi une **sacoche** : l'anse au-dessus, les épaules du sac, deux jambes, et la jambe centrale plus courte qui se referme sur le fermoir. On lit la lettre de près, le sac de loin.

Boîte de 96 × 96 :

- Anse : trait de 7,5, bouts ronds, `M34 24v-2a14 14 0 0 1 28 0v2`.
- Corps : `M30 23h36a20 20 0 0 1 20 20v35a6.5 6.5 0 0 1-13 0V52a9.25 9.25 0 0 0-18.5 0v8a6.5 6.5 0 0 1-13 0v-8a9.25 9.25 0 0 0-18.5 0v26a6.5 6.5 0 0 1-13 0V43a20 20 0 0 1 20-20z`.
- Fermoir : cercle, centre (48 ; 77,5), rayon 7. Son bas s'aligne sur celui des jambes.

Le dessin occupe x 10 à 86, y 4,25 à 84,5 ; son centre optique est (48 ; 44,4). Marge libre : la largeur d'une jambe (13).

| Contexte | m | Fermoir |
|---|---|---|
| Sur `palme` | blanc | `#FF7A2F` |
| Thème clair | `action` | `fermoir` |
| Thème sombre | `action` | `fermoir` |
| Une couleur | tout de la même couleur | idem |

**Logotype :** marque puis « Milego » en Outfit 700, approche −0,02 em. À l'accueil : marque de 34, texte de 23, écart de 8.

Interdits : dégradé, contour, inclinaison, fermoir d'une autre couleur, marque dans un rond en dehors du lanceur.

### 6.2 Icônes Android

- **Adaptative** (`mipmap-anydpi-v26/ic_launcher.xml`) : fond `#00573D` ; premier plan vectoriel de 108 × 108, marque à l'échelle 0,5, `translateX=30`, `translateY=31.8`.
- **Monochrome** : même dessin, une seule couleur, balise `<monochrome>`.
- **Avant Android 8** : PNG 48, 72, 96, 144 et 192, carré de rayon 22 %, marque à 62 % du côté. Remplace les `ic_launcher.png` actuels.
- **Version « Milego dev »** : même icône, fond `#0B1F18`, dans `src/debug/res`, pour ne pas confondre les deux applis.
- **Notification** : `ic_notification.xml` garde son nom, avec la marque en blanc : viewport 24, échelle 0,25, sans translation.

### 6.3 Splash

**Android 12 et plus** (`values-v31` et `values-night-v31`) : `windowSplashScreenBackground` = `#00573D`, `windowSplashScreenAnimatedIcon` = `@drawable/splash_mark`, sans fond d'icône ni image de marque. `splash_mark` : vecteur de 288 × 288, échelle 1,5, `translateX=72`, `translateY=77.4`. La marque tient dans le cercle visible de 192.

**Avant Android 12 :** `launch_background` devient une `layer-list`, fond `#00573D` et `splash_mark` centré en 288 × 288.

`NormalTheme` : `windowBackground` = `fond` clair ou sombre, pour éviter un éclair quand le clavier s'ouvre. Barres système transparentes, `SystemUiMode.edgeToEdge`, icônes claires sur l'aplat et sombres sur `fond` clair.

**Passage à Flutter**

1. `_Opening` remplace le `CircularProgressIndicator` : aplat `palme` et marque dessinée au même endroit et à la même taille (centre optique au centre de l'écran **entier**, boîte de 144). Aucun asset à charger, donc aucun saut.
2. Après 600 ms d'attente seulement, le fermoir se soulève de 10 et se referme (`ressortFermoir`), puis toutes les 1 400 ms. `Semantics(label: 'Ouverture')`.
3. Budget prêt : l'accueil est construit **derrière**, tout de suite, et reçoit déjà les touchers (`IgnorePointer` sur le rideau).
   - **Avec projet :** l'aplat se réduit en 420 ms jusqu'au rectangle de la carte projet, rayon 0 → 32, et la marque s'efface en 120 ms. L'aplat *devient* la carte.
   - **Sans projet, ou rectangle inconnu :** fondu de 200 ms.
   - **Verrouillé :** l'aplat reste, le verrou s'y affiche (section 8.13).
   - **Premier lancement :** l'aplat reste, la bienvenue commence.
   - **Problème d'ouverture :** fondu de 200 ms vers l'écran de récupération.
4. Le rideau ne se joue qu'une fois par lancement. Aucune durée minimale n'est imposée au splash.

---

## 7. Composants

État « appuyé » de tout élément cliquable : échelle 0,97 et encre du texte à 8 %. Focus clavier : anneau de 2 en `encre`, écart de 2. Cible minimale : 48 × 48.

### 7.1 Boutons

| Composant | Hauteur | Aspect | Désactivé |
|---|---|---|---|
| Principal (`FilledButton`) | 56 | `action`, rayon 20 | `surfaceCreuse`, texte `encreDouce` |
| Secondaire (`FilledButton.tonal`, `OutlinedButton`) | 52 | `menthe`, sans contour | idem |
| Texte (`TextButton`) | 48 | texte `action` | texte `encreDouce` |
| Rond d'icône | 48 × 48 | `surface` | – |
| Question | 60 | `question`, rayon 22, texte blanc | – |
| Plus | 68 × 60 | `action`, rayon 22, icône 28 | – |
| Sur l'aplat | 56 | blanc, texte `palme` | – |

Hauteurs **minimales** : le bouton grandit si le texte passe à la ligne. Un seul bouton principal par écran. Pendant un enregistrement, le bouton est désactivé sans indicateur, car l'écriture est locale.

`BottomAction` garde son API : fond `fond`, marges 24 / 12 / 24 / 12 et zone sûre. Un trait de 1 en `surfaceCreuse` apparaît en haut quand du contenu passe dessous.

### 7.2 Enveloppe (`EnvelopeTile`)

Le composant signature. Largeur `w` libre, hauteur **minimale** 142. Coordonnées, avec `h` la hauteur réelle, `c = w/2`, `t = 44` le haut de la poche et `v = 14·w/171` :

1. **Rabat** en couleur de doublure : `M4 (t+16) V(t+4) Q4 (t−3) 10 (t−7) L(c−16) 12 Q c 2 (c+16) 12 L(w−10) (t−7) Q(w−4) (t−3) (w−4) (t+4) V(t+30) H4 z`.
2. **Objet** de 84, centré, son haut à `t + v − 62`.
3. **Trait d'ombre** : la forme de la poche décalée de −2,5 en y, `#0B1F18` à 10 % (35 % en sombre).
4. **Poche** en `surfaceEnveloppe` : `M0 (t+7) Q0 (t−3) 10 t L(c−12) (t+v) Q c (t+v+4) (c+12) (t+v) L(w−10) t Q w (t−3) w (t+7) V(h−22)`, coins bas de 22.
5. **Texte** à `t + v + 8`, marges 16 à gauche et 10 à droite : nom (`corpsS`, 500, `encreDouce`, 2 lignes au plus), montant (`montantS`, `FittedBox`), note.

| État | Dessin | Texte (inchangé) |
|---|---|---|
| Normal | Objet visible | « 1 300 F/jour » ou « 40 000 F » |
| Part vite | Objet visible | Note `trending-up` « part vite » |
| Vide (0 F) | Objet descendu de 22 | « 0 F » |
| Manque | **Pas d'objet**, doublure seule | `circle-alert` et « il manque 2 000 F » en `erreur`, à la place du montant |

La poche est dessinée à la taille du contenu : le texte agrandi fait grandir l'enveloppe, il ne déborde jamais. L'ensemble est un seul bouton pour TalkBack ; l'illustration est exclue de la sémantique.

### 7.3 Couture (`StitchTrack`)

`StitchTrack(progress, stops, height)`. `progress` = solde ÷ cible, borné de 0 à 1. `stops` = montant de chaque palier ÷ cible.

- Marge latérale 12, base à `height + 14`, hauteur totale `height + 26`. `height` : 34 à l'accueil, 42 dans l'onglet Projet.
- Une arche par intervalle entre 0, les paliers et 1. Demi-ellipse de largeur `L` et de hauteur `min(height, 0,42 · L)`. Sans palier : une seule grande arche.
- **Réuni :** trait plein blanc de 4,5. **À venir :** blanc à 55 %, trait de 3,5, tirets 7, vides 8, bouts ronds.
- Départ et paliers : disques de rayon 5,5, pleins si atteints, sinon anneau de 3. Arrivée : anneau de rayon 8, trait de 4.
- Fermoir : disque de 9,5 `fermoirSurPalme`, entouré de 4 de `palme`, posé **sur l'arche** à l'abscisse de `progress`.
- Dans une arche de `a` à `b` : `θ = acos(1 − 2·(p − a)/(b − a))`, `x = centre − L/2 · cos θ`, `y = base − hauteur · sin θ`.
- Exclue de la sémantique, comme la barre actuelle : le texte « 70 % · … » dit la même chose.

Les paliers existent dans `Project.milestones` : ajouter `stops` à `ProjectCard`, calcul de présentation uniquement.

### 7.4 Réponse (`AnswerPanel`)

Panneau de rayon 32, marges 24, débordant de 8 de chaque côté. Fond selon `Verdict` :

| Verdict | Fond | Schéma |
|---|---|---|
| `yes` | `menthe` | L'objet de l'enveloppe, 72, à droite du titre |
| `yesWithTradeoff` | `lilas` | Partage du prix |
| `delaysProject` | `mangue` | Frise, puis partage du prix |
| `notNow` | `surfaceCreuse` | Partage du prix, part manquante en contour pointillé |

« Pas maintenant » est gris, jamais rouge : le produit ne juge pas.

**Frise.** Ligne de base à 74, hauteur 116. « Aujourd'hui » à gauche, anneau à 57 % (arrivée actuelle), fermoir à 87 % (nouvelle arrivée), arc de couture entre les deux avec « 12 jours » au-dessus. Les positions sont fixes : c'est un schéma, il ne doit pas trembler pendant la frappe. Dates : `card.arrival`, puis `card.arrival + projectDelayDays`. Affichée seulement si les deux existent et si le retard est d'un jour au moins. Si les étiquettes se touchent (moins de 12 d'écart), les remplacer par deux lignes sous le dessin : « Avant : 4 février 2028 », « Après : 16 février 2028 ».

**Partage du prix.** Barre de 12, segments proportionnels d'au moins 8, écart de 4 : `partEnveloppe`, `encreTeinte` (À répartir), `fermoir` (projet). Dessous, une ligne par part, précédée d'une pastille de la même couleur : les phrases existantes, plus la part de l'enveloppe (section 11). Données : `plan.fromEnvelope`, `fromUnallocated`, `fromProject`, `missing`.

Le tout reste dans le `Semantics(liveRegion: true)` actuel ; frise et barre en sont exclues.

### 7.5 Champs, choix, listes

- **`AmountField`, normal :** rempli, `surface` (ou `fond` dans une carte), rayon 18, sans contour, étiquette flottante en `legende`, valeur en 20/600 `tnum`, « F » à droite. Focus : contour de 2 en `action`. Erreur : contour de 2 en `erreur`, icône `circle-alert` et texte.
- **`AmountField(large: true)` :** valeur en `montantL`, sans fond, étiquette au-dessus. Pour les écrans dont le montant est le sujet.
- `labelText` reste dans l'`InputDecoration` : les tests et TalkBack s'en servent.
- **Champ de texte et de mot de passe :** même apparence que le normal.
- **Choix (`ChoiceChip`) :** hauteur 48, rayon 16, `surface`. Choisi : fond `encre`, texte `fond`, graisse 600. `showCheckmark: false`. Objet de 26 devant un nom d'enveloppe.
- **Carte de liste :** `surface`, rayon 24, lignes d'au moins 60, marge 18, sans séparateur. Sous-titre en `encreDouce`.
- **Interrupteur, case :** `action` actif, `controle` éteint. Case de 26, rayon 9.
- **Menu déroulant :** apparence d'un champ, `chevron-down`, menu `surface` rayon 20.

### 7.6 Barres, feuilles, messages

- **Barre haute :** 56, fond `fond`, sans élévation au défilement. Retour : bouton rond de 48 (`arrow-left`), via `ActionIconThemeData`, pour garder le widget `BackButton`. Dans Dépense, la même icône devient `x`. Titre `barre`, à gauche.
- **Titres d'onglet** (Enveloppes, Historique) : `titreL` dans la page, à 12 sous la zone sûre. Pas d'`AppBar`.
- **Barre d'onglets (`NavigationBar`) :** hauteur 72 et zone sûre, `surface`, coins hauts de 28, pastille 62 × 34 en `action`, icône active `surAction`, texte `encre` 600.
- **Boutons flottants :** 12 au-dessus de la barre d'onglets. Accueil : Question et Plus, écart de 10. Autres onglets : Plus à droite. La marge du bas est mesurée, jamais fixe : barre, zone sûre, boutons et texte agrandi compris. **Une fois la page défilée jusqu'au bout, le dernier élément est entièrement au-dessus des boutons**, à l'accueil comme sur Projet.
- **Feuille :** `surface` en clair et en sombre, rayon haut 32, poignée 36 × 4 en `controle`, marges 24. Voile `#0B1F18` à 40 %.
- **Dialogue (`AlertDialog`) :** `surface`, rayon 32, marges 24, titre `titreM`, bouton texte puis bouton principal. À partir d'une échelle de texte de 1,3, les boutons s'empilent.
- **Message (`SnackBar`) :** flottant, `message`, rayon 18, marges 16, action en 600. Il se place au-dessus des boutons flottants. 6 secondes, inchangé.

---

## 8. Écrans

Les textes existants sont inchangés, sauf mention dans la section 11.

### 8.1 Bienvenue (nouveau)

Visible quand le budget est vide, avant `SetupScreen`. Rien n'est enregistré : l'écran revient tant qu'il n'y a pas de budget. Le retour depuis l'étape 1 y ramène.

Aplat `palme`. Logotype en haut. Titre `titreXL`, trois lignes au plus. Scène au centre. En bas, sur les trois pages : points, « Créer mon budget », « J'ai déjà une sauvegarde ». **On peut commencer dès la première page** ; les deux autres se découvrent en balayant.

| Page | Titre | Texte | Scène |
|---|---|---|---|
| 1 | Sache ce que tu peux t'offrir, sans retarder ton projet | – | La sacoche ouverte, trois enveloppes : `transport` (−9°), `food` (devant), `phone` (8°) |
| 2 | Tape le montant, touche l'enveloppe, c'est noté | Tu vois tout de suite ce qu'il te reste par jour. | L'enveloppe Alimentation en 250 × 250, « 1 300 F/jour », légende « Exemple » |
| 3 | Avant d'acheter, vois combien de jours ça coûte | Milego compare le prix à tes enveloppes et à ton projet. | La frise dans un panneau `mangue`, légende « Exemple » |

**La sacoche** (390 × 470, ramenée à 92 %) : anse `#0C7552` de 20 d'épaisseur, intérieur `#003B29`, corps `#0E8560`, revers `#17986F`, couture `#7FD9B5` à 75 % (tirets 8, vides 9), patte `#064A36` de 60 cousue de `#7FD9B5`, fermoir `#FF7A2F` de rayon 15. Trois papiers, pour que rien ne se confonde : `#FFFFFF` devant, `#E3ECE7` à gauche, `#D5E2DB` à droite. Le fermoir est le seul orange. Tracés en annexe B.

**Chorégraphie, une seule fois**

| t (ms) | Mouvement |
|---|---|
| 0 → 420 | La marque du splash rejoint l'en-tête (144 → 34), « Milego » apparaît à 260 |
| 160, 220, 280 | Les lignes du titre montent de 12 en fondu, 260 chacune |
| 300 | Les boutons apparaissent en 200. **Cliquables dès cet instant** |
| 300 → 720 | La sacoche monte du bas, `ressortPoche` |
| 560, 660, 760 | Les enveloppes tombent de 220 dans la sacoche, 260 chacune, puis `ressortPoche` |
| 1 040 | La patte se referme, fermoir en `ressortFermoir`, `lightImpact` |

**En balayant,** la scène suit le doigt : page 1 → 2, l'enveloppe centrale sort de la sacoche et grandit pendant que le sac descend ; page 2 → 3, l'enveloppe s'efface, le panneau monte et le fermoir fait son bond une fois la page posée.

Mouvement réduit : tout est en place dès la première image, pages en fondu. Texte agrandi ou écran de moins de 700 de haut : la scène se réduit jusqu'à 180, puis la page défile ; les boutons restent fixes.

« Créer mon budget » : le bouton blanc grandit jusqu'à l'écran (**Ouverture**, vers `fond`).

### 8.2 Démarrage

En haut : retour et quatre segments de 6 de haut, écart de 6, remplis en `long`, avec le libellé « Étape 2 sur 4 » conservé. Titre `titreL`, texte `corps` en `encreDouce`. D'une étape à l'autre : l'ancienne part de 24 vers la gauche, la nouvelle arrive de 24, 260 ms ; l'inverse au retour.

1. **Combien d'argent as-tu aujourd'hui ?** `AmountField(large)`, focus automatique une fois la transition finie. Rien d'autre.
2. **Où va ton argent ?** Une carte par modèle : objet de 46, nom, case à droite. Toute la ligne se touche. Cochée, la carte s'ouvre sur son champ de montant (`moyen`), sans prendre le focus. « Autre enveloppe » en bouton texte à la fin.
3. **Tu économises pour quoi ?** Les trois champs, puis « Plus tard » sous « Continuer ». Dès que le montant et la cotisation sont remplis, **ne pas** afficher de date : ce calcul n'existe pas à cette étape.
4. **Voici ta répartition.** Une carte de liste : objet de 40, nom, montant. Le projet a la marque du fermoir à la place de l'objet. « À répartir » dans une carte `menthe` à part, avec son explication. À l'arrivée, les lignes se posent avec 40 ms d'écart, 8 au plus.

« Commencer » : `mediumImpact`, puis l'aplat se déploie depuis le bouton et le **Rideau** se joue vers la carte projet. C'est la seule célébration du parcours.

### 8.3 Accueil

De haut en bas : logotype et deux boutons ronds ; achats à repenser ; carte projet ; « À répartir » ; « Enveloppes » ; coach ; faire le point ; sauvegarde.

- **Carte projet :** `palme`, rayon 32, marges 22. Nom (`barre`), « Arrivée estimée » (`corpsS`, doux), date (`dateL`), couture, « 70 % · 248 000 F sur 350 000 F ». « Estimation selon ta cotisation prévue » sous la date, en `legende`. Une date avec l'année passe à 44 plutôt que de se réduire à l'infini.
- **Autres états du projet :** « Objectif atteint », « En pause », « Projet à l'arrêt » ou la demande de cotisation remplacent la date, en `titreM`. En pause : couture à 55 % et fermoir blanc. Atteint : fermoir sur l'anneau d'arrivée.
- **Sans projet :** carte `palme` plus courte, une grande arche entièrement en pointillés, fermoir au départ, bouton blanc « Créer un projet ».
- **À répartir :** carte `surface` ; à gauche, libellé et montant (`montantM`) ; à droite, « Argent reçu ». Toute la carte reste cliquable comme aujourd'hui. Négatif : montant en `erreur`, icône `circle-alert`, phrase existante dessous.
- **Enveloppes :** grille de 2 colonnes, écart de 12. **Une seule colonne** si l'échelle de texte dépasse 1,3 ou si la largeur est inférieure à 340. Construire des lignes de deux enveloppes de même hauteur, pas une `GridView` à ratio fixe.
- **Coach et rappels (`CoachPanel`) :** carte `lilas` pour le conseil du jour et les défis, `surface` pour « Faire le point » et la sauvegarde. Titre `barre`, texte `corps`, actions à droite. Un défi en cours ajoute une barre de 8 (dépensé ÷ objectif) en `encreTeinte`.
- **Achat à repenser :** carte `surface`, au-dessus du projet, avec l'objet de l'enveloppe.
- **Montants masqués :** « ••• » comme aujourd'hui. Couture et objets restent, car ils ne disent aucun montant.

Au retour d'une dépense : **Rangement** et **Compteur** sur l'enveloppe touchée. Au retour d'une cotisation : **Fermoir**, et la date change en fondu de 160 ms.

### 8.4 Dépense

L'écran le plus utilisé, donc le plus calme. Barre avec `x`. Montant `montantXL` centré, avec l'indication dessous. Enveloppes en `Wrap` centré, écart de 8 : hauteur 54, rayon 18, `surface`, objet de 34, nom en 600. Elles restent des `FilledButton`. À 0 F : objets à 45 % et texte `encreDouce` ; dès le premier chiffre, pleine couleur en 160 ms.

« Détails » ouvre la date et la note sur place. Le pavé est fixe en bas : touches transparentes, chiffres de 30/500, hauteur de 62 (50 au moins sur un petit écran), rayon 20, fond `surfaceCreuse` à l'appui. La zone du haut défile.

Chaque chiffre s'affiche **sans animation**. En modification, l'enveloppe d'origine garde sa coche.

**Enchaînement :** toucher → enregistrer → `lightImpact` → retour en 180 ms → accueil déjà à jour. Le temps ajouté à la saisie est nul.

### 8.5 Dépassement (feuille)

Titre `titreM` avec `circle-alert`, question en `corps`. Une ligne par source dans une carte `fond` : objet de 40 (fermoir pour le projet, marque pour « À répartir »), nom, « Prendre… », conséquences. Le retard du projet est en 600. « Plus tard » en bouton texte, pleine largeur. Une source choisie : `lightImpact`, la feuille se ferme et l'objet réapparaît dans l'enveloppe.

### 8.6 Je peux me l'offrir ?

« Prix » en `AmountField(large)`, « Quoi ? (facultatif) » sans fond avec un trait de 1,5, « Dans quelle enveloppe ? » avec les choix sur **une ligne qui défile** (passe en `Wrap` au-delà d'une échelle de 1,3). Choisir une enveloppe ferme le clavier : la réponse apparaît là où il était.

Première réponse : le panneau monte de 24 en `moyen`, puis le fermoir bondit de l'ancienne à la nouvelle date en `long`. Le titre et les phrases sont **lisibles dès la première image**. Ensuite, pendant la frappe, tout change sans mouvement ; seul le fond passe d'une couleur à l'autre en 160 ms.

« Ton budget a changé… » s'affiche en haut du panneau, avec `circle-alert`.

### 8.7 Enveloppes

Titre `titreL`. Les mêmes enveloppes que l'accueil, mais **en liste** pour être réordonnées : ligne `surface` de 76, rayon 20, écart de 8, objet de 46 à gauche, nom, montant à droite, poignée de 48. En déplacement : échelle 1,02, sans ombre. « Nouvelle enveloppe » en bouton texte.

**Réserves :** même ligne, objet `reserve`, résumé et date dessous, barre de 6 (mis de côté ÷ cible) en `action`. Vide : la phrase existante dans une carte `surface` avec l'objet `reserve` de 56.

### 8.8 Une enveloppe, une réserve

En haut, une grande enveloppe pleine largeur (objet de 120) qui porte le libellé, le solde en `montantL`, et les phrases existantes. Puis les actions :

- Principale : « Couvrir le manque » s'il manque de l'argent, sinon « Ajouter de l'argent ». Pour une réserve : « Payer ».
- Les autres dans une carte de liste, avec icône et chevron. « Archiver » ou « Supprimer » en dernier, texte `erreur`.

Réserve : barre de 8 sous le montant. « Prête » avec `circle-check`.

### 8.9 Formulaires (enveloppe, réserve, projet, déplacer, revenu, payer, terminer)

Une même mise en page : barre, champs avec 12 d'écart, choix, action en bas. Le montant est en `large` quand il est le sujet : Déplacer, Argent reçu, Payer, Terminer.

- **Déplacer :** « Depuis » et « Vers » dans une même carte, reliés à gauche par trois points de couture verticaux. Les conséquences sous le montant, en `corps`, précédées du fermoir quand elles concernent le projet.
- **Répartir :** une carte de liste, objet de 40, nom et champ. « À répartir » reste fixe au-dessus du bouton et compte en direct, sans animation. En trop : en `erreur`, avec icône.
- **Plus d'options :** dépliage en `moyen`.
- **Payer une réserve, terminer un projet :** au succès, `mediumImpact`. Pour un projet, le fermoir rejoint l'arrivée (**Fermoir**) avant le retour, 420 ms au plus, après l'enregistrement.

### 8.10 Projet

Aplat `palme` jusque sous la barre d'état, coins bas de 36. « Projet » en `barre`, nom en 22/600, date en `dateXL`, couture de 42. Dessous, sur `fond` :

1. « Encore 102 000 F à réunir » en `titreS`, rythme en `encreDouce`.
2. « Cotiser » (ou « Reprendre ») et « Ajuster le projet » côte à côte ; empilés si le texte dépasse 1,3 ou ne tient pas.
3. Paliers : carte de liste, disque coché ou vide, nom, montant et date.
4. Derniers mouvements : carte de liste.
5. Carte de liste des autres actions : « Retirer de l'argent », « Mettre en pause », « Terminer le projet », « Archiver ».

Palier atteint : son disque se remplit, `mediumImpact`, une seule fois, au moment de la cotisation.

**Vide :** aplat, grande arche en pointillés, texte existant en blanc, bouton blanc « Créer un projet ».

### 8.11 Historique

Titre `titreL`. Lignes groupées par jour : un en-tête par date (`formatDay`, première lettre en capitale) puis une carte de liste. Ligne : objet de 40 (ou icône `arrow-down-left` pour un revenu, `arrow-left-right` pour un déplacement, dans un disque `menthe`), titre, note, montant à droite, menu d'actions. Une dépense garde le signe moins écrit par `formatFrancs`, un revenu est en `action`. Garder un `ListView.builder` : une ligne par élément, coins arrondis selon la position, pour 5 000 mouvements.

Vide : enveloppe `other` sans objet, 120 de large, phrase existante.

### 8.12 Réglages, statistiques, sauvegarde

- **Réglages :** quatre groupes en cartes de liste, sans titres nouveaux : début du mois et faire le point ; verrou ; sauvegarder et importer, avec la date de sauvegarde en dessous ; statistiques. La phrase sur les données avec `shield-check`. « Tout supprimer » seul, texte `erreur`.
- **Suppression :** dialogue, bouton `erreur` / `surErreur`, actif seulement une fois le mot écrit.
- **Statistiques :** trois lignes en carte. Les semaines gardent leur ligne de texte, avec une barre de 8 proportionnelle en `action`.
- **Sauvegarder, importer :** pendant le travail, `LinearProgressIndicator` de 6, arrondi, et bouton désactivé. Fichier lu : carte `menthe` avec `circle-check`, titre et contenu. Erreur : carte `surface`, `circle-alert`, texte `erreur`.

### 8.13 Verrou, récupération, dates

- **Verrou :** le même aplat que le splash, marque de 96, « Milego est verrouillé » en `titreM` blanc, bouton blanc. Quand l'appli passe derrière une autre : l'aplat et la marque seulement. À l'ouverture : le fermoir se soulève de 10 en 160 ms, puis fondu de 160 ms. Si l'accès est refusé, rien ne bouge.
- **Récupération :** fond `fond`, marque de 56 en `action` avec le fermoir détaché (12 plus bas), titre `titreL`, texte, puis les boutons existants. Le ton reste calme : « Rien n'a été effacé » en 600.
- **Confirmation de date, remboursement, échéance, défi, archivage :** dialogue de la section 7.6, textes inchangés.
- **Choix d'une date :** `DatePicker` de Flutter, thémé avec les jetons, rayon 32.
- **Chargement :** seul le splash attend. Aucun squelette, aucun indicateur dans les onglets.

---

## 9. Accessibilité

- Contrastes de la section 2.2, dans les deux thèmes.
- À 200 % : une colonne, boutons empilés, aucune hauteur fixe sur un conteneur de texte.
- Illustrations, couture et frise exclues de TalkBack ; le texte voisin dit tout.
- Chaque état a une icône et un texte, jamais la couleur seule.
- Mouvement réduit : colonne dédiée de la section 5.3.
- `accessibility_test.dart` et `masking_test.dart` passent, avec la bienvenue ajoutée à la liste des écrans.

---

## 10. Ordre d'implémentation

Chaque lot se livre seul, avec `flutter analyze` et `flutter test` au vert.

### Lot 1 : fondations
Polices, icônes, illustrations et licences ; `MilegoColors`, `ColorScheme`, `TextTheme`, thèmes des composants ; `core/motion.dart` ; `artOf`.
- [ ] Les quatre Outfit et `MilegoIcons` sont embarquées, avec leurs licences dans `LicenseRegistry`.
- [ ] Un test charge `Outfit-Bold` et vérifie que `11 111 F` et `99 999 F` ont la même largeur.
- [ ] Un test calcule les contrastes de la section 2.2 depuis les jetons.
- [ ] Les écrans existants fonctionnent avec le nouveau thème, sans changement de mise en page.
- [ ] L'APK arm64 grossit de moins de 600 Ko.

### Lot 2 : identité et splash
Marque, icônes de lancement, splash natif, `_Opening`, verrou, récupération.
- [ ] Une capture vidéo à 60 images par seconde ne montre aucun saut de la marque entre Android et Flutter, avant et après Android 12.
- [ ] L'icône thémée fonctionne sur Android 13 et plus.
- [ ] Le temps d'ouverture n'augmente pas (section 11 du PRD : moins de 2 s).

### Lot 3 : accueil et navigation
Enveloppe, couture, carte projet, barre d'onglets, boutons flottants, coach, onglet Projet.
- [ ] Les quatre états de l'enveloppe et les cinq états du projet sont couverts par des tests.
- [ ] Aucun débordement à 320 × 640, 360 × 640 et 390 × 844, à 100 % et 200 %, en clair et en sombre.
- [ ] Le fermoir est à la bonne place avec 0, 1 et 5 paliers.

### Lot 4 : saisie et réponse
Dépense, dépassement, « Je peux me l'offrir ? ».
- [ ] Un test tape un chiffre pendant la transition d'entrée, et il est pris en compte.
- [ ] Une dépense courante demande toujours 3 gestes au plus.
- [ ] Les quatre verdicts sont affichés avec leur fond et leur schéma ; les phrases existantes sont intactes.

### Lot 5 : bienvenue et démarrage
- [ ] « Créer mon budget » répond dès 300 ms, sans attendre la chorégraphie.
- [ ] Le parcours complet tient toujours en moins de 3 minutes.
- [ ] Le retour va de l'étape 1 à la bienvenue, en gardant ce qui a été tapé.

### Lot 6 : autres écrans
Enveloppes, détails, formulaires, historique, réglages, statistiques, sauvegarde.
- [ ] Aucun écran n'utilise encore `Icons.`, `Card.outlined` ou une couleur en dur.
- [ ] L'historique défile sans image perdue notable avec 5 000 mouvements, en mode profil.

### Lot 7 : mouvement
Rideau, Ouverture, Fermoir, Compteur, Rangement, vibrations.
- [ ] Avec « Supprimer les animations », chaque écran est utilisable et rien ne se déplace.
- [ ] En mode profil, sur un téléphone d'entrée de gamme, 95 % des images des animations tiennent en 16 ms.
- [ ] Le temps médian de saisie (*Mes statistiques*) n'augmente pas.

Les lots 1 à 6 sont complets sans le lot 7 : les changements y sont immédiats.

### Tests à adapter

| Cause | Où |
|---|---|
| Icônes `Icons.mail_outline`, `savings_outlined`, `receipt_long_outlined`, `home_outlined`, `settings_outlined`, `error_outline` → `MilegoIcons` | `accessibility_test`, `masking_test`, `storage_failure_test`, et les tests de `home`, `history`, `stats`, `checkup`, `envelopes`, `reserves`, `project` ; `integration_test/loop_test` |
| La bienvenue précède l'étape 1 : toucher « Créer mon budget » | `setup_test`, `accessibility_test` (démarrage), `launcher_test:119`, `settings_test:48`, `integration_test/daily_test`. Les tests qui touchent « J'ai déjà une sauvegarde » au premier écran restent valables |

`Icons.edit_outlined` appartient au sélecteur de date de Flutter : il ne change pas. À garder pour les tests : `BackButton`, `ChoiceChip`, `FilledButton` dans Dépense, `InkWell` autour de chaque touche du pavé, `CheckboxListTile` dans la sauvegarde, `LinearProgressIndicator`, `DropdownButtonFormField`, `SwitchListTile`.

---

## 11. Changements de texte

| Où | Ancien | Nouveau |
|---|---|---|
| Bienvenue | – | Les trois titres, deux textes et « Exemple » (section 8.1) |
| Bienvenue | – | « Créer mon budget » |
| Étape 1 | « J'ai déjà une sauvegarde » | Déplacé sur la bienvenue, même texte |
| Réponse, partage du prix | – | « 5 000 F viennent de Loisirs. » (« d'Alimentation » devant une voyelle) avant les phrases existantes. Ajouté par le composant, **pas** dans `AffordAnswer.lines` |
| Réponse, frise | – | « Aujourd'hui », « 12 jours » (« 1 jour »), les deux dates ; « Avant : … », « Après : … » si la place manque |
| Historique | « hier · note » sous chaque ligne | « Hier » en en-tête du jour, « note » sous la ligne |
| Ouverture | – | « Ouverture », pour TalkBack seulement |

Tout le reste est conservé mot pour mot. `docs/testeurs.md` reste juste : « Au premier écran : *J'ai déjà une sauvegarde* ».

---

## 12. À vérifier sur un vrai téléphone

- Le passage du splash natif à Flutter, surtout avant Android 12 et avec la barre à trois boutons.
- La fluidité du rideau et de la bienvenue sur un appareil à 3 Go de RAM.
- La lecture de la marque en 48 dp sur un fond d'écran chargé.
- Le sens de la sacoche et de la couture auprès de deux ou trois testeurs, sans explication.

---

## Annexe A : polices

Fichiers prêts, tant que le dossier temporaire existe : `/tmp/claude-1000/s/695447661361/scratchpad/handoff/fonts/`. Pour les refaire : `pip install fonttools`, puis les scripts ci-dessous.

- Outfit : `https://raw.githubusercontent.com/google/fonts/main/ofl/outfit/Outfit%5Bwght%5D.ttf` et `OFL.txt` du même dossier.
- Lucide : paquet npm `lucide-static` 1.97.0, fichiers `font/lucide.ttf`, `font/codepoints.json` et `LICENSE`.

### `build_outfit.py`

```python
"""Outfit variable -> 4 statiques latins, avec U+202F et tnum. usage: build_outfit.py SRC OUTDIR"""
import sys, os
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.subset import Subsetter, Options
src, out = sys.argv[1:3]; os.makedirs(out, exist_ok=True)
for name, w in {'Regular': 400, 'Medium': 500, 'SemiBold': 600, 'Bold': 700}.items():
    f = instantiateVariableFont(TTFont(src), {'wght': w}, updateFontNames=True)
    f.setGlyphOrder(f.getGlyphOrder() + ['nnbsp'])
    f['glyf'].glyphs['nnbsp'] = Glyph(); f['hmtx'].metrics['nnbsp'] = (190, 0)
    f['maxp'].numGlyphs = len(f.getGlyphOrder())
    for t in f['cmap'].tables:
        if t.isUnicode(): t.cmap[0x202F] = 'nnbsp'
    o = Options(); o.layout_features = ['kern', 'liga', 'ccmp', 'mark', 'mkmk', 'tnum']; o.name_IDs = ['*']
    s = Subsetter(o); s.populate(unicodes=[*range(0x20, 0x180), 0x2BC, *range(0x2010, 0x203B), 0x20AC, 0x2190, 0x2192, 0x2212, 0xD7]); s.subset(f)
    f.save(f'{out}/Outfit-{name}.ttf')
```

### `build_icons.py`

```python
"""lucide.ttf -> sous-ensemble. usage: build_icons.py LUCIDE_TTF OUT.ttf"""
import sys, json, os
from fontTools.ttLib import TTFont
from fontTools.subset import Subsetter, Options
N="house mail flag receipt-text eye eye-off settings plus delete check chevron-right chevron-down arrow-left x arrow-down-left arrow-left-right trending-up circle-alert circle-check circle lock lock-open calendar pencil ellipsis-vertical grip-vertical shield-check download upload chart-no-axes-column trash-2 pause play archive piggy-bank scale key-round hand-coins minus lightbulb trophy bell".split()
c=json.load(open(os.path.join(os.path.dirname(sys.argv[1]),'codepoints.json')))
m={n:c[n] for n in N if n in c}; print('absents',[n for n in N if n not in c])
f=TTFont(sys.argv[1]);del f['GSUB']  # ligatures inutiles, table hors norme
s=Subsetter(Options());s.populate(unicodes=m.values());s.subset(f)
for n,g in f['glyf'].glyphs.items():  # Lucide laisse la marge gauche à 0 : les icônes seraient décalées
    g.expand(f['glyf']); f['hmtx'].metrics[n]=(f['hmtx'].metrics[n][0],getattr(g,'xMin',0))
f['head'].flags&=~2
for r in f['name'].names:
    if r.nameID in(1,4,6): r.string='MilegoIcons'
f.save(sys.argv[2])
for n,u in m.items(): print(f'{n} 0x{u:04x}')
```

### Codes de `MilegoIcons`

| Icône | Code |
|---|---|
| `house` | `0xe0f5` |
| `mail` | `0xe10f` |
| `flag` | `0xe0d1` |
| `receipt-text` | `0xe5ac` |
| `eye` | `0xe0ba` |
| `eye-off` | `0xe0bb` |
| `settings` | `0xe154` |
| `plus` | `0xe13d` |
| `delete` | `0xe0ae` |
| `check` | `0xe06c` |
| `chevron-right` | `0xe06f` |
| `chevron-down` | `0xe06d` |
| `arrow-left` | `0xe048` |
| `x` | `0xe1b2` |
| `arrow-down-left` | `0xe043` |
| `arrow-left-right` | `0xe24a` |
| `trending-up` | `0xe191` |
| `circle-alert` | `0xe077` |
| `circle-check` | `0xe226` |
| `circle` | `0xe076` |
| `lock` | `0xe10b` |
| `lock-open` | `0xe10c` |
| `calendar` | `0xe063` |
| `pencil` | `0xe1f9` |
| `ellipsis-vertical` | `0xe0b7` |
| `grip-vertical` | `0xe0eb` |
| `shield-check` | `0xe1ff` |
| `download` | `0xe0b2` |
| `upload` | `0xe19e` |
| `chart-no-axes-column` | `0xe068` |
| `trash-2` | `0xe18e` |
| `pause` | `0xe12e` |
| `play` | `0xe13c` |
| `archive` | `0xe041` |
| `piggy-bank` | `0xe13a` |
| `scale` | `0xe212` |
| `key-round` | `0xe4a3` |
| `hand-coins` | `0xe5b8` |
| `minus` | `0xe11c` |
| `lightbulb` | `0xe1c2` |
| `trophy` | `0xe373` |
| `bell` | `0xe059` |

```yaml
flutter:
  assets:
    - path: assets/art/
      transformers:
        - package: vector_graphics_compiler
  fonts:
    - family: Outfit
      fonts:
        - { asset: assets/fonts/Outfit-Regular.ttf, weight: 400 }
        - { asset: assets/fonts/Outfit-Medium.ttf, weight: 500 }
        - { asset: assets/fonts/Outfit-SemiBold.ttf, weight: 600 }
        - { asset: assets/fonts/Outfit-Bold.ttf, weight: 700 }
    - family: MilegoIcons
      fonts:
        - { asset: assets/fonts/MilegoIcons.ttf }
```

Affichage : `VectorGraphic(loader: AssetBytesLoader('assets/art/food.svg'))`.

---

## Annexe B : tracés

Un fichier par objet dans `assets/art/`. Copies prêtes : `/tmp/claude-1000/s/695447661361/scratchpad/handoff/art/`.

### `food.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><path d="M20 78C8 58 10 34 24 18c10 10 14 30 10 60z" fill="#1F7A4D"/><path d="M24 18c4 18 4 40 2 60" stroke="#3FAE75" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M36 80C26 60 30 38 42 26c8 14 10 34 4 54z" fill="#2F9E63"/><g transform="rotate(20 62 50)"><rect x="47" y="2" width="27" height="92" rx="13.5" fill="#DE9A4B"/><path d="M47 16a13.5 13.5 0 0 1 10-13v91a13.5 13.5 0 0 1-10-13z" fill="#C67F35"/><path d="M55 21l13-7M55 38l13-7M55 55l13-7M55 72l13-7" stroke="#F8DCA8" stroke-width="5.5" stroke-linecap="round"/></g><circle cx="42" cy="70" r="21" fill="#E5482F"/><path d="M26 83a21 21 0 0 1-1-26c1 14 9 26 27 32a21 21 0 0 1-26-6z" fill="#C5351F"/><ellipse cx="50" cy="60" rx="5" ry="3.4" transform="rotate(28 50 60)" fill="#F88C74"/><path d="M42 53c-4-5-9-5-12-3 4 1 6 3 8 6-1 3 0 5 1 7 2-2 3-4 4-6 3 1 6 1 9-1-3-1-5-3-10-3z" fill="#14603A"/></g></svg>
```

### `transport.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><path d="M12 60C12 32 28 14 51 14s38 17 38 43v10c0 8-5 13-13 13H28c-10 0-16-8-16-20z" fill="#2F6BE4"/><path d="M12 60C12 32 28 14 51 14c-15 6-24 22-24 44 0 9 2 16 6 22h-5c-10 0-16-8-16-20z" fill="#1F52BD"/><path d="M56 14.4c7 .9 13.4 3.5 18.6 7.4C66 27 61 32 59 38l-10-1c1-9 3-17 7-22.6z" fill="#fff"/><path d="M42 42c0-5 4-8 9-8h32c4 6 6 14 6 23v3H56c-9 0-14-7-14-18z" fill="#10231C"/><path d="M52 40h22c3 0 5 1.5 6.5 4H50c-1-2 0-4 2-4z" fill="#5E7C71"/><circle cx="30" cy="58" r="5" fill="#fff"/></g></svg>
```

### `rent.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><g transform="rotate(194 50 50)"><path fill-rule="evenodd" d="M50 4a25 25 0 0 1 8.5 48.5V96h-17V52.5A25 25 0 0 1 50 4zm0 12a9 9 0 1 0 0 18 9 9 0 0 0 0-18z" fill="#F2B632"/><path d="M58.5 66h13v10h-13zM58.5 82h10v9h-10z" fill="#F2B632"/><path d="M58.5 52.5L52 54v42h6.5z" fill="#D5931B"/><path d="M40 11c-4 2-7 6-8 10" stroke="#FFE3A0" stroke-width="4" stroke-linecap="round" fill="none"/></g><path d="M46 72c8-14 20-20 30-16" stroke="#7B8F87" stroke-width="3" fill="none"/><g transform="rotate(-12 78 70)"><rect x="66" y="52" width="24" height="36" rx="7" fill="#8C7BEA"/><circle cx="78" cy="59" r="2.6" fill="#fff"/></g></g></svg>
```

### `health.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><g transform="rotate(-10 34 50)"><rect x="10" y="20" width="48" height="70" rx="9" fill="#C9D3E6"/><path d="M10 29a9 9 0 0 1 9-9h6v70h-6a9 9 0 0 1-9-9z" fill="#B2BFD8"/><g fill="#fff"><circle cx="24" cy="35" r="7.5"/><circle cx="44" cy="35" r="7.5"/><circle cx="24" cy="55" r="7.5"/><circle cx="44" cy="55" r="7.5"/></g></g><g transform="rotate(24 70 50)"><path d="M56 50V28a14 14 0 0 1 28 0v22z" fill="#0F8F63"/><path d="M56 50h28v26a14 14 0 0 1-28 0z" fill="#F6FBF8"/><path d="M56 50V28a14 14 0 0 1 7-12v34z" fill="#0A7450"/><path d="M56 50h7v38a14 14 0 0 1-7-12z" fill="#DCE8E2"/><path d="M76 24v14" stroke="#7FD9B5" stroke-width="4" stroke-linecap="round"/></g></g></svg>
```

### `phone.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><g transform="rotate(8 50 50)"><rect x="28" y="6" width="46" height="90" rx="10" fill="#10231C"/><rect x="32" y="10" width="38" height="82" rx="6.5" fill="#BFEAD5"/><path d="M32 48l38-24V16.5a6.5 6.5 0 0 0-6.5-6.5h-25a6.5 6.5 0 0 0-6.5 6.5z" fill="#D9F5E7"/><circle cx="51" cy="15" r="2.2" fill="#10231C"/></g><path d="M12 32c0-7 5-11 11-11h26c7 0 11 4 11 11v10c0 7-4 11-11 11H31l-10 9v-9c-6 0-9-4-9-11z" fill="#8C7BEA"/><g fill="#fff"><circle cx="26" cy="37" r="3.4"/><circle cx="36" cy="37" r="3.4"/><circle cx="46" cy="37" r="3.4"/></g></g></svg>
```

### `family.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><g transform="rotate(10 58 48)"><rect x="32" y="12" width="54" height="72" rx="5" fill="#D9CFC2"/></g><g transform="rotate(-7 46 48)"><rect x="17" y="10" width="58" height="76" rx="5" fill="#FFFDF9"/><rect x="23" y="16" width="46" height="48" rx="2.5" fill="#F7B8C6"/><circle cx="62" cy="24" r="4.5" fill="#FFE9A8"/><path d="M25 64c0-12 5-18 12-18s12 6 12 18z" fill="#6A58D6"/><circle cx="37" cy="37" r="8" fill="#6B3E26"/><path d="M29 37a8 8 0 0 1 16-1c-5 0-8-2-10-4-1 2-3 4-6 5z" fill="#1B120D"/><path d="M45 64c0-9 4-14 10-14s10 5 10 14z" fill="#F0B030"/><circle cx="55" cy="43" r="6.3" fill="#8A5434"/><path d="M48.7 43a6.3 6.3 0 0 1 12.6 0c-3-.5-5-2-6-3.5-1.5 2-3.5 3.2-6.6 3.5z" fill="#1B120D"/></g></g></svg>
```

### `fun.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><circle cx="50" cy="52" r="38" fill="#FBFDFC"/><g fill="#10231C"><path d="M50 36l15.2 11-5.8 17.9H40.6L34.8 47z"/><path d="M50 22l-13-6.5a38 38 0 0 1 26 0zM80.4 44.1l2-14.4a38 38 0 0 1 5.5 24zM68.8 79.9l14.2-4.4A38 38 0 0 1 62.5 88zM31.2 79.9L17 75.5A38 38 0 0 0 37.5 88zM19.6 44.1l-2-14.4a38 38 0 0 0-5.5 24z"/></g><path d="M50 36V22M65.2 47l15.2-2.9M59.4 64.9l9.4 15M40.6 64.9l-9.4 15M34.8 47l-15.2-2.9" stroke="#10231C" stroke-width="2.6"/><path d="M50 14a38 38 0 1 0 29 62.5C52 82 26 60 34 17.5A38 38 0 0 1 50 14z" fill="#10231C" opacity=".1"/></g></svg>
```

### `other.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g><g transform="rotate(12 50 50)"><path d="M34 22L46 9a6 6 0 0 1 9 0l12 13a8 8 0 0 1 2 5v61a8 8 0 0 1-8 8H40a8 8 0 0 1-8-8V27a8 8 0 0 1 2-5z" fill="#E9B67C"/><path d="M34 22L46 9c-3 5-4 12-4 20v67h-2a8 8 0 0 1-8-8V27a8 8 0 0 1 2-5z" fill="#D39A5A"/><circle cx="50.5" cy="24" r="5" fill="#fff"/><path d="M46 44h15M46 54h15M46 64h9" stroke="#9A6830" stroke-width="3.6" stroke-linecap="round"/></g><path d="M56 25C66 8 80 8 84 18s-8 16-14 10" stroke="#5E7C71" stroke-width="3" fill="none" stroke-linecap="round"/></g></svg>
```

### `reserve.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100"><g transform="rotate(-6 50 50)"><rect x="18" y="16" width="64" height="74" rx="9" fill="#fff"/><path d="M18 25a9 9 0 0 1 9-9h46a9 9 0 0 1 9 9v13H18z" fill="#E5482F"/><g fill="#C9D6D0"><circle cx="32" cy="50" r="4"/><circle cx="44" cy="50" r="4"/><circle cx="56" cy="50" r="4"/><circle cx="68" cy="50" r="4"/><circle cx="32" cy="63" r="4"/><circle cx="44" cy="63" r="4"/><circle cx="68" cy="63" r="4"/></g><circle cx="56" cy="63" r="7.5" fill="#00573D"/><g stroke="#10231C" stroke-width="5" stroke-linecap="round"><path d="M34 11v11M66 11v11"/></g></g></svg>
```

### `mark.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96" width="96" height="96"><path d="M34 24v-2a14 14 0 0 1 28 0v2" fill="none" stroke="#FFFFFF" stroke-width="7.5" stroke-linecap="round"/>
<path d="M30 23h36a20 20 0 0 1 20 20v35a6.5 6.5 0 0 1-13 0V52a9.25 9.25 0 0 0-18.5 0v8a6.5 6.5 0 0 1-13 0v-8a9.25 9.25 0 0 0-18.5 0v26a6.5 6.5 0 0 1-13 0V43a20 20 0 0 1 20-20z" fill="#FFFFFF"/><circle cx="48" cy="77.5" r="7" fill="#FF7A2F"/></svg>
```

### La sacoche ouverte, 390 × 470

Ordre : anse, couture de l'anse, intérieur, **puis les trois enveloppes**, puis corps, revers, couture, patte, fermoir. Enveloppes, avec `t = 66`, objet de 104 et hauteur 170 : `transport` à (24 ; 168), largeur 152, −9° ; `phone` à (214 ; 160), largeur 148, 8° ; `food` à (117 ; 112), largeur 156, −1°.

```svg
<path d="M98 250C70 60 130 18 195 18s125 42 97 232" fill="none" stroke="#0C7552" stroke-width="20"/>
<path d="M98 250C70 60 130 18 195 18s125 42 97 232" fill="none" stroke="#5FC39A" stroke-width="2.500" stroke-dasharray="7 8" stroke-linecap="round" opacity=".7"/>
<path d="M34 236q0-18 18-18h286q18 0 18 18v60H34z" fill="#003B29"/>
<path d="M22 282q0-16 16-14 157 26 314 0 16-2 16 14v106q0 56-56 56H78q-56 0-56-56z" fill="#0E8560"/>
<path d="M22 282q0-16 16-14 157 26 314 0 16-2 16 14v16q-173 30-346 0z" fill="#17986F"/>
<path d="M38 316q157 24 314 0v70q0 42-42 42H80q-42 0-42-42z" fill="none" stroke="#7FD9B5" stroke-width="2.600" stroke-dasharray="8 9" stroke-linecap="round" opacity=".75"/>
<path d="M165 262h60v66a30 30 0 0 1-60 0z" fill="#064A36"/>
<circle cx="195" cy="328" r="15" fill="#FF7A2F"/>
```

---

## Annexe C : ce que l'implémentation a changé

- **Noms.** Les jetons sont en anglais dans le code, comme le reste : `fond` → `ground`, `surfaceEnveloppe` → `paper`, `surfaceCreuse` → `sunken`, `encre` → `ink`, `menthe` → `mint`, `lilas` → `lilac`, `mangue` → `mango`, `fermoir` → `clasp`, `controle` → `control`.
- **La sacoche.** `food` est devant : c'est l'enveloppe qui grandit vers la page 2, sans changer d'objet en route.
- **Texte agrandi.** Les touches du pavé s'arrêtent à 150 % et les plus grands titres entre 125 % et 150 %. À partir du seuil « grand texte », les marges de page passent de 24 à 16 et les illustrations des listes s'effacent, pour ne jamais couper un mot.
- **Listes.** Un montant qui ne tient pas à côté du nom passe dessous.
- **Terminer un projet.** Le fermoir rejoint le bout de la couture en 420 ms, une fois l'enregistrement fait.
- **Tests.** Ils chargent les vraies polices : celle de Flutter par défaut est deux fois plus large qu'Outfit et fausse les débordements. `launcher_test` attend plus longtemps l'écriture réelle en base.

**Reste à vérifier :** la section 12, et la fluidité en mode profil sur un vrai téléphone (lot 7).
