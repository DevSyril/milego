# PRD : appli mobile de gestion de budget

| | |
|---|---|
| Version du document | 0.4, à valider |
| Date | 30 décembre 2026 |
| Nom du produit | À définir |
| Plateforme | Flutter, Android d'abord |

**Lecture :** la partie A est commune aux deux jalons. La partie B décrit la V1, la partie C la V2. Les points marqués **[Hypothèse]** n'ont pas encore été validés.

---

# Partie A : cadre commun

## 1. Vision

La plupart des applis de budget répondent à « où est passé mon argent ? ». Celle-ci répond à :

> **« Qu'est-ce que je peux me permettre maintenant, sans retarder mon projet ? »**

Trois éléments forment une boucle :

1. **Les enveloppes** disent ce qui est disponible.
2. **Le projet** dit pourquoi on se retient.
3. **Le coach** repère où économiser et traduit l'économie en jours gagnés sur le projet.

## 2. Utilisateur cible

**[Hypothèse]** Jeune actif urbain au Togo, avec un salaire et parfois des revenus d'appoint irréguliers. Il paie en espèces et en Mobile Money, sur un Android d'entrée ou de milieu de gamme, avec une connexion intermittente. Il économise pour un projet précis : moto, voyage, matériel, formation.

Si la cible devient le commerçant à revenus quotidiens, il faut revoir les périodes (jour ou semaine au lieu du mois) et séparer l'argent personnel de la caisse.

## 3. Principes

- **Hors ligne d'abord.** Toute la V1 fonctionne sans réseau ni compte.
- **L'appli suit l'argent, elle ne le détient jamais.** Ni dépôt, ni transfert, ni paiement.
- **Le code calcule, l'IA explique.** Aucun montant ni aucune date n'est produit par un modèle.
- **Saisir doit être presque instantané.** La lassitude de la saisie est le premier risque du produit.
- **Aucun jugement.** Le coach informe et propose, il ne culpabilise pas.

## 4. Anti-objectifs

Le produit aura échoué, même s'il fonctionne, si :

- il ressemble à un logiciel de comptabilité ;
- l'utilisateur doit configurer longtemps avant d'en tirer quelque chose ;
- le coach pousse à réduire des dépenses essentielles, comme la santé ou l'alimentation ;
- des données financières quittent le téléphone sans action explicite.

## 5. Vocabulaire

| Terme | Définition |
|---|---|
| **À répartir** | Argent reçu, pas encore affecté |
| **Enveloppe courante** | Argent réservé à un usage régulier, sur une période |
| **Réserve** | Argent mis de côté pour une dépense future datée |
| **Projet** | Objectif d'épargne, avec un montant cible |
| **Cotisation** | Somme versée au projet |
| **Rythme du projet** | Cotisation moyenne par jour, retraits non déduits |
| **Mois budgétaire** | Mois commençant au jour choisi dans les réglages (le 1er par défaut) |

**Règle d'or, vraie à tout moment :**

`Solde total = À répartir + Σ enveloppes + Σ réserves + projet`

## 6. Répartition entre les jalons

| Fonction | V1 | V2 |
|---|---|---|
| Enveloppes et réserves | ✅ | |
| Projet | 3 actifs au plus, dont un principal | Partagés |
| « Je peux me l'offrir ? » | ✅ | |
| Coach | Règles | IA locale optionnelle |
| Saisie | Manuelle rapide | Voix et SMS Mobile Money |
| Comptes (espèces, Mobile Money, banque) | Solde global | ✅ |
| Météo du mois | | ✅ |
| Tontine, prêts entre proches | | ✅ |

## 7. Approches étudiées

| Approche | Avantage | Limite | Décision |
|---|---|---|---|
| **Boucle centrale d'abord, IA ensuite** | Teste vite la promesse et la saisie | Le coach V1 est moins conversationnel | **Retenue** |
| IA locale dès la V1 | Effet de démonstration | Téléchargement lourd, téléphones modestes exclus, valeur de base non prouvée | Écartée |
| Lecture des SMS dès la V1 | Moins de saisie | Autorisation Google Play incertaine, Android seulement, espèces non couvertes | Reportée en V2 |

---

# Partie B : jalon V1, « La boucle »

## 8. Objectif

