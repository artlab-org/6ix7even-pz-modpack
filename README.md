# 6ix7even-pz — Modpack Project Zomboid « 6ix7even » (Build 42)

Serveur : **pz.6ix7even.cc** · Build 42 · Steam Workshop

Ce dépôt contient le **pack de mods** du serveur Project Zomboid `pz-fresh`,
construit sur le même modèle que le modpack Minecraft « 6ix7even » :
une sélection de mods vérifiée, un installateur, un guide utilisateur,
et un manifeste versionné.

> 🎮 **Tu es joueur ?** Va directement au
> **[guide client](docs/GUIDE_CLIENT.md)** : ce qu'il faut installer **sur
> ton ordi**, et un script unique qui fait tout.
>
> ```bash
> # Linux / macOS
> curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/6ix7even-pz.sh | bash
> ```
> ```powershell
> # Windows
> irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/install.ps1 | iex
> ```

---

## Sommaire

1. [Ce que contient le pack](#ce-que-contient-le-pack)
2. [Pré-requis](#pré-requis)
3. [Installation rapide (automatique)](#installation-rapide-automatique)
4. [Installation manuelle](#installation-manuelle)
5. [Configuration serveur](#configuration-serveur)
6. [Guide client](#guide-client)
7. [Update](#update)
8. [Désinstallation](#désinstallation)
9. [Dépannage](#dépannage)
10. [Notes et limites](#notes-et-limites)

---

## Ce que contient le pack

### Côté serveur (obligatoire, installé automatiquement)

| Mod | Workshop ID | Mod ID | Ce qu'on y trouve |
|---|---|---|---|
| **Arcadia RV Interiors [B42]** | `3773972040` | `ArcadiaRVInterior_B42_MP`<br>`ArcadiaRVInterior_B42_Vanilla` | Camping-cars et vans transformés en **bases mobiles** : intérieur aménageable, électricité, stockage, collecteur d'eau sur le toit. Supporte nativement Project Viewpoint. |
| **Raven Creek B42** | `3484263516` | `RavenCreekB42` | Grande métropole urbaine au sud-ouest du Kentucky. |
| **Greenport, KY (B42)** | `3747595202` | `GreenportB42` | Ville fluviale entre Riverside et West Point : 100+ bâtiments, sous-sols, spawns de véhicules. |
| **Dedicated Server VOIP/Chat Fix [B42]** | `3783555630` | `DsVoipFix` | Corrige un bug **Build 42** des serveurs dédiés : le client perd la position des joueurs distants, donc **la radio et le talkie-walkie ne marchent qu'après avoir croisé le joueur en jeu**. Pur Lua, à activer serveur **et** client. |

### Côté client (optionnel mais recommandé)

| Mod | Workshop ID | Mod ID | Ce qu'on y trouve |
|---|---|---|---|
| **Project Viewpoint** | `3809306528` | `Viewpoint` | **Vue première personne et 3D** complète, avec moteur de rendu PBR, ombres, lumière volumétrique, 3 packs de shaders. |
| **ZombieBuddy** | `3619862853` | `ZombieBuddy` | Framework Java **obligatoire** pour Viewpoint (copie du `.jar` + `.dll` dans le dossier PZ). |

> ℹ️ **Le pack client est facultatif pour rejoindre le serveur.**
> Tu peux te connecter et jouer normalement sans rien installer.
> Sans le pack, tu perds la vue 3D / première personne — c'est la seule
> différence visible. Les mods serveur (Arcadia, Raven Creek, Greenport)
> se téléchargent tout seuls quand tu te connectes.

---

## Pré-requis

- **Project Zomboid Build 42** (42.23) installé via Steam.
- Steam en **arrière-plan** (le jeu et le Workshop en dépendent).
- ~**1,5 Go** d'espace disque pour les mods serveur + client.
- Un GPU compatible OpenGL 3.3+ pour Project Viewpoint (le jeu de base
  tourne en 2D, donc le pack client n'est pas bloquant).
- **Java 21 ou plus récent** installé sur le PC (ZombieBuddy en a besoin).

---

## Installation rapide (automatique)

### Windows (PowerShell)

Ouvre PowerShell (touche Windows → tape `powershell` → Entrée), puis colle :

```powershell
irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/install.ps1 | iex
```

> Si `irm` échoue avec une erreur TLS (`Could not create SSL/TLS secure channel`),
> force TLS 1.2 **avant** :
>
> ```powershell
> [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
> irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/install.ps1 | iex
> ```
>
> Si ça échoue encore (proxy d'entreprise, TLS bloqué au niveau OS) :
>
> ```powershell
> curl.exe -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/install.ps1 -o "$env:TEMP\6ix7even-pz-install.ps1"
> powershell -ExecutionPolicy Bypass -File "$env:TEMP\6ix7even-pz-install.ps1"
> ```

> **Ferme Steam avant de lancer le script** : il écrit le fichier
> d'abonnements Workshop `vconsole.local.vcfg`, que Steam écrase au
> démarrage s'il tourne déjà.

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/6ix7even-pz.sh | bash
```

Options utiles :

```bash
# dossier Steam custom (Steam Deck, multi-installations)
bash 6ix7even-pz.sh --steam-dir /path/to/Steam

# dossier PZ custom
bash 6ix7even-pz.sh --pz-dir /path/to/ProjectZomboid

# rapport de l'etat (avant de demander de l'aide)
bash 6ix7even-pz.sh --status

# simulation : affiche ce qui serait fait, ne touche a rien
bash 6ix7even-pz.sh --dry-run
```

### Script universel (recommandé)

`6ix7even-pz.sh` est le point d'entree unique : meme code que
`install.sh` / `uninstall.sh`, mais avec les sous-commandes `--install`,
`--uninstall`, `--status`. Il marche sous Linux, macOS **et** Windows
(Git Bash / WSL).

| Commande | Effet |
|---|---|
| `bash 6ix7even-pz.sh` | installe + verifie |
| `bash 6ix7even-pz.sh --status` | rapport de l'etat |
| `bash 6ix7even-pz.sh --uninstall` | retire le pack client |

### Ce que fait l'installateur

1. Détecte Steam et Project Zomboid.
2. Abonne aux deux items Workshop client (Viewpoint + ZombieBuddy).
3. Copie `ZombieBuddy.jar` et `zbNative.dll` dans le dossier PZ
   (opération **unique**, nécessaire une seule fois).
4. Affiche l'argument de lancement Steam à ajouter.

---

## Installation manuelle

Si tu préfères tout faire à la main :

### Étape 1 — Installer Project Viewpoint et ZombieBuddy

1. Ouvre Steam → **Atelier** → **Project Zomboid**.
2. Cherche **Project Viewpoint** → **S'abonner**.
3. Cherche **ZombieBuddy** → **S'abonner**.
4. Attends la fin du téléchargement (37 Mio + 14 Mio).

### Étape 2 — Installer ZombieBuddy (une seule fois)

ZombieBuddy n'est pas un simple mod Lua : c'est un mod Java qui doit être
injecté dans le jeu.

1. Ouvre l'**installer officiel** :
   <https://github.com/zed-0xff/ZombieBuddy/releases/tag/windows_installer>
2. Télécharge `ZombieBuddyInstaller.exe`.
3. Lance-le et choisis **Install or update ZombieBuddy**.
4. Sélectionne le mode de lancement à corriger :
   - **Normal Launch** → `ProjectZomboid64.json` **et** les options de lancement Steam ;
   - **Alternate Launch** → `ProjectZomboid64.bat` ;
   - ou **Both** (recommandé).
5. L'installeur affiche chaque changement et demande confirmation.

**Manuel** (si tu ne veux pas l'exe) :

1. Ouvre ton dossier Workshop :
   `C:\Program Files (x86)\Steam\steamapps\workshop\content\108600\3619862853\mods\ZombieBuddy\libs`
2. Copie `ZombieBuddy.jar` **et** `zbNative.dll` dans le dossier PZ :
   `C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid`

### Étape 3 — Argument de lancement

Steam → Bibliothèque → **Project Zomboid** → **Propriétés** →
**Options de lancement** (à droite du bouton JOUER) :

```
-agentlib:zbNative
```

> ⚠️ Uniquement dans « Options de lancement », **pas** dans le champ texte
> du jeu.

### Étape 4 — Activer les mods dans le jeu

1. Lance Project Zomboid.
2. Menu principal → **Mods**.
3. Active **ZombieBuddy** puis **Viewpoint** (dans cet ordre).
4. Settings → onglet **Screen** : taille maximale des textures **2048**.
5. Lance le jeu.

### Étape 5 — Vérifier la vue 3D

| Touche | Action |
|---|---|
| `O` | vue 1ère personne on/off |
| `Shift` + `O` | alterner 1ère / 3ème personne |
| Molette milieu | curseur on/off |
| `Insert` + `O` | caméra libre |
| `Suppr` | menu de réglages Viewpoint (presets, shaders, FOV) |

---

## Configuration serveur

Pour un serveur dédié, la configuration tient en 5 lignes de `.ini`
(fichier `Zomboid/Server/<nom>.ini`) :

```ini
Mods=ArcadiaRVInterior_B42_MP;ArcadiaRVInterior_B42_Vanilla;RavenCreekB42;GreenportB42;DsVoipFix
WorkshopItems=3773972040;3484263516;3747595202;3783555630
Map=vehicle_interior_arcadia75;Raven Creek B42;Greenport, KY;Muldraugh, KY
AntiCheatSpeed=4
AntiCheatNoClip=4
VoiceEnable=true
VoiceMinDistance=10.0
VoiceMaxDistance=100.0
Voice3D=true
```

### Voix de proximité

PZ a un **VoIP de proximité natif**, activé par `VoiceEnable=true` :

| Réglage | Valeur | Effet |
|---|---|---|
| `VoiceEnable` | `true` | Active la voix |
| `VoiceMinDistance` | `10.0` | Portée minimale (tuiles) |
| `VoiceMaxDistance` | `100.0` | **Portée maximale** : on entend ses voisins, pas la ville entière |
| `Voice3D` | `true` | Voix directionnelle (on entend mieux devant que derrière) |

La voix est **native**, aucun mod serveur supplémentaire n'est nécessaire
pour la proximité — le mod `DsVoipFix` ne corrige que la **radio et le
talkie-walkie à distance**, cassés par un bug B42 sur serveur dédié.

**Ports UDP :** B42 attribue **un port par joueur connecté** à partir de
`16262`. Prévoir `16262` → `16270` pour 16 joueurs, en plus du port
`16261` (Steam). Chaque port doit être **relayé** depuis l'edge public
jusqu'au serveur, en UDP.

> ⚠️ La voix passe par le serveur : elle respecte donc la **whitelist IP**
> comme le reste du jeu. Les mods de VoIP peer-to-peer (type OpenMods /
> pmol) sortiraient de l'edge et contourneraient la whitelist — à éviter
> sur une infra filtrée.

### Script serveur

`install-server.sh` applique cette configuration sur n'importe quel serveur
dédié : backup, `.ini`, `SandboxVars.lua`, et le `docker-compose.yml` de
l'image `renegademaster/zomboid-dedicated-server`.

```bash
bash install-server.sh --server-dir /opt/pz-fresh \
                        --compose /opt/pz-fresh/docker-compose.yml

# simulation : n'ecrit rien
bash install-server.sh --server-dir /opt/pz-fresh --dry-run
```

Il est **idempotent** : le rejouer converge vers la meme configuration.

> ⚠️ Sur l'image Docker, `run_server.sh` **réécrit** le `.ini` à chaque
> démarrage à partir des variables d'environnement. Modifier le `.ini` seul
> ne suffit pas : il faut aussi le compose (`MAP_NAMES`, `MOD_NAMES`,
> `MOD_WORKSHOP_IDS`). Le script fait les deux.

### Règles d'ordre

1. **`Mods=`** : le module **cœur** d'Arcadia en premier
   (`ArcadiaRVInterior_B42_MP`), le module **Vanilla** en second
   (`ArcadiaRVInterior_B42_Vanilla`, qui déclare les véhicules vanilla et
   dépend du cœur).
2. **`Map=`** : la carte d'intérieur d'Arcadia **en premier**
   (`vehicle_interior_arcadia75`), puis les cartes extérieures, et
   **`Muldraugh, KY` toujours en dernier**.
3. **`Map=`** contient le **nom du dossier de map** (pas le Mod ID) :
   `Raven Creek B42` et `Greenport, KY` — avec espaces et virgule.
4. **`AntiCheatSpeed=4` et `AntiCheatNoClip=4`** : évite les kicks
   anti-triche à l'entrée et à la sortie de l'intérieur d'un camping-car.

### Docker (image `renegademaster/zomboid-dedicated-server`)

```yaml
environment:
  MAP_NAMES: "vehicle_interior_arcadia75;Raven Creek B42;Greenport, KY;Muldraugh, KY"
  MOD_NAMES: "ArcadiaRVInterior_B42_MP;ArcadiaRVInterior_B42_Vanilla;RavenCreekB42;GreenportB42;DsVoipFix"
  MOD_WORKSHOP_IDS: "3773972040;3484263516;3747595202;3783555630"
  MAX_RAM: "4096m"
```

> Ces variables sont réécrites dans le `.ini` **à chaque démarrage** du
> conteneur : éditer le `.ini` à la main ne suffit pas, il faut aussi le
> compose.

Et les ports UDP, un par joueur (B42) :

```yaml
ports:
  - "16271:16261/udp"   # Steam / handshake
  - "16272:16262/udp"   # 1er joueur (Direct Stream + voix)
  - "16273:16263/udp"   # 2e joueur
  # ... jusqu'a 16280:16270/udp pour 16 joueurs
  - "27025:27015/tcp"   # RCON
```

**RAM.** Le serveur `pz-fresh` tourne sur une machine de 8 Go de RAM au
total, avec 3 cartes chargées. Mesures réelles :

| `MAX_RAM` | RSS du JVM | RAM systeme | Verdict |
|---|---|---|---|
| `4096m` | ~5,2 Go | ~6,8 Go / 7,9 Go | ✅ stable, 1 Go de marge |
| `6144m` | — | 7,2 Go + swap plein | ❌ OOM, redémarrage du conteneur |

> ⚠️ **Ne monte pas `MAX_RAM` à 6 Go sur cette machine.** Le conteneur a été
> tué par l'OOM killer (redémarrage automatique) avec 3 maps chargées.
> `4096m` est la valeur validée. Pour aller au-delà, il faut une machine
> avec plus de RAM.

**Temps de démarrage.** Compter **8 à 12 minutes** au premier lancement
avec les 3 maps : le serveur télécharge ~1 Go de mods Workshop, puis
génère les chunks des nouvelles villes (CPU à 90 % pendant ce temps).
Les lancements suivants sont plus rapides (mods déjà en cache).

### Réglages Sandbox recommandés

Dans `<nom>_SandboxVars.lua` :

```lua
HoursForCorpseRemoval = 24.0
Zombies = 5
ZombieRespawn = 3
PopulationMultiplier = 0.15
Transmission = 4
Mortality = 7
```

`HoursForCorpseRemoval` évite que des milliers de cadavres s'accumulent
dans les villes denses comme Raven Creek.

---

## Guide client

Le guide complet pour les **joueurs** — ce qu'il faut installer sur son
ordinateur, le script unique, comment vérifier, dépannage :

👉 **[docs/GUIDE_CLIENT.md](docs/GUIDE_CLIENT.md)**

Contenu :

- [ ] Tester en 2 minutes (sans rien installer)
- [ ] Ce que tu installes sur ton ordi (vue 3D)
- [ ] Installation rapide (script) et manuelle
- [ ] Vérifier que tout marche
- [ ] Ce que tu obtiens dans le jeu (bases mobiles, villes)
- [ ] Désinstaller
- [ ] Dépannage
- [ ] Commandes utiles

---

## Update

```bash
# rejouer l'installateur client (idempotent)
curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/6ix7even-pz.sh | bash
```

Côté serveur, les mods Workshop se mettent à jour automatiquement au
redémarrage du serveur (Steam vérifie et répercute les nouvelles versions).

---

## Désinstallation

### Windows

```powershell
irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/uninstall.ps1 | iex
```

### Linux / macOS

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/uninstall.sh)
```

Côté serveur : vide `Mods=`, `WorkshopItems=` et `Map=` (laissant
`Map=Muldraugh, KY`), puis redémarre.

---

## Dépannage

| Symptôme | Cause | Solution |
|---|---|---|
| Le jeu démarre sans 3D | Viewpoint non activé | Menu principal → Mods → activer Viewpoint |
| « Agent library `zbNative` not found » | Argument de lancement manquant | Ajouter `-agentlib:zbNative` dans les Options de lancement Steam |
| Crash au lancement avec Viewpoint | ZombieBuddy non installé | Rejouer l'installateur, ou copier `ZombieBuddy.jar` + `zbNative.dll` manuellement |
| Le serveur ne télécharge pas les mods | Pas de WorkshopItems dans le `.ini` | Vérifier `WorkshopItems=` et redémarrer |
| « Map folder not found » | Nom de dossier de map incorrect dans `Map=` | Le nom doit être le **dossier** (`Raven Creek B42`), pas le Mod ID (`RavenCreekB42`) |
| Kick anti-triche en entrant dans un camping-car | AntiCheat par défaut | `AntiCheatSpeed=4` et `AntiCheatNoClip=4` |
| Un camping-car n'a pas d'intérieur | Module Vanilla non activé | Activer `ArcadiaRVInterior_B42_Vanilla` **après** le cœur |
| Lag sur les grandes villes | RAM / rendu | Preset `Vanilla` côté client ; côté serveur, 4 Go suffisent mais la marge est faible (voir [RAM](#configuration-serveur)) |

---

## Notes et limites

### Sélection retenue

La sélection vient du partage Gemini demandé, **vérifiée sur le Workshop**
avant installation. Deux corrections ont été apportées à la suggestion
initiale :

| Gemini disait | reality (vérifié) |
|---|---|
| `Map=…;RavenCreekB42;GreenportB42;Muldraugh, KY` | `Map=` prend le **nom du dossier de map**, pas le Mod ID : `vehicle_interior_arcadia75;Raven Creek B42;Greenport, KY;Muldraugh, KY` |
| Alternative FPS : `First Person View [B42 - WIP]` (`3786653645`) | **Retiré du Workshop** (« incompatible with Project Zomboid »). Seule voie supportée : Project Viewpoint (`3809306528`) |
| Ajoute `Constown`, `Muldraugh Fire Department`, `Fort Preston` | **Aucun ID Workshop fourni** — non retenus (pas de source vérifiable) |
| `AntiCheatSpeed=4` / `AntiCheatNoClip=4` | Retenu, en plus de `AntiCheatSafety` laissé par défaut |

### Contraintes

- **Arcadia est incompatible avec les autres systèmes d'intérieur de
  véhicule.** Ne pas installer en même temps : `[B42] Project RV Interior`
  (`3543229299`), `Project RV Interior Rebase` (`3712739345`),
  `RV Interior` (`2822286426`), ou leurs add-ons. Les intérieurs, contenus
  et affectations **ne sont pas transférables** d'un système à l'autre.
- **Ne jamais modifier la map d'un serveur existant** sans sauvegarde :
  l'ajout de cartes impose de supprimer les chunks des zones visitées
  (voir la section « How to add map to a existing save » de la page
  Raven Creek).
- Raven Creek entre en conflit connu avec : Dirkerdam (pont sud),
  Hillcrest, O'Connor Farm, Riverwood, Walnut Ridge, Echo's Fishing Cabin.
- Le pack client est **optionnel**. La whitelist IP du serveur est
  identique à celle du serveur Minecraft.

### Avertissements des mods (non bloquants)

Au chargement, le serveur journalise des avertissements sur les maps :

- `Greenport, KY` : `WaterZone missing properties` et `Mannequin zone
  missing properties` dans `media/maps/Greenport, KY/objects.lua`, ainsi que
  quelques `invalid room metaID` en cell 25,33.
- `Arcadia` : `no such mesh "WorldItems/ArcadiaRV*.x"` (objets posables au
  sol référencés par des meshes absents).

Ces avertissements viennent des **mods eux-mêmes**, pas de la
configuration : le serveur démarre normalement (`*** SERVER STARTED ***`),
Arcadia s'initialise (`[ArcadiaRVSeatingCompat] initialized
seat-height metadata=8/8`) et le RCON répond. Signale-les aux auteurs si
tu vois des objets manquants en jeu.

### Ce qui reste à valider

- **Test client Steam réel** : aucun hôte disponible n'a le client Steam
  PZ installé. La vue 3D (Project Viewpoint + ZombieBuddy) n'a donc pas
  été validée en jeu, seulement côté serveur (abonnements, copie du
  `.jar`/`.dll`, script d'installation testé en conditions simulées).
- **La sélection Gemini ne couvre pas les « mods d'optimisation »** :
  la source reste vague (« No Fog ou équivalent B42 », « BetterFPS /
  Engine Optimization »). Aucun mod identifié avec assez de certitude
  pour l'installer. À la place, le serveur est réglé en vanilla :
  `PopulationMultiplier=0.15`, `HoursForCorpseRemoval=24.0`, `Zombies=5`.

---

## Fichiers du dépôt

| Fichier | Rôle |
|---|---|
| `README.md` | Ce document |
| `docs/GUIDE_CLIENT.md` | Guide joueur : installation sur PC, script unique, vérifs, dépannage |
| `6ix7even-pz.sh` | Script universel (Linux / macOS / Windows via Git Bash) : install, `--status`, `--uninstall` |
| `install.sh` / `install.ps1` | Installateur client (bash / PowerShell) |
| `uninstall.sh` / `uninstall.ps1` | Désinstallation client (bash / PowerShell) |
| `install-server.sh` | Applicateur de la configuration sur un serveur dédié |
| `pack.json` | Manifeste versionné : Workshop IDs, Mod IDs, dossiers de map, config `.ini` |

---

## Licence et sources

- Mods : Steam Workshop (licences des auteurs respectifs). Ce dépôt ne
  redistribue aucun contenu de mod : uniquement des identifiants et des
  instructions d'installation.
- Serveur : `pz.6ix7even.cc`.
- Modpack inspiration : [`artlab-org/6ix7even-modpack`](https://github.com/artlab-org/6ix7even-modpack).
