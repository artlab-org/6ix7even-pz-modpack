#!/usr/bin/env bash
# =============================================================================
#  6ix7even-pz — script universel (Windows / Linux / macOS)
# =============================================================================
#
#  Un seul fichier pour tout faire cote CLIENT :
#    - installe le pack Project Zomboid "6ix7even"
#    - s'abonne aux mods Workshop client (Project Viewpoint + ZombieBuddy)
#    - installe ZombieBuddy (copie du .jar + de la .dll)
#    - configure l'argument de lancement Steam (-agentlib:zbNative)
#    - desinstalle tout (option --uninstall)
#
#  Usage :
#    bash 6ix7even-pz.sh                    # installation / verification
#    bash 6ix7even-pz.sh --uninstall        # desinstallation
#    bash 6ix7even-pz.sh --status           # rapport de l'etat
#    bash 6ix7even-pz.sh --help
#
#  Sous Windows : le meme fichier fonctionne via Git Bash / WSL.
#    Si tu n'as ni Git Bash ni WSL, utilise install.ps1 (equivalent PowerShell).
#
# =============================================================================

set -uo pipefail

PACK_VERSION="1.0.0"
PACK_NAME="6ix7even-pz"
STEAM_APPID="108600"
SERVER_HOST="pz.6ix7even.cc"

# Workshop IDs des mods CLIENT
WP_VIEWPOINT="3809306528"
WP_ZOMBIEBUDDY="3619862853"
# Correctif VoIP B42 dedie : radio/walkie a distance (obligatoire des que le
# serveur a DsVoipFix, sinon le client perd les positions distantes).
WP_VOIPFIX="3783555630"

# Nom interne du bloc ecrit dans vconsole.local.vcfg
MARKER="6ix7even-pz"

# -----------------------------------------------------------------------------
# Sortie console : lisible partout (Windows + Linux), pas de couleurs codes.
# -----------------------------------------------------------------------------
if [[ -t 1 && "${NO_COLOR:-}" == "" ]]; then
  C_OK=$'\033[32m'; C_WARN=$'\033[33m'; C_ERR=$'\033[31m'; C_HEAD=$'\033[36m'; C_OFF=$'\033[0m'
else
  C_OK=""; C_WARN=""; C_ERR=""; C_HEAD=""; C_OFF=""
fi

say()  { printf '%s\n' "$*"; }
head_() { printf '\n%s=== %s ===%s\n' "$C_HEAD" "$*" "$C_OFF"; }
ok()   { printf '%s  OK%s  %s\n' "$C_OK" "$C_OFF" "$*"; }
warn() { printf '%sATTENTION%s  %s\n' "$C_WARN" "$C_OFF" "$*" >&2; }
err()  { printf '%sERREUR%s  %s\n' "$C_ERR" "$C_OFF" "$*" >&2; }
die()  { err "$*"; exit 1; }

MODE="install"
DRY_RUN=0
STEAM_DIR=""
PZ_DIR=""

usage() {
  cat <<EOF
${PACK_NAME} v${PACK_VERSION} — installateur universel du modpack
Project Zomboid du serveur ${SERVER_HOST}.

Usage :
  6ix7even-pz.sh [options]

Options :
  --install          Installation + verification (defaut)
  --uninstall        Retrait complet du pack client
  --status           Rapport de l'etat de l'installation
  --steam-dir <dir>  Dossier Steam (auto-detecte par defaut)
  --pz-dir <dir>     Dossier Project Zomboid (auto-detecte par defaut)
  --dry-run          Afficher les actions sans les executer
  --no-launch-check  Ne pas tenter de modifier les options de lancement Steam
  -h, --help         Cette aide

Exemple :
  bash 6ix7even-pz.sh
  bash 6ix7even-pz.sh --status
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --install) MODE="install"; shift ;;
    --uninstall) MODE="uninstall"; shift ;;
    --status) MODE="status"; shift ;;
    --steam-dir) STEAM_DIR="$2"; shift 2 ;;
    --pz-dir) PZ_DIR="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --no-launch-check) NO_LAUNCH=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) err "Option inconnue : $1"; usage; exit 2 ;;
  esac
done

run() { if [[ "$DRY_RUN" == "1" ]]; then printf '  [dry-run] %s\n' "$*"; else "$@"; fi; }

# -----------------------------------------------------------------------------
# Detection
# -----------------------------------------------------------------------------
detect_steam() {
  [[ -n "$STEAM_DIR" ]] && { [[ -d "$STEAM_DIR/steamapps" ]] && return 0; return 1; }
  local cand
  for cand in \
    "$HOME/.local/share/Steam" \
    "$HOME/.steam/steam" \
    "$HOME/.steam/root" \
    "$HOME/Steam" \
    "/mnt/c/Program Files (x86)/Steam" \
    "/mnt/c/Program Files/Steam" \
    "/c/Program Files (x86)/Steam" \
    "/c/Program Files/Steam" \
    "/mnt/d/Steam"
  do
    [[ -n "$cand" && -d "$cand/steamapps" ]] && { STEAM_DIR="$cand"; return 0; }
  done
  return 1
}