Prouver qu'une personne continue de saisir ses dépenses pendant un mois parce qu'elle voit leur effet sur son projet.

## 9. Fonctionnalités

### 9.1 Démarrage

1. Saisir l'argent disponible aujourd'hui.
2. Choisir des enveloppes parmi des modèles : alimentation, transport, loyer, santé, communication, famille, loisirs.
3. Créer un projet : nom, montant cible, cotisation mensuelle prévue.

**Critères d'acceptation**
- Le parcours se termine en moins de 3 minutes.
- Le projet peut être ignoré et créé plus tard.
- Aucun compte, numéro ou e-mail n'est demandé.

### 9.2 Saisie d'une dépense

- Un bouton permanent ouvre le pavé numérique. L'utilisateur saisit le montant, puis touche une enveloppe : c'est enregistré.
- La note et la date sont facultatives. La date du jour est appliquée par défaut.
- Les enveloppes les plus utilisées apparaissent en premier.
- Une dépense se modifie, se supprime ou s'annule juste après la saisie.

**Critères d'acceptation**
- Une dépense courante demande au plus 3 gestes en plus des chiffres.
- L'effet sur l'enveloppe s'affiche immédiatement.

### 9.3 Revenus et répartition

À chaque rentrée d'argent, l'appli propose une répartition :

1. d'abord les réserves, à hauteur de la part du mois budgétaire non encore versée ;
2. puis les montants fixes, à hauteur de ce qui n'a pas encore été versé pendant le mois budgétaire ;
3. puis, sur ce qui reste, les pourcentages ;
4. le solde va dans « À répartir ».

Chaque enveloppe, comme le projet, reçoit soit un **montant fixe**, soit un **pourcentage**, soit rien. Le montant fixe est exprimé par mois budgétaire, ou par semaine pour une enveloppe hebdomadaire : l'appli verse alors de quoi couvrir les semaines du mois. Le montant fixe convient aux charges stables, comme le loyer.

Exemple : pour un revenu de 150 000 F, avec 15 000 F de réserves, un loyer fixe de 40 000 F, 50 % pour l'alimentation et 20 % pour le projet, il reste 95 000 F après les réserves et le loyer. L'alimentation reçoit 47 500 F, le projet 19 000 F et « À répartir » 28 500 F.

**Règles**
- L'utilisateur peut modifier la proposition avant de la confirmer.
- La somme des pourcentages ne dépasse pas 100 %.
- Si le revenu ne couvre pas toutes les réserves, la plus proche échéance passe en premier.
- S'il ne couvre pas tous les montants fixes, les enveloppes essentielles passent en premier, puis les autres dans l'ordre choisi par l'utilisateur.
- Si « À répartir » est négatif (section 9.9), il est d'abord ramené à zéro.
- **Revenu en avance :** s'il arrive dans les 5 derniers jours du mois budgétaire, l'appli demande s'il compte pour le mois suivant. Dans ce cas, la répartition couvre les besoins du mois suivant. Cet argent n'entre dans aucun calcul d'enveloppe avant le début de ce mois.
- Les parts sont arrondies au franc inférieur ; les francs restants vont dans « À répartir ».

### 9.4 Enveloppes courantes

- Période : le mois budgétaire ou la semaine, du lundi au dimanche.
- **Enveloppe hebdomadaire :** l'argent reçu pour le mois est partagé à parts égales entre les semaines restantes. L'appli montre la part de la semaine en cours, et un dépassement réduit les semaines suivantes. Une semaine appartient au mois de son lundi. L'argent que l'utilisateur ajoute lui-même est entièrement pour la semaine en cours : couvrir le dépassement affiché suffit à revenir à zéro.
  Exemple : 10 000 F par semaine et un salaire le 1er avril donnent 40 000 F, pour les semaines du 5, du 12, du 19 et du 26. Celle du 5 affiche 10 000 F, soit 1 400 F par jour.
- Deux types d'enveloppe :
  - **au fil des jours** (par défaut) : l'appli affiche un rythme conseillé ;
  - **paiement unique** (par défaut pour le loyer) : l'appli affiche le solde, sans rythme par jour.
- **Rythme conseillé** = solde ÷ jours restants, aujourd'hui inclus, arrondi à la centaine inférieure.
  Exemple : 12 000 F pour 9 jours donnent 1 300 F par jour.
