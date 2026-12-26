# Suite SyncMood (Ford SYNC 3.4)

Suite de personnalisation modulaire pour Ford SYNC 3.4 (testée sur la build `3.4.26057`) avec moteur d'horloge QML partagé, interface à onglets **Custom Settings v1.1**, icône Jour/Nuit personnalisée, support multilingue JSON (`EN`, `FR`, `DE` + packs communautaires), **zéro dépendance** à `Enhanced Calm Screen`, et installateurs auto-bascule (`Installer / Désinstaller`).

## Crédits & Inspirations
Cette suite a été entièrement réécrite et s'inspire des mods et ressources suivants de la communauté FMods :
- **Custom Settings v1.1** — *Au{R}oN | A-TEAM* (`www.fmods.net`) — utilisé comme menu de réglages.
- **Enhanced Calm Screen v2.0** — *Au{R}oN | A-TEAM* (`www.fmods.net`) — inspiration pour l'écran de veille vidéo en boucle et l'import USB.
- **Home Clock / Maps Switcher v1.2** — *Radzio442* (`www.fmods.net`) — inspiration pour la bascule de la zone carte sur l'écran d'accueil (`PunchThroughBackground`).
- **CalmScreen Clock Video / Calm Clock** — *Kompiler* (`www.fmods.net`) — inspiration pour l'horloge mobile et le format de packs `clockCalmNN.png`.
- **FMods Jailbreak & FMods Tools** — *A-TEAM* (`www.fmods.net`).
- Un grand merci à **my-ford-focus.de** (`@MyFordFocus`) pour ses excellents guides SYNC 3 et FORScan.

## Mods inclus
1. **SyncMood Home** (`SYNCMOOD_HOME`)
   - Remplace la zone carte de l'écran d'accueil par une tuile en verre fumé personnalisable (parfaite avec des fonds d'écran comme `CUSTOM_BACKGROUNDS`).
   - 3 boutons compacts dans l'ordre **`[Photo] [Horloge] [Carte]`** (`Horloge` bascule Digitale ↔ Analogique ; un appui sur l'horloge ou la photo fait défiler les styles, cadrans PNG ou photos).
   - 4 icônes PNG couleur personnalisables (`btn_map.png`, `btn_digital.png`, `btn_analog.png`, `btn_photo.png`) avec repli vectoriel QML automatique.
   - 8 positions (défaut : haut-gauche horizontal), bandeau *toast* opposé, réglage d'opacité et contraste de fond des boutons, bordure et fond de zone (`0%` à `100%`).
