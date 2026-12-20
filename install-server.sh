#!/usr/bin/env bash
# 6ix7even-pz : installateur SERVEUR du modpack Project Zomboid "6ix7even".
#
# Applique la selection de mods du pack sur un serveur dedie PZ :
#   1. backup de la config
#   2. ecrit Mods= / WorkshopItems= / Map= / AntiCheat* dans le .ini
#   3. regle HoursForCorpseRemoval dans le SandboxVars.lua
#   4. (optionnel) applique la meme config au docker-compose de l'image
#      renegademaster/zomboid-dedicated-server
#
# Le serveur telecharge ensuite les mods Workshop au demarrage.
# Les clients recoivent automatiquement les mods serveur a la connexion.
#
# Usage:
#   install-server.sh --server-dir /opt/pz-fresh [--compose /opt/pz-fresh/docker-compose.yml]
#                     [--server-name pz-fresh] [--max-ram 4096m] [--dry-run]

set -euo pipefail

PACK_VERSION="1.0.0"

SERVER_DIR=""
COMPOSE=""
SERVER_NAME="pz-fresh"
MAX_RAM="4096m"
DRY_RUN=0

# --- La selection du pack (source : pack.json) -------------------------------
MODS="ArcadiaRVInterior_B42_MP;ArcadiaRVInterior_B42_Vanilla;RavenCreekB42;GreenportB42;DsVoipFix"
WORKSHOP_IDS="3773972040;3484263516;3747595202;3783555630"
MAPS="vehicle_interior_arcadia75;Raven Creek B42;Greenport, KY;Muldraugh, KY"