- Une enveloppe peut être marquée **essentielle** : le coach ne propose alors jamais de la réduire. C'est le réglage par défaut pour l'alimentation, le loyer et la santé.
- En fin de période, le reste est reporté (par défaut), versé au projet ou remis dans « À répartir », selon le choix fait pour l'enveloppe.

**Dépassement**
- L'appli demande où prendre la différence : « À répartir », une autre enveloppe, une réserve ou le projet.
- « Plus tard » est possible : l'enveloppe devient négative et reste signalée jusqu'à couverture.
- Prendre dans le projet affiche le retard provoqué avant la confirmation.

### 9.5 Réserves

- Champs : nom, montant, échéance, répétition facultative (annuelle, trimestrielle).
- Les réserves se calculent toujours par mois budgétaire, même si des enveloppes sont hebdomadaires.
- **Part mensuelle** = montant restant ÷ mois budgétaires restants, du mois en cours à celui de l'échéance inclus, arrondi au franc supérieur.
  Exemple : 90 000 F sur 6 mois donnent 15 000 F par mois.
- Une part manquée est redistribuée sur les mois restants.
- **Échéance répétée :** elle garde le jour choisi. Une réserve trimestrielle du 31 mars passe au 30 juin, au 30 septembre, puis au 31 décembre.
- Rappels 7 jours et 1 jour avant l'échéance.

### 9.6 Projet

- Jusqu'à 3 projets actifs, dont un **principal**, suivi par l'accueil et le coach. Un projet peut être mis en pause, terminé ou archivé. Si le principal s'arrête, le plus ancien projet actif prend sa place.
- Jusqu'à 5 paliers, chacun avec un nom et un montant.
- **Reprise après une pause :** le projet repart comme un projet neuf. Les délais de cette section comptent depuis la reprise.
- **Suspension :** un projet peut s'arrêter entre deux dates. Pendant ce temps, il ne reçoit aucune part des revenus et son argent ne bouge pas. Il reprend tout seul à la date choisie, comme après une pause. Il compte toujours parmi les 3 projets actifs. S'il est le principal, le plus ancien projet actif non suspendu le remplace jusqu'à la reprise.
- **Échéance :** demandée pour tout nouveau projet, facultative pour les plus anciens. Un sablier et un compte à rebours en jours la montrent dans l'onglet Projet et sur l'accueil. Elle ne bouge ni pendant une suspension ni pendant une pause. Une fois passée, l'appli propose une nouvelle date, et le projet continue. Rappels 7 jours et 1 jour avant, à 9 h, sauf si l'objectif est atteint ou le projet en pause.
- **Cotisation conseillée** = montant restant × 30 ÷ jours jusqu'à l'échéance, sans les jours suspendus, arrondi au franc supérieur. À moins de 30 jours, c'est tout le montant restant. Elle n'est montrée que si l'arrivée estimée dépasse l'échéance, et l'appli ne l'applique jamais seule.
- **Fin du projet :** l'appli demande le prix payé. Il est enregistré comme une dépense du projet, et le reste revient dans « À répartir ».
- **Description :** texte facultatif de 500 caractères au plus.
- **Photos et vidéos :** 10 au plus par projet, et 100 Mo au plus par vidéo. L'appli ne voit que les fichiers choisis. Les copies restent dans son espace privé, sans le chiffrement du budget. Elles sont effacées au lancement qui suit la fin ou l'archivage du projet ; la galerie n'est jamais touchée.
- **Carrousel :** une carte par projet, le principal en premier. La première photo sert de couverture.
- **Calendrier :** mois par mois, les versements, les retraits, les paliers atteints ou prévus, les suspensions, l'échéance et l'arrivée. Toucher un jour montre son détail.
- La répartition d'un revenu ne propose jamais plus que ce qui manque au projet.
- **Date d'arrivée** = aujourd'hui + (montant restant ÷ rythme du projet), arrondi au jour supérieur.

| Situation | Rythme utilisé |
|---|---|
| Projet créé il y a moins de 3 mois calendaires | Cotisation mensuelle prévue ÷ 30 |
| Projet créé il y a 3 mois calendaires ou plus | Total des cotisations ÷ jours écoulés, sur les 3 derniers mois calendaires |
| Projet à l'arrêt | Aucune date : « Projet à l'arrêt » et une action proposée |
| Projet suspendu | Cotisation mensuelle prévue ÷ 30, comptée à partir de la reprise. Aucune date sans cotisation prévue |

