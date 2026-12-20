# Guide client — 6ix7even-pz (Project Zomboid Build 42)

> Ce guide est pour **toi, joueur**. Il explique ce que tu dois installer
> **sur ton ordinateur** avant de venir jouer sur `pz.6ix7even.cc`.
>
> Tu n'as pas besoin de tout installer : le **minimum pour jouer** est zéro
> installation. Le pack client ajoute la **vue 3D / première personne**.

---

## En résumé

| | Ce que tu fais | Obligatoire ? |
|---|---|---|
| **Pour jouer** | Rien du tout. Lance le jeu, connecte-toi à `pz.6ix7even.cc`. | — |
| **Pour la vue 3D** | Installer le pack client (Viewpoint + ZombieBuddy). | Facultatif |
| **Pour les bases mobiles** | Rien : Arcadia est un mod **serveur**, il arrive tout seul. | — |

Les mods **serveur** (Arcadia RV Interiors, Raven Creek, Greenport) se
téléchargent automatiquement quand tu te connectes la première fois
(~1 Go). Tu n'as rien à installer, rien à configurer.

---

## 1. Tester en 2 minutes

Si tu veux juste voir si le serveur fonctionne :

1. Steam → **Project Zomboid** → **Jouer**.
2. Menu principal → **Play** → **Multiplayer**.
3. Adresse : `pz.6ix7even.cc` · Mot de passe : *(vide)*.
4. **Steam is enabled** : ton compte Steam fait foi. Ton personnage est
   créé tout seul à la première connexion.

> ⚠️ Le serveur est protégé par **whitelist IP** : seule une connexion
> autorisée peut le voir dans la liste. Si tu as changé de connexion
> (nouvel Wi-Fi, 4G, VPN), le serveur n'apparaîtra pas. Contacte
> l'administrateur pour être re-whitelisté.

> ℹ️ **Arcadia ne se combine avec aucun autre mod d'intérieur de véhicule**
> (Project RV Interior, RV Interior, leurs add-ons). Si tu as l'un de ces
> mods installés sur ton PC, désactive-le : sinon l'intérieur de camping-car
> ne s'ouvre pas et tu peux être kické par l'anti-triche.

> ℹ️ **La première connexion est longue** : ~1 Go de mods serveur se
> téléchargent (Arcadia, Raven Creek, Greenport). C'est automatique, tu
> n'as rien à installer.

---

## 2. Ce que tu installes sur ton ordi (vue 3D)

La vue 3D de Project Zomboid s'appelle **Project Viewpoint**. Ce n'est pas
un mod classique : c'est un **mod Java** qui modifie le moteur de rendu. Il
a besoin d'un petit utilitaire appelé **ZombieBuddy**.

### Ce que ça ajoute

- **Vue à la première personne** (immersive) et vue 3D improvements.
- **Shaders** : 3 packs inclus (Vanilla / Default / Vivid), plus compatibles
  IRIS/Minecraft.
- Ombres portées, lumière volumétrique, bloom, anticrénelage.
- Générateur de vrais modèles 3D pour les meubles, murs, toits, clôtures.

### Ce que ça demande

- Une **carte graphique** correcte (OpenGL 3.3+). Le jeu de base tourne en 2D
  sur n'importe quoi.
- **Java 21+** installé.
- ~60 Mo de téléchargement.

### Installation — la voie rapide

#### Windows

Ouvre **PowerShell** (touche Windows → tape `powershell` → Entrée) et colle :

```powershell
irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/install.ps1 | iex
```

> Si tu vois une erreur TLS, force TLS 1.2 d'abord :
>
> ```powershell
> [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
> irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/install.ps1 | iex
> ```

#### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/6ix7even-pz.sh | bash
```

> C'est le **script universel** : il détecte Steam et Project Zomboid,
> s'abonne aux deux mods Workshop, installe ZombieBuddy et vérifie tout.
>
> Sous Windows sans Git Bash ni WSL : utilise `install.ps1` (ci-dessus).
> Sous Windows **avec** Git Bash : le script `6ix7even-pz.sh` fonctionne aussi
> (il détecte `/mnt/c/Program Files (x86)/Steam`).

#### Ce que fait le script

1. Détecte Steam et le dossier Project Zomboid.
2. Inscrit les abonnements Workshop (Project Viewpoint `3809306528` et
   ZombieBuddy `3619862853`).
3. Vérifie que les deux mods sont bien téléchargés par Steam.
4. Copie `ZombieBuddy.jar` et `zbNative.dll` dans le dossier PZ.
5. Affiche la dernière étape : l'argument de lancement Steam.

> **Ferme Steam avant** de lancer le script. Steam réécrit son fichier de
> configuration d'abonnements au démarrage et écraserait ce que le script
> vient d'écrire.

### Installation — la voie manuelle

Si tu préfères (ou si le script ne trouve pas Steam) :

#### 1. Abonne-toi aux deux mods

Steam → **Atelier** → **Project Zomboid** → recherche :

- **Project Viewpoint** (`3809306528`) → *S'abonner*
- **ZombieBuddy** (`3619862853`) → *S'abonner*

Attends la fin du téléchargement (37 Mio + 14 Mio).

#### 2. Installe ZombieBuddy (une seule fois)

ZombieBuddy est un mod Java : il doit être injecté dans le jeu.

**Option A — installateur officiel (recommandé)**

1. Télécharge `ZombieBuddyInstaller.exe` :
   <https://github.com/zed-0xff/ZombieBuddy/releases/tag/windows_installer>
2. Lance-le → **Install or update ZombieBuddy**.
3. Choisis le mode de lancement à corriger :
   - **Both** (recommandé) : jeu normal + jeu alternatif ;
   - **Normal Launch** : `ProjectZomboid64.json` + options de lancement Steam ;
   - **Alternate Launch** : `ProjectZomboid64.bat`.
4. L'installeur affiche chaque changement et demande confirmation.

**Option B — manuel**

1. Ouvre ton dossier Workshop :
   ```
   C:\Program Files (x86)\Steam\steamapps\workshop\content\108600\3619862853\mods\ZombieBuddy\libs
   ```
2. Copie **`ZombieBuddy.jar`** **et** **`zbNative.dll`** dans :
   ```
   C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid
   ```

> ⚠️ Les **deux** fichiers sont nécessaires. `zbNative.dll` est la library
> native injectée par l'argument `-agentlib:zbNative`.

#### 3. Ajoute l'argument de lancement

Steam → Bibliothèque → **Project Zomboid** → **Propriétés** →
**Options de lancement** (à droite du bouton JOUER) :

```
-agentlib:zbNative
```

> ⚠️ Uniquement dans « Options de lancement », **pas** dans le champ texte
> du jeu.

#### 4. Active les mods dans le jeu

1. Lance Project Zomboid.
2. Menu principal → **Mods**.
3. Active **ZombieBuddy** puis **Viewpoint** (dans cet ordre).
4. Options → onglet **Screen** : taille maximale des textures **2048**.

---

## 3. Vérifier que tout marche

| Test | Comment | Attendu |
|---|---|---|
| Viewpoint est chargé | Menu principal → Mods | Viewpoint coché, coché vert |
| ZombieBuddy est chargé | Menu principal → Mods | ZombieBuddy coché |
| La 3D est active | En jeu, appuie sur `O` | La vue passe en première personne |
| Le serveur a les maps | En jeu, touche `M` (carte) | Raven Creek au sud-ouest, Greenport à l'est |
| Les bases mobiles marchent | Approche d'un van, touche `V` | Option « Enter Interior » |

### Raccourcis Viewpoint

| Touche | Action |
|---|---|
| `O` | vue 1ère personne on/off |
| `Shift` + `O` | alterner 1ère / 3ème personne |
| Molette milieu | verrouiller / libérer le curseur |
| `Insert` + `O` | caméra libre |
| `Shift` + `Insert` + `O` | caméra libre physique |
| `Suppr` | menu Viewpoint (presets, shaders, FOV) |

### Choisir un preset graphique

`Suppr` en jeu → **presets** :

- **Vanilla** — rendu simple, ombres douces. **Le plus performant.**
- **Default** — tous les effets, activables un par un.
- **Vivid** — contraste chaud, brouillard épais, profondeur de champ, motion
  blur. Le plus beau, le plus gourmand.

---

## 4. Ce que tu obtiens dans le jeu

### Bases mobiles (Arcadia RV Interiors)

Les vans, camping-cars et pick-ups compatibles deviennent des **intérieurs
jouables et persistants** : meubles, électricité, stockage, collecteur d'eau
sur le toit.

1. Approche-toi d'un véhicule compatible (ou monte dedans).
2. Touche **`V`** → **Enter Interior**.

> Un intérieur **noir** = pas d'électricité. Sors, prends une lampe torche,
> rentre, puis **clic droit sur un mur près de l'entrée** pour trouver le
> contrôleur de lumière.
>
> L'électricité vient du réseau de la ville (un **pedestal** connecté), d'un
> générateur que tu installes, ou de l'option serveur *World Power*.

### Les nouvelles villes

- **Raven Creek** — grande métropole au sud-ouest.
- **Greenport, KY** — ville fluviale entre Riverside et West Point.

---

## 5. Désinstaller

### Windows

```powershell
irm https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/uninstall.ps1 | iex
```

### Linux / macOS

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/uninstall.sh)
```