2. **SyncMood CalmScreen** (`SYNCMOOD_CALMSCREEN`)
   - Écran de veille 100 % autonome avec vidéos `.mp4` en boucle stockées dans `/fs/images/fmods_mods_data/syncmood/videos/` (marge de sécurité de 150 Mo d'espace libre).
   - Miniatures `.png` optionnelles et affichage de l'espace libre dans les réglages.
   - Horloge mobile anti burn-in (ON/OFF + vitesse), taille réglable (`75% / 100% / 125% / 145%`), bordure et fond sombre optionnels, et bouton switch partageant les icônes de l'Accueil.
   - Fond transparent si la vidéo est désactivée ou absente (laisse apparaître ton fond d'écran).
3. **SyncChron** (Ressources & Packs)
   - Installe/importe packs d'horloges PNG, photos, vidéos en boucle, icônes de boutons et traductions communautaires — sans modifier aucun fichier système ni redémarrer.

## Horloges partagées & Date
- **3 styles digitaux QML purs** (`Classique`, `Empilé`, `Minimal`) avec 4 formats de date localisés, 12h/24h, secondes ON/OFF et 7 couleurs d'accent.
- **Horloge analogique vectorielle QML** (`Arabes`, `Romains` ou `Index`) avec **guichet de date creusé à 3 heures** placé sous les aiguilles.
- **Packs PNG** avec **aperçu à 10h10** dans les réglages et interrupteur séparé pour le guichet de date à 3h (désactivé par défaut).

## Prérequis & Compatibilité
- SYNC 3.4 jailbreaké avec **FMods Tools** (`MODS_TOOLS` / `FMODS_TOOLS`)
- Recommandé : **Custom Settings v1.1** (interface à 5 onglets : `Général | Accueil | Veille | Médias | USB`)
- Compatible avec : `CUSTOM_BACKGROUNDS`, `DATE_MOD` *(optionnel — vous pouvez désactiver `Afficher la date` s'il est déjà dans la barre du haut)*, `VIDEO_SUPPORT`
- Incompatible avec : `HOME_MOD`, `ENHANCED_CALM_SCREEN`, `CALM_CLOCK` *(à désinstaller avant d'installer SyncMood)*

## Installation / Désinstallation
- Copiez le contenu de **`SyncMood_Home.zip`**, **`SyncMood_CalmScreen.zip`** et/ou **`SyncChron_Resources.zip`** à la racine d'une clé USB FAT32.
- `SyncMood Home` et `SyncMood CalmScreen` utilisent un **unique `autoinstall.sh` auto-bascule** :
  - Non installé → installe avec la barre de progression `instutility` et affiche **`installation_completed.png`**.
  - Déjà installé → compte à rebours de 6 s (retirez la clé pour annuler), restaure `.syncmood.bak` et affiche **`installation_uninstalled.png`**.
  - Erreur / conflit → stoppe proprement et affiche **`installation_aborted.png`**.
- Le socle commun et le script `syncmood_importer.sh` ne sont retirés qu'à la désinstallation du **dernier** des deux mods.

## Arborescence USB (`/SyncMood/`)
```text
/SyncMood/
  clockPacks/   # Sous-dossiers avec dial.png, sous-dossiers multi-cadrans clockCalmNN.png, OU fichiers clockCalmNN.png à la racine (+ hourCalm/minuCalm/secCalm/dotCalm)
  photos/       # *.png, *.jpg, *.jpeg pour la galerie Accueil (affichées en entier sans rognage)
  videos/       # *.mp4 + miniature optionnelle *.png du même nom (ex. night.mp4 + night.png)
  icons/        # btn_map.png, btn_digital.png, btn_analog.png, btn_photo.png (PNG transparent 48x48 ou 64x64)
  lang/         # Fichiers de traduction communautaires (ex. es.json, it.json, pl.json)
```

## Gestion des ressources
- Ouvrez **Paramètres → Custom Settings → SyncMood**.
- Utilisez l'onglet **USB** pour importer vidéos, photos, packs PNG, icônes ou traductions (zéro écriture flash au repos ; aucun remount nécessaire puisque tout est sur `/fs/images/fmods_mods_data/`).
- **Appui long** sur une vidéo, une photo ou un pack PNG pour le supprimer (avec confirmation).

## Compilation depuis les sources (Windows 11)
1. Lancez `make_icons.ps1` et `make_install_images.ps1`.
2. Lancez `build_syncmood_zips.ps1` (force `UTF-8` sans BOM + `LF` Unix, nettoie `staging/` et crée les 3 `.zip` dans `dist/`).

## Traductions
1. Copiez `en.json`, renommez-le (par ex. `es.json`) et traduisez les valeurs.
2. *(Optionnel)* Pour traduire aussi l'onglet **À propos** dans la voiture, copiez `README.md`, renommez-le `README_<CODE>.md` en majuscules (par ex. `README_ES.md`), et traduisez le texte en conservant les titres `## ` et les noms des mods (`SyncMood Home`, `SyncMood CalmScreen`, `SyncChron`). Sans ce fichier, SYNC 3 affichera automatiquement la version anglaise (`README.md`).
3. Placez `es.json` (et éventuellement `README_ES.md`) dans `/SyncMood/lang/` sur la clé USB, puis appuyez sur **USB → Importer les traductions** dans les réglages.

## Remarque
N'incluez pas de logos de marques déposées ni de médias personnels sur un dépôt public. Les utilisateurs peuvent déposer leurs propres packs dans `Mod3/SyncMood/clockPacks/`. Pensez à sauvegarder vos fichiers avant toute modification.