Une suspension à venir repousse aussi la date d'arrivée de sa durée.

**Projet à l'arrêt :** projet actif sans cotisation depuis 35 jours, comptés depuis sa création s'il n'en a reçu aucune, ou dont le rythme est nul. Ce délai évite une fausse alerte entre deux salaires mensuels. L'accueil, le projet et le coach utilisent cette même définition.

**Cotisations prises en compte**
- Trois mois calendaires contiennent trois cotisations mensuelles, alors que 90 jours n'en contiennent parfois que deux.
- Avant trois mois, il y a trop peu de cotisations pour mesurer un rythme : la date sauterait de plusieurs mois d'un jour à l'autre. Si aucune cotisation n'est prévue, le rythme réel est utilisé dès 30 jours.
- L'argent versé le jour de la création est un montant de départ : il compte dans le solde, pas dans le rythme.

**Remboursements :** quand l'utilisateur verse de l'argent au projet après un retrait, l'appli demande si c'est un remboursement, dans la limite de ce qui a été retiré. Un remboursement augmente le solde, mais ne compte pas dans le rythme.

**Retraits :** un retrait augmente le montant restant, mais ne réduit pas le rythme. Sinon, il serait compté deux fois.
Exemple : avec 90 000 F cotisés en 90 jours et 120 000 F restants, l'arrivée est dans 120 jours. Après un retrait de 12 000 F, elle est dans 132 jours.

La date bouge quand une cotisation ou un retrait est enregistré, et avec le temps qui passe. Une dépense couverte par son enveloppe ne la modifie pas.

### 9.7 « Je peux me l'offrir ? »

L'utilisateur saisit un prix et choisit une enveloppe. L'appli couvre le prix avec l'enveloppe, puis « À répartir », puis un seul projet : le principal, ou un autre au choix.

| Cas | Réponse |
|---|---|
| L'enveloppe suffit | **Oui.** « Il te restera 800 F par jour jusqu'au 31. » Pour un paiement unique : le solde restant |
| « À répartir » doit compléter | **Oui, avec un arbitrage.** Montant à déplacer |
| Le projet doit compléter | **Possible, mais ton projet recule de 12 jours.** |
| L'argent disponible ne suffit pas | **Pas maintenant.** Montant manquant |

- **Retard en jours** = date d'arrivée après le retrait moins date d'arrivée avant. Le retard annoncé est donc toujours celui que l'utilisateur constatera. Exemple : 12 000 F à 1 000 F par jour donnent 12 jours.
- Si le projet est à l'arrêt, l'appli affiche le montant retiré, sans estimer de jours.
- Les réserves ne sont jamais utilisées dans le calcul. Un « À répartir » négatif compte pour zéro.
- Pour une enveloppe hebdomadaire, un prix supérieur à la part de la semaine reste un « Oui », avec la mention « Les semaines suivantes seront réduites ».
- Actions : enregistrer l'achat, ou y repenser plus tard avec un rappel le surlendemain vers 18 h.

### 9.8 Coach à règles

Le coach affiche au plus un conseil par jour, le plus prioritaire. Un conseil refusé ne revient pas avant 14 jours.

| Priorité | Règle | Condition | Action proposée |
|---|---|---|---|
| 1 | Réserve en retard | Part mensuelle non versée à 7 jours de la fin du mois budgétaire | Compléter la réserve |
| 2 | Enveloppe trop rapide | Part dépensée supérieure d'au moins 20 points à la part de période écoulée | Voir le nouveau rythme par jour |
| 3 | Projet à l'arrêt | Définition de la section 9.6 | Cotiser ou ajuster le projet |
| 4 | Hausse inhabituelle | Semaine terminée supérieure d'au moins 30 % à la moyenne des 4 précédentes | Lancer un défi |
| 5 | Petites dépenses répétées | Au moins 5 dépenses par semaine dans une enveloppe non essentielle, 3 semaines de suite | Lancer un défi |
| 6 | Reste probable | Moins de 70 % dépensés à 5 jours de la fin de période | Verser une partie au projet |