Ou le script universel :

```bash
curl -fsSL https://raw.githubusercontent.com/artlab-org/6ix7even-pz-modpack/main/6ix7even-pz.sh | bash -s -- --uninstall
```

Il faut ensuite, à la main :

1. Se désabonner de *Project Viewpoint* et *ZombieBuddy* dans Steam.
2. Retirer `-agentlib:zbNative` des Options de lancement.

---

## 6. Dépannage

### Le jeu crash au lancement

Presque toujours ZombieBuddy :

1. `ZombieBuddy.jar` **et** `zbNative.dll` sont-ils bien dans
   `steamapps\common\ProjectZomboid` ?
2. `-agentlib:zbNative` est-il dans les Options de lancement ?
3. Viewpoint et ZombieBuddy sont-ils activés **dans cet ordre** dans
   Menu principal → Mods ?

### « Agent library `zbNative` not found »

L'argument de lancement manque, ou `zbNative.dll` n'est pas dans le dossier
PZ.

### La 3D ne s'active pas

- Viewpoint n'est pas coché dans Menu principal → Mods.
- Tu n'as pas redémarré Steam après l'abonnement.
- Tu es en **préset Vanilla** : c'est normal, la 3D est active mais sobre.
  Essaie **Default**.

### Le jeu rame

- Preset Viewpoint → **Vanilla**.
- Options → Screen → textures **2048** maximum.
- BloodLevel : **Low** ou **Medium**.
- Ferme les autres applications lourdes (le serveur consomme 4 Go de RAM,
  ton PC en consomme autant).

### Le serveur n'apparaît pas dans la liste

- Mauvaise adresse ? Utilise `pz.6ix7even.cc` — port Steam `16271`.
  (Le port `16261` est l'interne du serveur : il n'est pas joignable
  depuis l'extérieur.)
- **Whitelist IP** : ta connexion a peut-être changé. Contacte
  l'administrateur.
- Le jeu est-il bien en Build 42 ?

### La première connexion est très longue

Normal : ~1 Go de mods serveur se téléchargent. Laisse tourner.

---

## 7. Commandes utiles du script universel

```bash
# installer / vérifier
bash 6ix7even-pz.sh

# rapport de l'état (utile avant de demander de l'aide)
bash 6ix7even-pz.sh --status

# désinstaller
bash 6ix7even-pz.sh --uninstall

# simulation : affiche ce qui serait fait, ne touche à rien
bash 6ix7even-pz.sh --dry-run

# dossier Steam custom
bash 6ix7even-pz.sh --steam-dir /mnt/d/Steam

# dossier PZ custom
bash 6ix7even-pz.sh --pz-dir /mnt/d/Games/ProjectZomboid
```

---

## 8. En cas de problème

- Serveur : `pz.6ix7even.cc`
- Ce guide : [`docs/GUIDE_CLIENT.md`](docs/GUIDE_CLIENT.md)
- Dépôt : <https://github.com/artlab-org/6ix7even-pz-modpack>
