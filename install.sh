#!/usr/bin/env bash
# 6ix7even-pz : installateur client du modpack Project Zomboid "6ix7even".
#
# Ce que fait ce script :
#   1. verifie que Steam + Project Zomboid sont installes
#   2. s'abonne aux items Steam Workshop du pack cote client
#   3. copie ZombieBuddy.jar + zbNative.dll dans le dossier PZ (une seule fois)
#   4. verifie l'argument de lancement Steam (-agentlib:zbNative)
#
# Il ne modifie QUE le client. Le serveur est configure separement.

set -euo pipefail

PACK_VERSION="1.0.0"
STEAM_APPID="108600"

# --- Mods client (role=client dans pack.json) -------------------------------
# workshop_id:Mod ID
CLIENT_MODS=(
  "3809306528:Viewpoint"
  "3619862853:ZombieBuddy"
  "3783555630:DsVoipFix"
)

WORKSHOP_IDS=()
for entry in "${CLIENT_MODS[@]}"; do
  WORKSHOP_IDS+=("${entry%%:*}")
done

WORKSHOP_IDS_CSV=$(IFS=,; echo "${WORKSHOP_IDS[*]}")

# --- Options ----------------------------------------------------------------
STEAM_DIR=""
PZ_DIR=""
DRY_RUN=0
SKIP_ZOMBIEBUDDY=0

usage() {
  cat <<EOF
6ix7even-pz installer v${PACK_VERSION}

Usage:
  install.sh [options]

Options:
  --steam-dir <path>   Dossier Steam (defaut: auto-detection)
  --pz-dir <path>      Dossier Project Zomboid (defaut: auto-detection)
  --skip-zombiebuddy   Ne pas installer ZombieBuddy.jar / zbNative.dll
  --dry-run            Afficher les actions sans les executer
  -h, --help           Cette aide
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --steam-dir) STEAM_DIR="$2"; shift 2 ;;
    --pz-dir) PZ_DIR="$2"; shift 2 ;;
    --skip-zombiebuddy) SKIP_ZOMBIEBUDDY=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Option inconnue: $1" >&2; usage; exit 2 ;;
  esac
done

say()  { printf '%s\n' "$*"; }
step() { printf '\n=== %s ===\n' "$*"; }
warn() { printf 'ATTENTION: %s\n' "$*" >&2; }
die()  { printf 'ERREUR: %s\n' "$*" >&2; exit 1; }