detect_pz() {
  [[ -n "$PZ_DIR" ]] && { [[ -d "$PZ_DIR" ]] && return 0; return 1; }
  local cand
  for cand in \
    "$STEAM_DIR/steamapps/common/ProjectZomboid" \
    "$STEAM_DIR/steamapps/common/Project Zomboid" \
    "$STEAM_DIR/steamapps/common/ProjectZomboid64"
  do
    [[ -d "$cand" ]] && { PZ_DIR="$cand"; return 0; }
  done
  return 1
}

require_paths() {
  detect_steam || die "Steam introuvable. Utilise --steam-dir <chemin>."
  detect_pz    || die "Project Zomboid introuvable. Utilise --pz-dir <chemin>."
}

VCONSOLE_FILE() { echo "$STEAM_DIR/config/vconsole.local.vcfg"; }
ZB_LIBS() { echo "$STEAM_DIR/steamapps/workshop/content/${STEAM_APPID}/${WP_ZOMBIEBUDDY}/mods/ZombieBuddy/libs"; }

# -----------------------------------------------------------------------------
# Rapport d'etat
# -----------------------------------------------------------------------------
cmd_status() {
  head_ "Etat du pack ${PACK_NAME}"
  if detect_steam; then
    ok "Steam            : $STEAM_DIR"
  else
    warn "Steam            : introuvable"
    return 0
  fi
  if detect_pz; then
    ok "Project Zomboid  : $PZ_DIR"
  else
    warn "Project Zomboid  : introuvable"
  fi

  local vf; vf="$(VCONSOLE_FILE)"
  if [[ -f "$vf" ]] && grep -q "$MARKER" "$vf"; then
    ok "Abonnements      : $(grep "${MARKER}.subscribed" "$vf" | head -1 | sed 's/.*=//' | tr -d '\"')"
  else
    warn "Abonnements      : absents"
  fi

  local subscribed=0
  for id in "$WP_VIEWPOINT" "$WP_ZOMBIEBUDDY"; do
    if [[ -d "$STEAM_DIR/steamapps/workshop/content/${STEAM_APPID}/${id}" ]]; then
      ok "Telecharge       : ${id} present dans le Workshop local"
      subscribed=1
    else
      warn "Telecharge       : ${id} ABSENT (abonne-toi dans Steam, puis relance)"
    fi
  done

  if [[ -n "$PZ_DIR" ]]; then
    for f in ZombieBuddy.jar zbNative.dll; do
      if [[ -f "$PZ_DIR/$f" ]]; then
        ok "ZombieBuddy      : $f installe"
      else
        warn "ZombieBuddy      : $f ABSENT"
      fi
    done
  fi

  head_ "Action requise"
  if [[ "$subscribed" == "1" ]]; then
    say "  1. Ferme Steam, puis relance : bash 6ix7even-pz.sh"
    say "  2. Redemarre Steam."
  else
    say "  1. Abonne-toi a 'Project Viewpoint' et 'ZombieBuddy' dans"
    say "     Steam > Atelier > Project Zomboid > Mes favoris."
  fi
  say "  3. Ajoute -agentlib:zbNative dans les Options de lancement Steam."
  say "  4. Dans le jeu : Menu principal > Mods, active Viewpoint puis ZombieBuddy."
  say "  5. Connecte-toi a ${SERVER_HOST}"
}

