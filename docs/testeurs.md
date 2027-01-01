# Préparer et suivre le test de la V1

## 1. Avant tout : garder ton propre budget

Android n'installe pas une appli signée avec une autre clé par-dessus l'ancienne : **il faut désinstaller, ce qui efface le budget.**

> **`flutter run` désinstalle tout seul, sans demander, dès qu'Android refuse une installation** : clé différente, `key.properties` absent, ou version plus ancienne. Une fois la version signée installée, n'utilise plus `flutter run --release` sur le téléphone qui contient ton vrai budget. Installe plutôt ainsi, car `adb` s'arrête au lieu d'effacer :
>
> ```bash
> adb install -r app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
> ```
>
> Pour développer, `flutter run` sans `--release` installe « Milego dev » à côté, sans toucher à ton budget.

Suis cet ordre, sans sauter d'étape :

1. **Sans créer la clé**, installe la version finale : `flutter run --release` dans `app`.
2. Dans Milego : *Réglages > Sauvegarder mon budget*. Enregistre le fichier dans *Téléchargements*.
3. Copie ce fichier sur ton PC, et vérifie qu'il s'ouvre : *Réglages > Importer une sauvegarde*, choisis-le, tape le mot de passe et regarde l'aperçu. Reviens en arrière sans remplacer.
4. Crée la clé (partie 2), puis construis les versions des testeurs (partie 3).
5. Désinstalle Milego du téléphone, puis installe la version signée.
6. Au premier écran : *J'ai déjà une sauvegarde*.

## 2. Créer la clé de signature

À faire une seule fois, toi-même. Choisis un vrai mot de passe et ne le donne à personne, pas même à un assistant.

```bash
keytool -genkeypair -v -keystore ~/milego-release.jks -alias milego -keyalg RSA -keysize 4096 -validity 10000
```

`keytool` se trouve dans `/opt/android-studio/jbr/bin` si la commande n'est pas reconnue.

Crée ensuite `app/android/key.properties` :

```properties
storeFile=/home/<toi>/milego-release.jks
storePassword=<mot de passe>
keyAlias=milego
keyPassword=<mot de passe>
```

- Ce fichier est ignoré par Git, et la clé reste hors du dépôt.
- **Garde une copie de la clé et du mot de passe hors de ce PC.** Perdus, plus aucune mise à jour ne pourra être installée chez les testeurs.

## 3. Construire les versions à envoyer

```bash
cd app
flutter build apk --release --split-per-abi
```

Dans `app/build/app/outputs/flutter-apk/` :

- `app-arm64-v8a-release.apk` : presque tous les téléphones ;
- `app-armeabi-v7a-release.apk` : les plus anciens, si le premier refuse de s'installer.

Avant d'envoyer, vérifie la signature. La réponse ne doit **pas** contenir « Android Debug » :

```bash
~/Android/Sdk/build-tools/<version>/apksigner verify --print-certs app-arm64-v8a-release.apk
```

Une version construite sans la clé porte un nom qui finit par `-essai` : ne l'envoie jamais.

Pour chaque nouvelle version, augmente le nombre après le `+` dans `app/pubspec.yaml`. Il ne doit jamais diminuer.

### Ou laisser GitHub les construire

`.github/workflows/release.yml` lance les tests, construit les deux APK signés et les publie dans une release GitHub.

**Une seule fois**, après avoir créé la clé (partie 2), confie-la aux secrets du dépôt. La seconde commande demande le mot de passe sans l'afficher :

```bash
base64 -w0 ~/milego-release.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD
```

Le workflow attend l'alias `milego` et un seul mot de passe, pour le fichier et pour la clé.

**Pour chaque version**, augmente `version` dans `app/pubspec.yaml`, commite et pousse, puis pose le tag correspondant :

```bash
git tag v1.0.0+3
git push origin v1.0.0+3
```

- Le tag doit être `v` suivi de la version exacte, sinon rien n'est publié.
- Sans la clé, ou si un test échoue, rien n'est publié non plus.
- Lancé à la main (*Actions > Release > Run workflow*), il construit seulement les APK, à récupérer pendant 7 jours dans la page du lancement. Ceux dont le nom contient `-essai` ne doivent pas être envoyés.
- Tant que le dépôt est privé, les testeurs ne voient pas ses releases : télécharge l'APK et envoie-le toi-même.

## 4. Message aux testeurs

> Merci de tester Milego pendant 30 jours !
>
> 1. Ouvre le fichier reçu et accepte l'installation. Android peut demander d'autoriser cette source.
> 2. Au premier lancement, réponds aux quatre questions. Trois minutes suffisent.
> 3. Note tes dépenses avec le bouton **+**, comme elles viennent.
> 4. Avant un achat, essaie **« Je peux me l'offrir ? »**.
> 5. Fais une sauvegarde dans *Réglages* dès la première semaine. Le mot de passe est à toi seul : personne ne peut le retrouver. Les photos de tes projets sont dans la sauvegarde, pas les vidéos.
>
> Milego n'utilise pas Internet. Tes chiffres restent sur ton téléphone, et je ne les vois pas.
>
> Au bout de 7 et de 30 jours, envoie-moi une capture de *Réglages > Mes statistiques*. Aucun montant n'y figure.

## 5. Entretiens

**À 7 jours**
- Montre-moi comment tu notes ta dernière dépense.
- Qu'est-ce qui t'a fait hésiter au démarrage ?
- As-tu oublié des dépenses ? Pourquoi ?

**À 30 jours**
- Notes-tu encore tes dépenses ? Si tu as arrêté, quand et pourquoi ?
- « Je peux me l'offrir ? » a-t-il changé une décision ? Laquelle ?
- Ton projet a-t-il avancé ? Qu'est-ce qui t'a aidé, ou gêné ?
- Quel conseil de l'appli t'a semblé faux ou agaçant ?
- Qu'est-ce qui te manquerait si l'appli disparaissait ?

## 6. Seuils

| Indicateur | Où le lire | Seuil |
|---|---|---|
| Saisit encore en semaine 4 | *Dépenses notées*, semaine 4 | ≥ 40 % des testeurs |
| Temps médian de saisie | *Noter une dépense, le plus souvent* | ≤ 8 s |
| « Je peux me l'offrir ? » au moins 3 fois | même écran | ≥ 50 % des testeurs |
| Au moins 2 cotisations | même écran | ≥ 50 % des testeurs |
