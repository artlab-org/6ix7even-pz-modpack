#!/usr/bin/env bash
# 6ix7even-pz : desinstallation du pack CLIENT (Windows/macOS/Linux).
#
# Retire :
#   - les abonnements Workshop du pack (via vconsole.local.vcfg)
#   - ZombieBuddy.jar et zbNative.dll du dossier Project Zomboid
#
# Ne touche PAS au serveur : la desinstallation serveur est une operation
# de configuration (voir install-server.sh et le README).

set -euo pipefail

STEAM_DIR=""
PZ_DIR=""
DRY_RUN=0

usage() {
  cat <<EOF
6ix7even-pz desinstallation client

Usage:
  uninstall.sh [options]

Options:
  --steam-dir <path>   Dossier Steam (defaut: auto-detection)
  --pz-dir <path>      Dossier Project Zomboid (defaut: auto-detection)
  --dry-run            Afficher sans modifier
  -h, --help           Cette aide
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --steam-dir) STEAM_DIR="$2"; shift 2 ;;
    --pz-dir) PZ_DIR="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Option inconnue: $1" >&2; usage; exit 2 ;;
  esac
done

say()  { printf '%s\n' "$*"; }
step() { printf '\n=== %s ===\n' "$*"; }
run()  { if [[ "$DRY_RUN" == "1" ]]; then printf '[dry-run] %s\n' "$*"; else "$@"; fi; }

step "6ix7even-pz — desinstallation client"

# --- Detection Steam ---------------------------------------------------------
if [[ -z "$STEAM_DIR" ]]; then
  for cand in "$HOME/.local/share/Steam" "$HOME/.steam/steam" "$HOME/.steam/root" \
              "$HOME/Steam" "/mnt/c/Program Files (x86)/Steam" "/mnt/c/Program Files/Steam"; do
    if [[ -d "$cand/steamapps" ]]; then STEAM_DIR="$cand"; break; fi
  done
fi
[[ -n "$STEAM_DIR" ]] || { echo "Steam introuvable. Utilise --steam-dir." >&2; exit 1; }
say "Steam : $STEAM_DIR"

# --- Detection PZ ------------------------------------------------------------
if [[ -z "$PZ_DIR" ]]; then
  for cand in "$STEAM_DIR/steamapps/common/ProjectZomboid" \
              "$STEAM_DIR/steamapps/common/Project Zomboid"; do
    if [[ -d "$cand" ]]; then PZ_DIR="$cand"; break; fi
  done
fi
[[ -n "$PZ_DIR" ]] || { echo "Project Zomboid introuvable. Utilise --pz-dir." >&2; exit 1; }
say "PZ    : $PZ_DIR"

# --- Retrait des abonnements -------------------------------------------------
step "Retrait des abonnements Workshop"
VCONSOLE_FILE="$STEAM_DIR/config/vconsole.local.vcfg"
if [[ -f "$VCONSOLE_FILE" ]]; then
  if grep -q "6ix7even-pz" "$VCONSOLE_FILE"; then
    cp -a "$VCONSOLE_FILE" "$VCONSOLE_FILE.bak-6ix7even-pz-removed"
    run sed -i '/6ix7even-pz/d' "$VCONSOLE_FILE"
    say "Abonnements 6ix7even-pz retires de vconsole.local.vcfg"
  else
    say "Aucun abonnement 6ix7even-pz trouve."
  fi
else
  say "vconsole.local.vcfg introuvable, rien a retirer."
fi

# --- Suppression des fichiers ZombieBuddy ------------------------------------
step "Suppression de ZombieBuddy"
for f in ZombieBuddy.jar zbNative.dll; do
  if [[ -f "$PZ_DIR/$f" ]]; then
    run rm -f "$PZ_DIR/$f"
    say "Supprime : $PZ_DIR/$f"
  else
    say "Absent : $PZ_DIR/$f"
  fi
done

# --- Rappel ------------------------------------------------------------------
step "Rappel"
say "Il reste a faire manuellement :"
say " 1. Dans Steam, te desabonner de 'Project Viewpoint' et 'ZombieBuddy'"
say "    (Atelier > Project Zomboid > Mes favoris > bouton 'Se desabonner')."
say " 2. Retirer l'argument de lancement -agentlib:zbNative"
say "    (Steam > Proprietes > Options de lancement)."
say ""
say "Desinstaller aussi l'injecteur ZombieBuddy (option 'Uninstall ZombieBuddy'"
say "dans ZombieBuddyInstaller.exe) si tu l'as utilise."