usage() {
  cat <<EOF
6ix7even-pz installateur serveur v${PACK_VERSION}

Usage:
  install-server.sh --server-dir <dir> [options]

Options:
  --server-dir <dir>   Dossier du serveur (contient Zomboid/Server/*.ini)
  --compose <file>     docker-compose.yml a mettre a jour (optionnel)
  --server-name <name> Nom du serveur (defaut: ${SERVER_NAME})
  --max-ram <ram>      RAM JVM pour le compose, ex 4096m (defaut: ${MAX_RAM})
  --dry-run            Afficher sans modifier
  -h, --help           Cette aide
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --server-dir) SERVER_DIR="$2"; shift 2 ;;
    --compose) COMPOSE="$2"; shift 2 ;;
    --server-name) SERVER_NAME="$2"; shift 2 ;;
    --max-ram) MAX_RAM="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Option inconnue: $1" >&2; usage; exit 2 ;;
  esac
done

say()  { printf '%s\n' "$*"; }
step() { printf '\n=== %s ===\n' "$*"; }
die()  { printf 'ERREUR: %s\n' "$*" >&2; exit 1; }

[[ -n "$SERVER_DIR" ]] || { usage; die "--server-dir est obligatoire."; }

INI="$SERVER_DIR/Zomboid/Server/${SERVER_NAME}.ini"
LUA="$SERVER_DIR/Zomboid/Server/${SERVER_NAME}_SandboxVars.lua"

step "6ix7even-pz — installateur serveur v${PACK_VERSION}"
say "Serveur  : $SERVER_DIR"
say "Fichier  : $INI"

[[ -f "$INI" ]] || die "Introuvable : $INI"

# --- Backup ------------------------------------------------------------------
step "Backup"
if [[ -f "$INI.bak-6ix7even-pz" ]]; then
  say "Backup deja present, conserve : $INI.bak-6ix7even-pz"
else
  cp -a "$INI" "$INI.bak-6ix7even-pz"
  say "Backup cree : $INI.bak-6ix7even-pz"
fi

# --- Mise a jour du .ini -----------------------------------------------------
step "Configuration du .ini"

set_kv() {
  # set_kv <fichier> <cle> <valeur>
  local f="$1" key="$2" val="$3"
  if grep -qE "^${key}=" "$f"; then
    if [[ "$DRY_RUN" == "1" ]]; then
      say "[dry-run] $key=$val"
    else
      sed -i "s|^${key}=.*|${key}=${val}|" "$f"
      say "  $key=$val"
    fi
  else
    if [[ "$DRY_RUN" == "1" ]]; then
      say "[dry-run] ajout $key=$val"
    else
      printf '%s=%s\n' "$key" "$val" >> "$f"
      say "  ajout $key=$val"
    fi
  fi
}

set_kv "$INI" "Mods" "$MODS"
set_kv "$INI" "WorkshopItems" "$WORKSHOP_IDS"
set_kv "$INI" "Map" "$MAPS"
set_kv "$INI" "AntiCheatSpeed" "4"
set_kv "$INI" "AntiCheatNoClip" "4"

# --- VoIP de proximite (natif PZ) -------------------------------------------
# VoiceEnable active la voix de proximite ; Voice3D la rend directionnelle.
# Portee 10 -> 100 tuiles : on entend ses voisins de jeu, pas la ville
# entiere. Le correctif DsVoipFix (voir MODS) gere la radio/walkie a
# distance, qui est cassee de facon native en B42 sur serveur dedie.
set_kv "$INI" "VoiceEnable" "true"
set_kv "$INI" "VoiceMinDistance" "10.0"
set_kv "$INI" "VoiceMaxDistance" "100.0"
set_kv "$INI" "Voice3D" "true"

# --- SandboxVars -------------------------------------------------------------
step "Configuration Sandbox"
if [[ -f "$LUA" ]]; then
  if grep -qE "^[[:space:]]*HoursForCorpseRemoval[[:space:]]*=" "$LUA"; then
    if [[ "$DRY_RUN" == "1" ]]; then
      say "[dry-run] HoursForCorpseRemoval -> 24.0"
    else
      sed -i -E "s|^([[:space:]]*HoursForCorpseRemoval[[:space:]]*=[[:space:]]*)[0-9.]+(,.*)$|\12424.0\2|" "$LUA"
      say "  HoursForCorpseRemoval -> 24.0"
    fi
  else
    say "  HoursForCorpseRemoval absent (laisser tel quel)"
  fi
else
  say "  SandboxVars introuvable ($LUA), ignore"
fi

# --- docker-compose ----------------------------------------------------------
if [[ -n "$COMPOSE" ]]; then
  step "docker-compose"
  [[ -f "$COMPOSE" ]] || die "Compose introuvable : $COMPOSE"
  if [[ ! -f "$COMPOSE.bak-6ix7even-pz" ]]; then
    cp -a "$COMPOSE" "$COMPOSE.bak-6ix7even-pz"
    say "Backup cree : $COMPOSE.bak-6ix7even-pz"
  fi
  if [[ "$DRY_RUN" == "1" ]]; then
    say "[dry-run] MAP_NAMES / MOD_NAMES / MOD_WORKSHOP_IDS / MAX_RAM=$MAX_RAM"
  else
    setenv_compose() {
      local key="$1" val="$2"
      if grep -qE "^[[:space:]]*${key}:" "$COMPOSE"; then
        sed -i -E "s|^([[:space:]]*${key}:).*$|\1 \"${val}\"|" "$COMPOSE"
      else
        printf '      %s: "%s"\n' "$key" "$val" >> "$COMPOSE"
      fi
      say "  $key=\"$val\""
    }
    setenv_compose "MAP_NAMES" "$MAPS"
    setenv_compose "MOD_NAMES" "$MODS"
    setenv_compose "MOD_WORKSHOP_IDS" "$WORKSHOP_IDS"
    setenv_compose "MAX_RAM" "$MAX_RAM"
  fi
fi

# --- Bilan -------------------------------------------------------------------
step "Bilan"
say "Configuration serveur 6ix7even-pz v${PACK_VERSION} appliquee."
say ""
say "Mods serveur  : $MODS"
say "WorkshopItems  : $WORKSHOP_IDS"
say "Map            : $MAPS"
say ""
say "Prochaines etapes :"
say " 1. Redemarre le serveur (docker compose up -d, ou le service systemd)."
say " 2. Au demarrage, le serveur telecharge les 3 mods Workshop (~1 Go)"
say "    dans steamapps/workshop/content/108600/."
say " 3. Verifie dans les logs :"
say "      *** SERVER STARTED ***"
say "      [ArcadiaRVSeatingCompat] initialized"
say " 4. Les clients telechargent automatiquement les mods serveur."
say ""
say "IMPORTANT : Arcadia est incompatible avec tout autre mod d'interieur"
say "de vehicule (Project RV Interior, RV Interior, add-ons)."