Les règles 2, 4, 5 et 6 ignorent les enveloppes à paiement unique : un loyer payé le 1er n'est pas une dépense « trop rapide », et un loyer pas encore payé n'est pas un reste.

**Défi de la semaine**
- Un seul défi à la fois, accepté par l'utilisateur, sur une enveloppe non essentielle et au fil des jours.
- Référence : moyenne des 4 dernières semaines complètes. Objectif par défaut : 20 % de moins.
- Bilan : économie = référence moins dépense réelle, jamais négative.
- L'économie n'est versée au projet qu'après confirmation. Les jours gagnés sont alors affichés.
- Sans 4 semaines complètes de données, aucun défi n'est proposé.

### 9.9 Faire le point

Une fois par semaine, l'appli propose de saisir l'argent réellement disponible. L'écart est enregistré comme « dépenses non notées » ou « argent retrouvé ». L'utilisateur se remet à jour sans reconstituer chaque oubli.

**Où va l'écart**
- **Argent retrouvé :** il s'ajoute à « À répartir », sans déclencher de répartition automatique.
- **Dépenses non notées :** l'écart est retiré de « À répartir ». L'utilisateur peut choisir une autre poche avant de confirmer.
- Si « À répartir » ne suffit pas, l'appli demande où prendre le reste, comme pour un dépassement (section 9.4). Avec « Plus tard », « À répartir » devient négatif et reste signalé jusqu'à couverture.
- Ces mouvements ne comptent ni dans les règles 2, 4, 5 et 6 du coach, ni dans les défis.

Exemple : l'appli compte 50 000 F, dont 8 000 F à répartir. L'utilisateur a réellement 45 000 F. Les 5 000 F d'écart sont retirés de « À répartir », qui passe à 3 000 F.

### 9.10 Protection et sauvegarde

- Verrouillage facultatif par biométrie ou code.
- Montants masquables sur l'accueil.
- Export et import d'un fichier chiffré par un mot de passe choisi par l'utilisateur. L'appli prévient que ce mot de passe est irrécupérable.
- Les photos des projets sont dans ce fichier, de 64 Mo au plus. Les vidéos n'y sont pas, et l'appli le dit.
- Suppression de toutes les données depuis les réglages.

## 10. Écran d'accueil

```
┌──────────────────────────────┐
│  🏍  Ma moto                 │
│  Arrivée estimée : 14 mai    │
│  ████████░░░░░░░  54 %       │
├──────────────────────────────┤
│  À répartir          8 000 F │
├──────────────────────────────┤
│  Alimentation   1 300 F/jour │
│  Transport        600 F/jour │
│  Loisirs      ⚠ part vite    │
├──────────────────────────────┤
│  Coach : ton conseil du jour │
├──────────────────────────────┤
│ [Je peux me l'offrir ?]  [+] │
└──────────────────────────────┘
```

Navigation : Accueil, Enveloppes, Projet, Bilan. Le bilan montre où va l'argent et d'où il vient, par semaine, mois ou année ; l'historique complet s'ouvre depuis le bilan. Les réglages s'ouvrent depuis l'accueil.

## 11. Exigences techniques

Ces choix sont des propositions.

| Sujet | Choix |
|---|---|
| Interface | Flutter, Material 3, thèmes clair et sombre |
| État | Riverpod |
| Données | SQLite avec Drift, base chiffrée |
| Montants | Entiers en francs CFA, jamais de nombres à virgule flottante |
| Moteur de calcul | Module Dart pur, sans dépendance à Flutter, entièrement testé |
| Notifications | Locales uniquement |
| Permissions | Notifications et biométrie ; aucun accès réseau, ni à la galerie : Android ne donne que les photos et vidéos choisies |

**Entités :** `Envelope`, `Reserve`, `Project`, `Milestone`, `Transaction`, `Allocation`, `AllocationRule`, `Advice`, `Challenge`, `Settings`.

Les soldes sont dérivés d'un journal de mouvements. Modifier une ancienne dépense recalcule donc correctement tout le reste.

**Performance :** ouverture en moins de 2 secondes sur un téléphone à 3 Go de RAM, avec 5 000 transactions. **[Hypothèse]** sur l'appareil de référence.

**Accessibilité :** taille de texte système respectée, contrastes AA, aucune information portée par la seule couleur.

## 12. Hors périmètre V1

