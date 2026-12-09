<#
.SYNOPSIS
    Guided Windows setup for the Sotero skill and optional Lean/Mathlib pilot verification.
.DESCRIPTION
    Performs a read-only preflight inspection first, announces any planned file writes or
    downloads before applying them, installs the Sotero skill for Codex and/or Antigravity,
    and optionally prepares elan + Lean v4.36.0 + Mathlib cache for examples/weighted-index.
#>
[CmdletBinding()]
param(
    [ValidateSet('Codex', 'Antigravity', 'Both')]
    [string]$Agent = 'Codex',

    [switch]$WithLean,

    [switch]$Force,

    [switch]$Yes,

    [string]$SkillDirOverride
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$SourceSkillDir = Join-Path $RepoRoot 'sotero'
$PilotDir = Join-Path $RepoRoot 'examples\weighted-index'
$ToolchainFile = Join-Path $PilotDir 'lean-toolchain'

if (-not (Test-Path -LiteralPath (Join-Path $SourceSkillDir 'SKILL.md') -PathType Leaf)) {
    throw "Cannot locate source skill at $SourceSkillDir"
}

function Get-DirectoryHashMap {
    param([Parameter(Mandatory)][string]$RootPath)
    $map = @{}
    $base = (Resolve-Path -LiteralPath $RootPath).Path.TrimEnd('\', '/')
    Get-ChildItem -LiteralPath $base -Recurse -File | Sort-Object FullName | ForEach-Object {
        $rel = $_.FullName.Substring($base.Length).TrimStart('\', '/')
        $map[$rel] = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
    }
    return $map
}

function Test-SkillMatchesSource {
    param(
        [Parameter(Mandatory)][string]$TargetDir,
        [Parameter(Mandatory)][hashtable]$SourceHashes
    )
    if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
        return $false
    }
    $targetHashes = Get-DirectoryHashMap -RootPath $TargetDir
    if ($targetHashes.Count -ne $SourceHashes.Count) {
        return $false
    }
    foreach ($key in $SourceHashes.Keys) {
        if (-not $targetHashes.ContainsKey($key) -or $targetHashes[$key] -ne $SourceHashes[$key]) {
            return $false
        }
    }
    return $true
}

function Resolve-TargetSkillDirs {
    if ($SkillDirOverride) {
        return @($SkillDirOverride)
    }
    switch ($Agent) {
        'Codex'       { return @((Join-Path $HOME '.agents\skills\sotero')) }
        'Antigravity' { return @((Join-Path $HOME '.gemini\config\skills\sotero')) }
        'Both'        {
            return @(
                (Join-Path $HOME '.agents\skills\sotero'),
                (Join-Path $HOME '.gemini\config\skills\sotero')
            )
        }
    }
}

function Find-ExistingTool {
    param([Parameter(Mandatory)][string]$Name)
    $cmd = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    $elanCandidate = Join-Path $HOME ".elan\bin\$Name.exe"
    if (Test-Path -LiteralPath $elanCandidate -PathType Leaf) { return $elanCandidate }
    return $null
}

# --- Read-only preflight inspection (no elan proxy downloads triggered) ---
$osVersion = [System.Environment]::OSVersion.VersionString
$osArch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture
$targetDriveRoot = [System.IO.Path]::GetPathRoot($RepoRoot).TrimEnd('\', ':')
$drive = Get-PSDrive -Name $targetDriveRoot -ErrorAction SilentlyContinue
$freeGiB = if ($drive) { [math]::Round($drive.Free / 1GB, 2) } else { 'unknown' }

$sourceHashes = Get-DirectoryHashMap -RootPath $SourceSkillDir
$targetDirs = Resolve-TargetSkillDirs

$elanExe = Find-ExistingTool -Name 'elan'
$leanExe = Find-ExistingTool -Name 'lean'
$lakeExe = Find-ExistingTool -Name 'lake'
$pinnedToolchain = if (Test-Path -LiteralPath $ToolchainFile -PathType Leaf) {
    (Get-Content -LiteralPath $ToolchainFile -Raw).Trim()
} else {
    $null
}

$installedToolchains = @()
if ($elanExe) {
    $tcOut = & $elanExe toolchain list 2>$null
    if ($LASTEXITCODE -eq 0 -and $tcOut) {
        $installedToolchains = @($tcOut | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    }
}

$toolchainInstalled = $false
if ($pinnedToolchain) {
    foreach ($tc in $installedToolchains) {
        if ($tc -eq $pinnedToolchain -or $tc -like "$pinnedToolchain *") {
            $toolchainInstalled = $true
            break
        }
    }
}

$mathlibPresent = Test-Path -LiteralPath (Join-Path $PilotDir '.lake\packages\mathlib') -PathType Container

Write-Host '=== Sotero Windows Setup Preflight ==='
Write-Host "Platform      : $osVersion ($osArch)"
Write-Host "Drive $targetDriveRoot`: free : $freeGiB GiB"
Write-Host "Source skill  : $SourceSkillDir"
Write-Host "Agent mode    : $Agent"

$plannedActions = [System.Collections.Generic.List[string]]::new()
$plannedDownloads = [System.Collections.Generic.List[string]]::new()

foreach ($dest in $targetDirs) {
    if (Test-SkillMatchesSource -TargetDir $dest -SourceHashes $sourceHashes) {
        Write-Host "Skill target  : $dest (already up-to-date)"
    } elseif (Test-Path -LiteralPath $dest) {
        if ($Force) {
            $plannedActions.Add("Back up existing skill at '$dest' and install current Sotero files.")
        } else {
            throw "Existing installation at '$dest' differs from repository source. Re-run with -Force to back up and upgrade."
        }
    } else {
        $plannedActions.Add("Install Sotero skill to '$dest'.")
    }
}

if ($WithLean) {
    if (-not (Test-Path -LiteralPath $ToolchainFile -PathType Leaf)) {
        throw "Missing pinned toolchain file: $ToolchainFile"
    }
    Write-Host "Pinned Lean   : $pinnedToolchain"
    Write-Host "elan          : $(if ($elanExe) { $elanExe } else { 'missing' })"
    Write-Host "Toolchain     : $(if ($toolchainInstalled) { 'installed' } else { 'missing' })"
    Write-Host "Mathlib dir   : $(if ($mathlibPresent) { 'present' } else { 'missing' })"

    if (-not $elanExe) {
        $plannedDownloads.Add('Download elan installer from https://elan.lean-lang.org/elan-init.ps1')
        $plannedActions.Add('Install elan without triggering a default toolchain download.')
    }
    if (-not $toolchainInstalled) {
        $plannedDownloads.Add("Download Lean toolchain '$pinnedToolchain' (~3.2 GiB unpacked) via elan")
        $plannedActions.Add("Run 'elan toolchain install $pinnedToolchain'.")
    }
    if (-not $mathlibPresent) {
        $plannedDownloads.Add('Download pinned Mathlib source and prebuilt cache (~6.8 GiB in .lake) via lake exe cache get')
        $plannedActions.Add("Prepare Mathlib in '$PilotDir' without modifying lake-manifest.json.")
    }
    $plannedActions.Add("Run smoke verification: 'lake env lean Smoke.lean' in '$PilotDir'.")
}

if ($plannedActions.Count -eq 0) {
    Write-Host 'Everything requested is already installed and up-to-date.'
    exit 0
}

Write-Host ''
Write-Host 'Planned changes:'
foreach ($act in $plannedActions) { Write-Host "  - $act" }

if ($plannedDownloads.Count -gt 0) {
    Write-Host ''
    Write-Host 'Planned downloads:'
    foreach ($dl in $plannedDownloads) { Write-Host "  - $dl" }
    if ($freeGiB -ne 'unknown' -and $freeGiB -lt 12) {
        Write-Warning "Free space on drive $targetDriveRoot`: is $freeGiB GiB; ~10-12 GiB is recommended for Lean + Mathlib."
    }
}

if (-not $Yes) {
    $reply = Read-Host 'Proceed with these changes? [y/N]'
    if ($reply -notin @('y', 'Y', 'yes', 'YES')) {
        Write-Host 'Aborted by user. No files were modified.'
        exit 1
    }
}

# --- Install / update skill ---
foreach ($dest in $targetDirs) {
    if (Test-SkillMatchesSource -TargetDir $dest -SourceHashes $sourceHashes) {
        continue
    }
    $parent = Split-Path -Path $dest -Parent
    New-Item -ItemType Directory -Path $parent -Force | Out-Null

    $backupPath = $null
    if (Test-Path -LiteralPath $dest) {
        $backupPath = "$dest.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
        Move-Item -LiteralPath $dest -Destination $backupPath -ErrorAction Stop
        Write-Host "Backed up previous skill to: $backupPath"
    }

    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Copy-Item -Path (Join-Path $SourceSkillDir '*') -Destination $dest -Recurse -Force -ErrorAction Stop

    if (-not (Test-SkillMatchesSource -TargetDir $dest -SourceHashes $sourceHashes)) {
        throw "SHA-256 verification failed after copying skill to $dest"
    }
    Write-Host "Installed and verified SHA-256 hashes at: $dest"
    if ($backupPath) {
        Write-Host "Rollback command: Remove-Item -LiteralPath '$dest' -Recurse -Force; Move-Item -LiteralPath '$backupPath' -Destination '$dest'"
    }
}

# --- Optional Lean / Mathlib verification setup ---
if ($WithLean) {
    if (-not $elanExe) {
        $installer = Join-Path ([System.IO.Path]::GetTempPath()) 'elan-init.ps1'
        Invoke-WebRequest -Uri 'https://elan.lean-lang.org/elan-init.ps1' -OutFile $installer -ErrorAction Stop
        & $installer -NoPrompt $true -DefaultToolchain none
        if ($LASTEXITCODE -ne 0) { throw "elan-init.ps1 failed with exit code $LASTEXITCODE" }
        Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
        $elanBin = Join-Path $HOME '.elan\bin'
        if ($env:PATH -notlike "*$elanBin*") {
            $env:PATH = "$elanBin;$env:PATH"
        }
        $elanExe = Find-ExistingTool -Name 'elan'
    }

    if (-not $toolchainInstalled) {
        & $elanExe toolchain install $pinnedToolchain
        if ($LASTEXITCODE -ne 0) { throw "elan toolchain install $pinnedToolchain failed (exit $LASTEXITCODE)" }
    }

    $lakeCommand = Get-Command -Name 'lake' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($lakeCommand) {
        $lakeExe = $lakeCommand.Source
    } else {
        $tcDirName = $pinnedToolchain.Replace('/', '--').Replace(':', '---')
        $fallbackLake = Join-Path $HOME ".elan\toolchains\$tcDirName\bin\lake.exe"
        if (-not (Test-Path -LiteralPath $fallbackLake -PathType Leaf)) {
            $fallbackLake = Find-ExistingTool -Name 'lake'
        }
        if (-not $fallbackLake) {
            throw 'Could not resolve lake executable after toolchain installation.'
        }
        $lakeExe = $fallbackLake
        Write-Warning "lake is not yet on this shell PATH; using '$lakeExe'. Open a new terminal so updated PATH takes effect."
    }

    Push-Location -LiteralPath $PilotDir
    try {
        if (-not $mathlibPresent) {
            & $lakeExe exe cache get
            if ($LASTEXITCODE -ne 0) { throw "lake exe cache get failed (exit $LASTEXITCODE)" }
        }
        & $lakeExe env lean Smoke.lean
        if ($LASTEXITCODE -ne 0) { throw "Smoke.lean failed with exit code $LASTEXITCODE" }
        Write-Host 'Smoke.lean passed (exit 0).'
    } finally {
        Pop-Location
    }
}

Write-Host 'Setup completed successfully.'
