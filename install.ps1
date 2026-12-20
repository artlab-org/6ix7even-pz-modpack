# 6ix7even-pz : installateur client du modpack Project Zomboid "6ix7even".
#
# Ce que fait ce script :
#   1. verifie que Steam + Project Zomboid sont installes
#   2. s'abonne aux items Steam Workshop du pack cote client
#   3. copie ZombieBuddy.jar + zbNative.dll dans le dossier PZ (une seule fois)
#   4. affiche l'argument de lancement Steam a ajouter (-agentlib:zbNative)
#
# Il ne modifie QUE le client. Le serveur est configure separement.

[CmdletBinding()]
param(
    [string]$SteamDir = "",
    [string]$PzDir = "",
    [switch]$SkipZombieBuddy,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$PackVersion = "1.0.0"
$SteamAppId = 108600

# --- Mods client -------------------------------------------------------------
$ClientMods = @(
    @{ WorkshopId = "3809306528"; ModId = "Viewpoint";     Title = "Project Viewpoint" },
    @{ WorkshopId = "3619862853"; ModId = "ZombieBuddy";   Title = "ZombieBuddy" },
    @{ WorkshopId = "3783555630"; ModId = "DsVoipFix";     Title = "Dedicated Server VOIP/Chat Fix [B42]" }
)
$WorkshopIdsCsv = ($ClientMods | ForEach-Object { $_.WorkshopId }) -join ","

function Write-Step($m) { Write-Host ""; Write-Host "=== $m ===" -ForegroundColor Cyan }
function Write-Warn($m) { Write-Host "ATTENTION: $m" -ForegroundColor Yellow }
function Write-Err($m)  { Write-Host "ERREUR: $m" -ForegroundColor Red; exit 1 }

Write-Step "6ix7even-pz - installateur client v$PackVersion"

# --- 1. Detection Steam ------------------------------------------------------
if (-not $SteamDir) {
    $cands = @(
        "$env:ProgramFiles(x86)\Steam",
        "$env:ProgramFiles\Steam",
        "$env:LOCALAPPDATA\Steam",
        "$HOME\.local\share\Steam"
    )
    foreach ($c in $cands) {
        if ($c -and (Test-Path (Join-Path $c "steamapps"))) { $SteamDir = $c; break }
    }
}
if (-not $SteamDir -or -not (Test-Path (Join-Path $SteamDir "steamapps"))) {
    Write-Err "Steam introuvable. Utilise -SteamDir <chemin>."
}
Write-Host "Steam      : $SteamDir"
Write-Host "Workshop   : https://steamcommunity.com/app/$SteamAppId/workshop/"

# --- 2. Detection Project Zomboid -------------------------------------------
if (-not $PzDir) {
    foreach ($c in @(
            (Join-Path $SteamDir "steamapps\common\ProjectZomboid"),
            (Join-Path $SteamDir "steamapps\common\Project Zomboid")
        )) {
        if (Test-Path $c) { $PzDir = $c; break }
    }
}
if (-not $PzDir -or -not (Test-Path $PzDir)) {
    Write-Err "Project Zomboid introuvable. Utilise -PzDir <chemin>."
}
Write-Host "PZ        : $PzDir"

# --- 3. Abonnement Steam Workshop -------------------------------------------
Write-Step "Abonnement Steam Workshop"

# Steam materialise les abonnements a partir de vconsole.local.vcfg.
# Steam doit etre FERME pendant l'ecriture.
$steamRunning = Get-Process -Name "steam" -ErrorAction SilentlyContinue
if ($steamRunning) {
    Write-Warn "Steam est EN COURS D'EXECUTION."
    Write-Warn "Ferme Steam (y compris en arriere-plan) puis relance ce script,"
    Write-Warn "sinon Steam ecrase vconsole.local.vcfg au demarrage."
    $answer = Read-Host "Continuer quand meme ? (o/N)"
    if ($answer -ne "o") { exit 0 }
}

$vconsoleDir = Join-Path $SteamDir "config"
$vconsoleFile = Join-Path $vconsoleDir "vconsole.local.vcfg"
New-Item -ItemType Directory -Force -Path $vconsoleDir | Out-Null

if (-not (Test-Path $vconsoleFile)) {
    Write-Host "Creation de $vconsoleFile"
    if (-not $DryRun) {
        Set-Content -Path $vconsoleFile -Encoding UTF8 -Value @(
            '"UnityCrashReporting64"		"1"',
            '"Unitygraphicsquality"		"3"'
        )
    }
}

$content = Get-Content $vconsoleFile -Raw -ErrorAction SilentlyContinue
if ($content -match "6ix7even-pz") {
    Write-Host "Abonnements deja configures (marqueur 6ix7even-pz present)."
} else {
    Write-Host "Ajout des abonnements : $WorkshopIdsCsv"
    if (-not $DryRun) {
        Copy-Item $vconsoleFile "$vconsoleFile.bak-6ix7even-pz" -Force
        Add-Content -Path $vconsoleFile -Encoding UTF8 -Value @(
            "",
            '"6ix7even-pz.pack"		"' + $PackVersion + '"',
            '"6ix7even-pz.subscribed"		"' + $WorkshopIdsCsv + '"'
        )
    }
}

Write-Host ""
Write-Host "Redemarre Steam, puis verifie dans :"
Write-Host "  Steam > Atelier > Project Zomboid > Mes favoris"
Write-Host "  - Project Viewpoint"
Write-Host "  - ZombieBuddy"
Write-Host ""

# --- 4. ZombieBuddy : jar + dll native ---------------------------------------
Write-Step "ZombieBuddy (framework Java)"

$zbId = "3619862853"
$zbSrc = Join-Path $SteamDir "steamapps\workshop\content\$SteamAppId\$zbId\mods\ZombieBuddy\libs"

if ($SkipZombieBuddy) {
    Write-Host "Ignore (-SkipZombieBuddy)."
} else {
    if (-not (Test-Path $zbSrc)) {
        Write-Warn "ZombieBuddy pas encore telecharge : $zbSrc absent."
        Write-Warn "Telecharge-le via Steam d'abord, puis re-execute ce script."
    } else {
        foreach ($f in @("ZombieBuddy.jar", "zbNative.dll")) {
            $src = Join-Path $zbSrc $f
            if (Test-Path $src) {
                Write-Host "Copie $f -> $PzDir"
                if (-not $DryRun) { Copy-Item $src (Join-Path $PzDir $f) -Force }
            } else {
                Write-Warn "$f introuvable dans $zbSrc"
            }
        }
        Write-Host "OK : ZombieBuddy.jar et zbNative.dll sont dans $PzDir."
    }
}

# --- 5. Argument de lancement -----------------------------------------------
Write-Step "Argument de lancement Steam"

Write-Host "Steam > Bibliothèque > Project Zomboid > Propriétés > Options de lancement :"
Write-Host "  -agentlib:zbNative"
Write-Host ""
Write-Host "Colle-le uniquement dans 'Options de lancement' (a droite de JOUER),"
Write-Host "pas dans le champ du jeu."

# --- Bilan -------------------------------------------------------------------
Write-Step "Bilan"
Write-Host "Pack client 6ix7even-pz v$PackVersion prepare."
Write-Host ""
Write-Host "Prochaines etapes :"
Write-Host " 1. Redemarre Steam."
Write-Host " 2. Verifie Project Viewpoint et ZombieBuddy dans Mes favoris."
Write-Host " 3. Si ZombieBuddy n'a pas ete copie : telecharge-le via Steam"
Write-Host "    puis re-execute ce script."
Write-Host " 4. Ajoute l'argument de lancement -agentlib:zbNative."
Write-Host " 5. Dans le jeu : Menu principal > Mods, active Viewpoint puis ZombieBuddy."
Write-Host " 6. Connecte-toi au serveur : pz.6ix7even.cc"
Write-Host ""
Write-Host "Le serveur a ses propres mods (Arcadia, Raven Creek, Greenport) :"
Write-Host "ils se telechargent automatiquement, tu n'as rien a faire."
Write-Host ""
Write-Host "Guide detaille : docs/GUIDE_CLIENT.md"