IA générative, voix, SMS, iOS, comptes multiples, projets partagés, tontine, prêts, autres devises, synchronisation cloud, publicité et abonnement.

## 13. Mesure du succès

La V1 n'envoie aucune télémétrie. La mesure se fait avec 15 à 20 testeurs volontaires pendant 30 jours, par entretiens et captures d'un écran de statistiques locales. Cet écran compte les dépenses notées par semaine, le temps médian pour en noter une, les usages de « Je peux me l'offrir ? » et les cotisations. Il ne montre aucun montant.

| Indicateur | Seuil **[Hypothèse]** |
|---|---|
| Testeurs qui saisissent encore en semaine 4 | ≥ 40 % |
| Temps médian de saisie d'une dépense | ≤ 8 secondes |
| Testeurs ayant utilisé « Je peux me l'offrir ? » au moins 3 fois | ≥ 50 % |
| Testeurs ayant cotisé au moins 2 fois | ≥ 50 % |

## 14. V1 terminée quand

- [ ] Tous les critères des sections 9.1 à 9.10 sont vérifiés.
- [x] La règle d'or (section 5) est testée après chaque type d'opération.
- [x] Les exemples chiffrés de ce document existent en tests automatisés.
- [x] Un export suivi d'un import restitue exactement les mêmes données.
- [ ] L'appli est utilisable en mode avion, de l'installation à l'export.

## 15. Passage à la V2

- **Rétention atteinte :** lancer la V2 dans l'ordre des lots.
- **Rétention manquée à cause de la saisie :** ne lancer que le lot 1, puis refaire le test.
- **Rétention manquée pour une autre raison :** revoir la boucle avant d'ajouter des fonctions.

---

# Partie C : jalon V2, « Moins d'effort, plus d'aide »

## 16. Objectif

Réduire la saisie, rendre le coach plus naturel et couvrir les pratiques financières collectives. Chaque lot peut être livré séparément.

## 17. Lot 1 : saisie sans effort

### 17.1 Comptes
- Espèces, Mobile Money, banque. Un transfert entre comptes n'est pas une dépense ; ses frais en sont une.
- À la migration, le solde de la V1 est placé dans « Espèces », puis réparti par l'utilisateur.

### 17.2 SMS Mobile Money (Android)
- Opérateurs visés au Togo : Mixx by Yas (ex-T-Money) et Flooz. Les formats seront établis à partir de vrais SMS anonymisés.
- L'analyse se fait sur le téléphone, uniquement pour les expéditeurs reconnus. Le contenu brut n'est pas conservé.
- Chaque opération détectée devient une **proposition** à confirmer. L'appli apprend l'enveloppe habituelle.
- L'identifiant de transaction évite les doublons.
- La fonction est désactivée par défaut, et l'appli reste complète si l'accès est refusé.

**Point bloquant :** la lecture des SMS exige une déclaration à Google Play et son accord. Le suivi de budget figure parmi les usages admissibles, mais l'accord n'est pas garanti. **Solution de repli :** partager ou coller un SMS dans l'appli.

### 17.3 Voix
- « 500 francs de zem » devient 500 F, enveloppe Transport, à confirmer.
- Reconnaissance locale, en français d'abord. Les langues togolaises feront l'objet d'une étude séparée.
- L'audio est supprimé après transcription.

**Critères d'acceptation du lot**
- Au moins 95 % des montants sont justes sur un jeu de SMS de test représentatif.
- Aucune transaction n'est enregistrée sans confirmation.

## 18. Lot 2 : coach IA local et météo du mois

### 18.1 Coach IA
- Intégration étudiée : LiteRT-LM par le plugin communautaire `flutter_gemma`. AI Edge Gallery sert à essayer les modèles, pas de composant à intégrer.
- Le modèle est un **téléchargement facultatif**. L'appli affiche sa taille et vérifie l'espace, la mémoire et le type de connexion.

| Candidat | Taille approximative | Usage envisagé |
|---|---|---|
| Qwen3 0.6B | 586 Mo | Reformuler les conseils sur des téléphones modestes |
| Gemma 4 E2B | 2,58 Go | Conversation sur des téléphones récents |

Le choix se fera après un test en français sur de vrais appareils : qualité, mémoire, vitesse, chauffe.

