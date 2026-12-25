# =============================================================================
# Spotify Gwen Theme — Instalador / Atualizador (Windows PowerShell)
# Uso direto (1 comando, abra o PowerShell NORMAL, sem Administrador):
#   iwr -useb https://raw.githubusercontent.com/PedroCasado15/SpotifyGwenTheme/main/install.ps1 | iex
#
# Opcionais (antes de rodar):
#   $env:GWEN_SCHEME = "Mist"
#   $env:GWEN_WITH_MARKETPLACE = "1"
# =============================================================================

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$RepoOwner = "PedroCasado15"
$RepoName  = "SpotifyGwenTheme"
$Branch    = "main"
$ThemeName = "Gwen"
$RawBase   = "https://raw.githubusercontent.com/$RepoOwner/$RepoName/$Branch"

$Scheme = if ($env:GWEN_SCHEME -in @("Hallowed", "Mist")) { $env:GWEN_SCHEME } else { "Hallowed" }
$WithMarketplace = ($env:GWEN_WITH_MARKETPLACE -eq "1")

function Find-Spicetify {
    $cmd = Get-Command spicetify -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        "$env:LOCALAPPDATA\spicetify\spicetify.exe",
        "$env:LOCALAPPDATA\Microsoft\WinGet\Links\spicetify.exe"
    )
    foreach ($p in $candidates) {
        if (Test-Path -LiteralPath $p) { return $p }
    }

    $wingetPkg = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Spicetify.Spicetify*\spicetify.exe" -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
    if ($wingetPkg) { return $wingetPkg }

    return $null
}

Write-Host "`n=== Spotify Gwen Theme ===" -ForegroundColor Cyan

# 0. Avisar se estiver rodando como Administrador
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if ($currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Voce abriu o PowerShell como Administrador."
    Write-Warning "Feche esta janela e abra o PowerShell NORMAL (sem Administrador) para o Spicetify funcionar sem erro de permissao."
    return
}

# 1. Verificar Spotify Desktop (nao Microsoft Store)
$spotifyExe = Join-Path $env:APPDATA "Spotify\Spotify.exe"
if (-not (Test-Path -LiteralPath $spotifyExe)) {
    Write-Warning "Spotify Desktop nao encontrado em '$spotifyExe'."
    Write-Warning "Lembre-se: o Spicetify exige a versao desktop do site oficial (nao a da Microsoft Store)."
}

# 2. Verificar / instalar Spicetify CLI
$spicetifyExe = Find-Spicetify
if (-not $spicetifyExe) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "Spicetify nao encontrado. Instalando via winget..." -ForegroundColor Yellow
        winget install --id Spicetify.Spicetify -e --accept-source-agreements --accept-package-agreements --disable-interactivity
        $spicetifyExe = Find-Spicetify
    }
    if (-not $spicetifyExe) {
        throw "Nao foi possivel encontrar o spicetify.exe. Instale manualmente em https://spicetify.app e rode este comando novamente."
    }
}

$spDir = Split-Path -Parent $spicetifyExe
if ($env:PATH -notlike "*$spDir*") {
    $env:PATH = "$spDir;$env:PATH"
}
Write-Host "Spicetify encontrado: $spicetifyExe" -ForegroundColor Green

# 3. Preparar pasta do tema
$userData = (& $spicetifyExe path userdata 2>$null).Trim()
if (-not $userData) {
    $userData = Join-Path $env:APPDATA "spicetify"
}
$themeDir  = Join-Path $userData "Themes\$ThemeName"
$assetsDir = Join-Path $themeDir "assets"
New-Item -ItemType Directory -Path $assetsDir -Force | Out-Null

# 4. Copiar arquivos locais (se executado de um clone) ou baixar do GitHub
$localRoot = if ($PSScriptRoot) { $PSScriptRoot } else { "" }
$files = @("color.ini", "user.css", "theme.js", "assets\gwen.jpg")

$hasLocalFiles = $false
if ($localRoot) {
    $hasLocalFiles = Test-Path -LiteralPath (Join-Path $localRoot "color.ini")
}

if ($hasLocalFiles) {
    Write-Host "Copiando arquivos locais para '$themeDir'..." -ForegroundColor Cyan
    foreach ($rel in $files) {
        Copy-Item -LiteralPath (Join-Path $localRoot $rel) -Destination (Join-Path $themeDir $rel) -Force
    }
} else {
    Write-Host "Baixando arquivos do GitHub ($RepoOwner/$RepoName)..." -ForegroundColor Cyan
    foreach ($rel in $files) {
        $url = "$RawBase/$($rel -replace '\\', '/')"
        $dest = Join-Path $themeDir $rel
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $dest
    }
}

# 5. Opcional: instalar Spicetify Marketplace
if ($WithMarketplace) {
    Write-Host "Instalando Spicetify Marketplace..." -ForegroundColor Cyan
    Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/spicetify/spicetify-marketplace/main/resources/install.ps1" | Invoke-Expression
}

# 6. Configurar tema no Spicetify
Write-Host "Aplicando configuracoes do tema Gwen ($Scheme)..." -ForegroundColor Cyan
& $spicetifyExe config `
    current_theme $ThemeName `
    color_scheme $Scheme `
    overwrite_assets 1 `
    inject_css 1 `
    inject_theme_js 1 `
    replace_colors 1

# 7. Backup (se nao houver ou estiver desatualizado) e Apply
$backupDir = Join-Path $userData "Backup"
$hasBackup = (Test-Path -LiteralPath $backupDir) -and ((Get-ChildItem -LiteralPath $backupDir -ErrorAction SilentlyContinue | Measure-Object).Count -gt 0)

$applySucceeded = $false
if (-not $hasBackup) {
    Write-Host "Criando backup inicial e aplicando..." -ForegroundColor Cyan
    & $spicetifyExe backup apply
    $applySucceeded = ($LASTEXITCODE -eq 0)
} else {
    Write-Host "Aplicando tema..." -ForegroundColor Cyan
    $applyOut = (& $spicetifyExe apply 2>&1 | Out-String)
    Write-Host $applyOut
    if ($LASTEXITCODE -eq 0 -and $applyOut -notmatch "mismatched") {
        $applySucceeded = $true
    } elseif ($applyOut -match "mismatched|backup apply") {
        Write-Host "Backup desatualizado detectado (Spotify foi atualizado). Atualizando backup e reaplicando..." -ForegroundColor Yellow
        & $spicetifyExe backup apply
        $applySucceeded = ($LASTEXITCODE -eq 0)
    }
}

if ($applySucceeded) {
    Write-Host "`nPronto! Reinicie o Spotify (ou aperte Ctrl + Shift + R) para ver o tema Gwen." -ForegroundColor Green
} else {
    Write-Warning "`nNao foi possivel aplicar o tema automaticamente. Rode 'spicetify backup apply' no PowerShell para ver o erro detalhado."
}
