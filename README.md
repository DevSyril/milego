# Milego

Une appli Android de budget, hors ligne, qui répond à une question :

> **« Qu'est-ce que je peux me permettre maintenant, sans retarder mon projet ? »**

Les **enveloppes** disent ce qui est disponible, le **projet** dit pourquoi on se retient, et le **coach** repère où économiser, puis traduit l'économie en jours gagnés.

La V1 est en préparation pour un test de 30 jours. L'interface est en français et les montants sont en francs CFA.

## Ce que fait l'appli

- **Dépenses :** un montant, une enveloppe, c'est noté. En cas de dépassement, l'appli demande où prendre la différence.
- **Revenus :** une répartition est proposée entre réserves, enveloppes et projets, modifiable avant de confirmer.
- **Enveloppes et réserves :** un rythme conseillé par jour pour le quotidien, une part par mois pour les dépenses datées.
- **Projets :** trois actifs au plus, avec date d'arrivée estimée, échéance, calendrier, suspension, photos et vidéos.
- **« Je peux me l'offrir ? » :** la réponse tient compte de l'enveloppe et annonce le retard causé au projet.
- **Coach :** un conseil par jour au plus et des défis d'une semaine, à partir de règles, sans IA.
- **Faire le point :** chaque semaine, l'appli se recale sur l'argent réellement disponible.
- **Bilan :** où va l'argent et d'où il vient, par semaine, mois ou année.

## Vie privée

- La version finale ne demande pas l'accès à Internet. Il n'y a ni compte, ni télémétrie.
- La base est chiffrée, et sa clé est gardée dans le coffre du téléphone (Android Keystore).
- Les sauvegardes sont chiffrées par un mot de passe que personne ne peut retrouver. Elles contiennent les photos des projets, pas les vidéos.
- Les photos et vidéos restent dans l'espace privé de l'appli, mais **sans** le chiffrement du budget.
- L'appli suit l'argent : elle ne le détient pas et ne le transfère pas.

## Démarrer

Il faut Flutter avec Dart 3.14.4 ou plus récent (le projet est développé avec Flutter 3.50.4), le SDK Android et un téléphone ou un émulateur.

```bash
git clone https://github.com/DevSyril/milego.git
cd milego
flutter pub get
cd app
flutter run
```

`flutter run` installe « Milego dev », une appli séparée de la vraie.

> [!WARNING]
> N'utilise pas `flutter run --release` sur un téléphone qui contient un vrai budget : si Android refuse l'installation, Flutter désinstalle l'appli **et efface le budget**. La méthode sûre est dans [docs/testeurs.md](docs/testeurs.md).

## Organisation du code

Le dépôt est un espace de travail Dart à trois modules :

| Dossier | Rôle |
|---|---|
| [`packages/budget_engine`](packages/budget_engine) | Tous les calculs, en Dart pur, sans Flutter |
| [`packages/budget_storage`](packages/budget_storage) | Base chiffrée (Drift, SQLite3MultipleCiphers), migrations et sauvegardes |
| [`app`](app) | L'appli Flutter : écrans, état (Riverpod), rappels et verrouillage |

`app` dépend des deux autres, et `budget_storage` dépend de `budget_engine`.

Dans `app/lib` :

| Dossier | Contenu |
|---|---|
| `core/` | Thème, composants partagés, formats des montants et des dates |
| `data/` | Ouverture de la base, clé, fichiers et providers |
| `features/` | Un dossier par fonction |
| `lock/` | Verrouillage par biométrie ou code |
| `reminders/` | Notifications locales |

### Règles à respecter

- **La règle d'or** est vraie après chaque opération : `Solde total = À répartir + enveloppes + réserves + projets`.
- Les montants sont des **entiers** en francs CFA, jamais des nombres à virgule.
- Les soldes se déduisent d'un **journal de mouvements** : corriger une ancienne dépense recalcule tout le reste.
- Les calculs vont dans `budget_engine`, pas dans les écrans.

## Vérifier

Depuis la racine :

```bash
flutter analyze
(cd packages/budget_engine && dart test)
(cd packages/budget_storage && dart test)
(cd app && flutter test)
```

Les tests d'intégration demandent un appareil :

```bash
cd app
flutter test integration_test -d <appareil>
```

### Changer le schéma de la base

Modifie `packages/budget_storage/lib/src/database.dart` et augmente `schemaVersion`, puis :

```bash
cd packages/budget_storage
dart run build_runner build
dart run drift_dev make-migrations
```

Écris ensuite la migration et son test. Une mise à jour ne doit jamais faire perdre un budget.

## Construire une version

```bash
cd app
flutter build apk --release --split-per-abi
```

Pousser un tag comme `v1.0.0+3`, identique à la version de `app/pubspec.yaml`, fait construire les APK signés par GitHub et les publie dans une release.

Sans clé de signature, le nom de la version finit par `-essai` : elle ne doit pas être distribuée. La création de la clé, la signature et l'envoi aux testeurs sont décrits dans [docs/testeurs.md](docs/testeurs.md).

## Documentation

- [docs/PRD.md](docs/PRD.md) : vision, règles de calcul, périmètre de la V1 et de la V2
- [docs/testeurs.md](docs/testeurs.md) : signature, distribution et suivi du test
- [docs/superpowers/specs](docs/superpowers/specs) : conception des fonctions
- [docs/superpowers/plans](docs/superpowers/plans) : plans de réalisation

## Licences

Le dépôt n'a pas encore de licence. La police Outfit et les icônes Lucide gardent les leurs, dans [`app/assets/licenses`](app/assets/licenses).