# -----------------------------------------------------------------------------
# Installation
# -----------------------------------------------------------------------------
cmd_install() {
  head_ "${PACK_NAME} v${PACK_VERSION} — installation du pack client"
  require_paths
  ok "Steam            : $STEAM_DIR"
  ok "Project Zomboid  : $PZ_DIR"
  say "Serveur          : ${SERVER_HOST}"

  # --- 1. Abonnements Workshop ---------------------------------------------
  head_ "1. Abonnements Steam Workshop"
  local vf; vf="$(VCONSOLE_FILE)"
  mkdir -p "$STEAM_DIR/config"

  if [[ -f "$vf" ]] && grep -q "$MARKER" "$vf"; then
    ok "Abonnements deja configures."
    sed -n "${MARKER}.subscribed" "$vf" | sed 's/^/      /'
  else
    if [[ ! -f "$vf" ]]; then
      say "  Creation de $vf"
      if [[ "$DRY_RUN" != "1" ]]; then
        cat > "$vf" <<'EOF'
"UnityCrashReporting64"		"1"
"Unitygraphicsquality"		"3"
EOF
      fi
    fi
    say "  Ajout des abonnements : ${WP_VIEWPOINT},${WP_ZOMBIEBUDDY}"
    if [[ "$DRY_RUN" != "1" ]]; then
      cp -a "$vf" "$vf.bak-${MARKER}"
      {
        printf '\n'
        printf '"%s.pack"		"%s"\n' "$MARKER" "$PACK_VERSION"
        printf '"%s.subscribed"		"%s,%s,%s"\n' "$MARKER" "$WP_VIEWPOINT" "$WP_ZOMBIEBUDDY" "$WP_VOIPFIX"
      } >> "$vf"
    fi
    ok "Abonnements ecrits dans vconsole.local.vcfg"
  fi

  say ""
  say "  Steam doit etre FERME pendant cette operation, sinon il reecrit"
  say "  vconsole.local.vcfg au demarrage et l'abonnement est perdu."
  say ""

  # --- 2. Telechargement Workshop ------------------------------------------
  head_ "2. Telechargement des mods Workshop"
  local missing=0
  for id in "$WP_VIEWPOINT" "$WP_ZOMBIEBUDDY"; do
    if [[ -d "$STEAM_DIR/steamapps/workshop/content/${STEAM_APPID}/${id}" ]]; then
      ok "${id} deja telecharge"
    else
      warn "${id} pas encore telecharge — abonne-toi dans Steam (Atelier >"
      warn "  Project Zomboid > Mes favoris) puis relance ce script."
      missing=1
    fi
  done

  # --- 3. ZombieBuddy -------------------------------------------------------
  head_ "3. Installation de ZombieBuddy (une seule fois)"
  if [[ "$missing" == "1" ]]; then
    warn "ZombieBuddy pas encore telecharge, installation du .jar/.dll ignoree."
    warn "Rejoue ce script apres le telechchargement."
  else
    local zl; zl="$(ZB_LIBS)"
    for f in ZombieBuddy.jar zbNative.dll; do
      if [[ -f "$zl/$f" ]]; then
        if [[ -f "$PZ_DIR/$f" ]] && cmp -s "$zl/$f" "$PZ_DIR/$f"; then
          ok "$f deja installe (identique)"
        else
          say "  Copie $f -> $PZ_DIR"
          run cp -a "$zl/$f" "$PZ_DIR/$f"
          ok "$f installe"
        fi
      else
        warn "$f introuvable dans $zl"
      fi
    done
  fi

  # --- 4. Argument de lancement --------------------------------------------
  head_ "4. Argument de lancement Steam"
  say "  Steam > Bibliothèque > Project Zomboid > Propriétés >"
  say "  Options de lancement (à droite du bouton JOUER) :"
  say ""
  say "      -agentlib:zbNative"
  say ""
  say "  Uniquement dans 'Options de lancement', PAS dans le champ du jeu."
  say ""
  if [[ -z "${NO_LAUNCH:-}" ]]; then
    say "  (Ce script ne modifie pas Steam automatiquement : Steam doit etre"
    say "   ferme pour que l'edition soit acceptee, et selon les versions le"
    say "   champ est gere par le client. Ajoute-le a la main.)"
  fi

  # --- 5. Bilan -------------------------------------------------------------
  head_ "5. Bilan"
  say "Pack client ${PACK_NAME} v${PACK_VERSION} prepare."
  say ""
  say "Etapes restantes :"
  if [[ "$missing" == "1" ]]; then
    say "  1. Abonne-toi a Project Viewpoint et ZombieBuddy dans Steam."
    say "  2. Relance : bash 6ix7even-pz.sh"
  else
    say "  1. Ferme puis redemarre Steam."
  fi
  say "  3. Ajoute -agentlib:zbNative dans les Options de lancement."
  say "  4. Dans le jeu : Menu principal > Mods, active Viewpoint puis ZombieBuddy."
  say "  5. Connecte-toi a ${SERVER_HOST}"
  say ""
  say "Les mods du SERVEUR (Arcadia, Raven Creek, Greenport) se telechargent"
  say "tout seuls : tu n'as rien a installer pour ceux-la."
  say ""
  say "Guide complet : docs/GUIDE_CLIENT.md"
}

# -----------------------------------------------------------------------------
# Desinstallation
# -----------------------------------------------------------------------------
cmd_uninstall() {
  head_ "${PACK_NAME} — desinstallation du pack client"
  detect_steam || die "Steam introuvable. Utilise --steam-dir <chemin>."

  local vf; vf="$(VCONSOLE_FILE)"
  if [[ -f "$vf" ]]; then
    if grep -q "$MARKER" "$vf"; then
      cp -a "$vf" "$vf.bak-${MARKER}-removed"
      run sed -i "/${MARKER}/d" "$vf"
      ok "Abonnements retires de vconsole.local.vcfg"
    else
      ok "Aucun abonnement ${MARKER} dans vconsole.local.vcfg"
    fi
  else
    ok "vconsole.local.vcfg introuvable"
  fi

  if detect_pz; then
    for f in ZombieBuddy.jar zbNative.dll; do
      if [[ -f "$PZ_DIR/$f" ]]; then
        run rm -f "$PZ_DIR/$f"
        ok "Supprime : $PZ_DIR/$f"
      fi
    done
  fi

  head_ "Reste a faire manuellement"
  say "  1. Steam > Atelier > Project Zomboid > Mes favoris :"
  say "     'Se desabonner' sur Project Viewpoint et ZombieBuddy."
  say "  2. Retirer -agentlib:zbNative des Options de lancement."
  say "  3. (Optionnel) ZombieBuddyInstaller.exe > 'Uninstall ZombieBuddy'."
}

case "$MODE" in
  install)   cmd_install ;;
  uninstall) cmd_uninstall ;;
  status)    cmd_status ;;
esac