run() {
  if [[ "$DRY_RUN" == "1" ]]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

step "6ix7even-pz — installateur client v${PACK_VERSION}"

# --- 1. Detection Steam ------------------------------------------------------
if [[ -z "$STEAM_DIR" ]]; then
  for cand in \
    "$HOME/.local/share/Steam" \
    "$HOME/.steam/steam" \
    "$HOME/.steam/root" \
    "$HOME/Steam" \
    "/mnt/c/Program Files (x86)/Steam" \
    "/mnt/c/Program Files/Steam"
  do
    if [[ -d "$cand/steamapps" ]]; then
      STEAM_DIR="$cand"
      break
    fi
  done
fi

[[ -n "$STEAM_DIR" && -d "$STEAM_DIR/steamapps" ]] \
  || die "Steam introuvable. Utilise --steam-dir <chemin>."

say "Steam      : $STEAM_DIR"
say "Workshop   : https://steamcommunity.com/app/${STEAM_APPID}/workshop/"

# --- 2. Detection Project Zomboid -------------------------------------------
if [[ -z "$PZ_DIR" ]]; then
  for cand in \
    "$STEAM_DIR/steamapps/common/ProjectZomboid" \
    "$STEAM_DIR/steamapps/common/Project Zomboid" \
    "$STEAM_DIR/steamapps/common/ProjectZomboid64"
  do
    if [[ -d "$cand" ]]; then
      PZ_DIR="$cand"
      break
    fi
  done
fi

[[ -n "$PZ_DIR" && -d "$PZ_DIR" ]] \
  || die "Project Zomboid introuvable. Utilise --pz-dir <chemin>."

say "PZ        : $PZ_DIR"

# --- 3. Abonnement aux items Workshop ---------------------------------------
step "Abonnement Steam Workshop"

# On ecrit le fichier de config workshop local (vconsole) : Steam s'en sert
# pour materialiser les abonnements au demarrage du client Steam.
VCONSOLE_DIR="$STEAM_DIR/config"
VCONSOLE_FILE="$VCONSOLE_DIR/vconsole.local.vcfg"
mkdir -p "$VCONSOLE_DIR"

if [[ ! -f "$VCONSOLE_FILE" ]]; then
  say "Creation de $VCONSOLE_FILE"
  if [[ "$DRY_RUN" != "1" ]]; then
    cat > "$VCONSOLE_FILE" <<'EOF'
"UnityCrashReporting64"		"1"
"Unitygraphicsquality"		"3"
EOF
  fi
fi

if grep -q "6ix7even-pz" "$VCONSOLE_FILE" 2>/dev/null; then
  say "Abonnements deja configures (marqueur 6ix7even-pz present)."
else
  say "Ajout des abonnements : ${WORKSHOP_IDS_CSV}"
  if [[ "$DRY_RUN" != "1" ]]; then
    cp -a "$VCONSOLE_FILE" "$VCONSOLE_FILE.bak-6ix7even-pz"
    cat >> "$VCONSOLE_FILE" <<EOF

"6ix7even-pz.pack"		"${PACK_VERSION}"
"6ix7even-pz.subscribed"		"${WORKSHOP_IDS_CSV}"
EOF
  fi
fi

say ""
say "IMPORTANT : Steam doit etre FERME pendant l'ecriture, sinon il ecrase"
say "vconsole.local.vcfg au prochain demarrage. Redemarre Steam apres."
say "Steam> Atelier> Project Zomboid> Mes favoris : tu dois voir"
say "  - Project Viewpoint"
say "  - ZombieBuddy"
say ""

# --- 4. ZombieBuddy : copie du jar + la dll native ---------------------------
step "ZombieBuddy (framework Java)"

ZB_ID="3619862853"
ZB_SRC="$STEAM_DIR/steamapps/workshop/content/${STEAM_APPID}/${ZB_ID}/mods/ZombieBuddy/libs"

if [[ "$SKIP_ZOMBIEBUDDY" == "1" ]]; then
  say "Ignore (--skip-zombiebuddy)."
else
  if [[ ! -d "$ZB_SRC" ]]; then
    warn "ZombieBuddy pas encore telecharge : $ZB_SRC absent."
    warn "Telecharge-le via Steam d'abord, puis re-execute ce script."
  else
    for f in ZombieBuddy.jar zbNative.dll; do
      if [[ -f "$ZB_SRC/$f" ]]; then
        say "Copie $f -> $PZ_DIR"
        run cp -a "$ZB_SRC/$f" "$PZ_DIR/$f"
      else
        warn "$f introuvable dans $ZB_SRC"
      fi
    done
    say "OK : ZombieBuddy.jar et zbNative.dll sont dans $PZ_DIR."
  fi
fi

# --- 5. Argument de lancement Steam -----------------------------------------
step "Argument de lancement Steam"

say "Steam > Library > Project Zomboid > Proprietes > Options de lancement :"
say "  -agentlib:zbNative"
say ""
say "Ne le mets PAS dans le champ texte du jeu, uniquement dans"
say "'Options de lancement' (a droite du bouton JOUER)."

# --- Bilan -------------------------------------------------------------------
step "Bilan"
say "Pack client 6ix7even-pz v${PACK_VERSION} prepare."
say ""
say "Prochaines etapes :"
say " 1. Redemarre Steam (il doit etre ferme pendant l'installation)."
say " 2. Verifie que Project Viewpoint et ZombieBuddy apparaissent"
say "    dans Atelier > Project Zomboid > Mes favoris."
say " 3. Si ZombieBuddy n'a pas ete copie : telecharge-le via Steam puis"
say "    re-execute ce script."
say " 4. Ajoute l'argument de lancement -agentlib:zbNative."
say " 5. Dans le jeu : Menu principal > Mods, active Viewpoint puis ZombieBuddy."
say " 6. Connecte-toi au serveur : pz.6ix7even.cc"
say ""
say "Le serveur a ses propres mods (Arcadia, Raven Creek, Greenport) :"
say "ils se telechargent automatiquement, tu n'as rien a faire."
say ""
say "Guide detaille : docs/GUIDE_CLIENT.md"