**Fonctionnement**
1. Le moteur de règles produit des faits calculés, en JSON.
2. Le modèle les explique ou répond à une question.
3. Un contrôle vérifie que chaque nombre de la réponse figure dans les faits fournis.
4. En cas d'échec, l'appli affiche le texte à règles de la V1.

**Limites**
- Le modèle ne modifie aucune donnée. Il peut proposer une action, que l'utilisateur confirme.
- Il ne recommande ni placement, ni crédit, ni produit financier.
- Sans modèle, le coach V1 fonctionne à l'identique.

### 18.2 Météo du mois
- Projection jour par jour jusqu'au prochain revenu : solde, moins les échéances connues, moins la dépense quotidienne moyenne par enveloppe.
- Trois états : dégagé, couvert, orageux, toujours accompagnés du montant et de la date du creux prévu.
- Les revenus non confirmés sont distingués des revenus certains.

## 19. Lot 3 : vie financière réelle

### 19.1 Tontine
- Champs : montant du tour, fréquence, nombre de participants, date de réception.
- Les tours à payer alimentent une réserve. La cagnotte attendue apparaît dans la météo comme un revenu non confirmé.
- C'est un suivi personnel : l'appli ne gère ni la caisse ni les autres membres.

### 19.2 Prêts entre proches
- Argent prêté ou emprunté, échéance, remboursements partiels.
- Message de rappel poli, prérempli et envoyé par l'utilisateur lui-même.
- L'argent prêté n'est plus compté comme disponible.

### 19.3 Plusieurs projets
- Fait : voir la section 9.6 et `docs/superpowers/specs/2026-12-30-plusieurs-projets-design.md`.
- Fait aussi : description, photos et vidéos, calendrier, suspension et carrousel. Voir `docs/superpowers/specs/2026-12-31-projets-vivants-design.md`. L'échéance : `docs/superpowers/specs/2026-12-31-echeance-projet-design.md`.

## 20. Lot 4 : projets partagés

- Un groupe suit une jauge commune ; chaque membre déclare ses cotisations.
- Une cotisation est **déclarée**, puis confirmée par la personne qui garde l'argent. L'appli ne transfère et ne détient rien.
- Seules les données du projet partagé sont synchronisées, jamais les enveloppes ni les dépenses.

Ce lot introduit des comptes et un serveur. Il demandera son propre document : architecture, sécurité, coûts, protection des données et gestion des désaccords.

## 21. Hors périmètre V2

Paiement ou transfert, garde de fonds, crédit, conseil en investissement, connexion directe aux banques.

## 22. V2 terminée quand

- [ ] La migration depuis la V1 ne perd aucune donnée.
- [ ] Les lots 1 à 3 fonctionnent hors ligne, hors téléchargement du modèle.
- [ ] Refuser les SMS, le micro ou l'IA ne bloque aucune fonction de la V1.
- [ ] Aucun nombre absent des faits calculés n'atteint l'utilisateur dans le jeu de test du coach.

---

# Partie D : risques et questions ouvertes

## 23. Risques

| Risque | Jalon | Réponse |
|---|---|---|
| La saisie lasse | V1 | Saisie en quelques gestes, « Faire le point », puis lot 1 |
| Perte du téléphone | V1 | Export chiffré et rappel mensuel de sauvegarde |
| Date d'arrivée trop optimiste | V1 | Toujours présentée comme estimée, avec le rythme utilisé |
| Refus de Google Play pour les SMS | V2 | Partage ou collage manuel |
| Changement de format des SMS | V2 | Règles versionnées et jeu de tests |
| Erreurs du modèle | V2 | Contrôle des nombres et repli sur les règles |
| Téléphones trop modestes pour l'IA | V2 | Fonction facultative, coach à règles conservé |

## 24. Points juridiques à vérifier

- Protection des données personnelles au Togo, surtout pour les SMS (lot 1) et la synchronisation (lot 4).
- Réglementation UEMOA des services de paiement : confirmer que le suivi déclaratif reste en dehors de son champ.
- Conditions de licence des modèles embarqués.

## 25. Questions ouvertes

1. La cible de la section 2 est-elle la bonne ?
2. Quel nom pour le produit ?
3. Quel modèle économique ? Il n'influence pas la V1, mais doit être tranché avant le lot 4, qui crée des coûts de serveur.
4. Quels téléphones serviront de référence pour les tests ?