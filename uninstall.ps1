# 6ix7even-pz : desinstallation du pack CLIENT (Windows).
#
# Retire :
#   - les abonnements Workshop du pack (via vconsole.local.vcfg)
#   - ZombieBuddy.jar et zbNative.dll du dossier Project Zomboid
#
# Ne touche PAS au serveur.

[CmdletBinding()]
param(
    [string]$SteamDir = "",
    [string]$PzDir = "",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Write-Step($m) { Write-Host ""; Write-Host "=== $m ===" -ForegroundColor Cyan }
function Write-Err($m)  { Write-Host "ERREUR: $m" -ForegroundColor Red; exit 1 }

Write-Step "6ix7even-pz - desinstallation client"

# --- Detection Steam ---------------------------------------------------------
if (-not $SteamDir) {
    foreach ($c in @(
            "$env:ProgramFiles(x86)\Steam",
            "$env:ProgramFiles\Steam",
            "$env:LOCALAPPDATA\Steam"
        )) {
        if ($c -and (Test-Path (Join-Path $c "steamapps"))) { $SteamDir = $c; break }
    }
}
if (-not $SteamDir) { Write-Err "Steam introuvable. Utilise -SteamDir." }
Write-Host "Steam : $SteamDir"

# --- Detection PZ ------------------------------------------------------------
if (-not $PzDir) {
    foreach ($c in @(
            (Join-Path $SteamDir "steamapps\common\ProjectZomboid"),
            (Join-Path $SteamDir "steamapps\common\Project Zomboid")
        )) {
        if (Test-Path $c) { $PzDir = $c; break }
    }
}
if (-not $PzDir) { Write-Err "Project Zomboid introuvable. Utilise -PzDir." }
Write-Host "PZ    : $PzDir"

# --- Retrait des abonnements -------------------------------------------------
Write-Step "Retrait des abonnements Workshop"
$vconsoleFile = Join-Path $SteamDir "config\vconsole.local.vcfg"
if (Test-Path $vconsoleFile) {
    $content = Get-Content $vconsoleFile -Raw
    if ($content -match "6ix7even-pz") {
        Copy-Item $vconsoleFile "$vconsoleFile.bak-6ix7even-pz-removed" -Force
        if (-not $DryRun) {
            (Get-Content $vconsoleFile) | Where-Object { $_ -notmatch "6ix7even-pz" } |
                Set-Content $vconsoleFile -Encoding UTF8
        }
        Write-Host "Abonnements 6ix7even-pz retires."
    } else {
        Write-Host "Aucun abonnement 6ix7even-pz trouve."
    }
} else {
    Write-Host "vconsole.local.vcfg introuvable."
}

# --- Suppression ZombieBuddy -------------------------------------------------
Write-Step "Suppression de ZombieBuddy"
foreach ($f in @("ZombieBuddy.jar", "zbNative.dll")) {
    $p = Join-Path $PzDir $f
    if (Test-Path $p) {
        Write-Host "Supprime : $p"
        if (-not $DryRun) { Remove-Item $p -Force }
    } else {
        Write-Host "Absent : $p"
    }
}

# --- Rappel ------------------------------------------------------------------
Write-Step "Rappel"
Write-Host "Il reste a faire manuellement :"
Write-Host " 1. Dans Steam, te desabonner de 'Project Viewpoint' et 'ZombieBuddy'."
Write-Host " 2. Retirer l'argument de lancement -agentlib:zbNative."
Write-Host ""
Write-Host "Desinstaller aussi l'injecteur ZombieBuddy"
Write-Host "(option 'Uninstall ZombieBuddy' dans ZombieBuddyInstaller.exe)."
