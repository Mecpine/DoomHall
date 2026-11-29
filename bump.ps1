# Raises the Aurora update version of every content file you changed,
# so Aurora Builder downloads the new version on "check for updates".
#
# Run it before you commit and push (double-click bump.cmd, or run .\bump.ps1).
# It compares your files with what is on GitHub (origin/main):
#   - a changed file gets a version one step above the GitHub version (1.0 -> 1.1)
#   - a new file in the DoomHall folder is added to DoomHall.index
#   - DoomHall.index gets a new version whenever its file list changes
# Running it twice is safe: a file already above the GitHub version is left alone.

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$index   = 'DoomHall.index'
$folder  = 'DoomHall'
$baseUrl = 'https://raw.githubusercontent.com/Mecpine/DoomHall/main/DoomHall/'
$utf8    = New-Object System.Text.UTF8Encoding($false)
$updateRx = '<update\s+version="([^"]+)"'

function Read-Text($path)  { [IO.File]::ReadAllText((Join-Path $PSScriptRoot $path), $utf8) }
function Save-Text($path, $text) { [IO.File]::WriteAllText((Join-Path $PSScriptRoot $path), $text, $utf8) }

function Get-UpdateVersion($text) {
    $m = [regex]::Match($text, $updateRx)
    if ($m.Success) { return $m.Groups[1].Value }
    return $null
}

# Runs git, hiding its warnings (Windows PowerShell treats them as errors otherwise)
function Invoke-Git {
    $ErrorActionPreference = 'Continue'
    $out = & git @args 2>$null
    $global:LASTEXITCODE = $LASTEXITCODE
    return $out
}

function Get-RemoteText($path) {
    $out = Invoke-Git show "origin/main:$path"
    if ($LASTEXITCODE -ne 0) { return $null }
    return ($out -join "`n")
}

# 1.0 -> 1.1, 0.1.2 -> 0.1.3
function Step-Version($v) {
    $parts = $v.Split('.')
    $parts[-1] = [string]([int]$parts[-1] + 1)
    return ($parts -join '.')
}

function ConvertTo-Version($v) { if ($v -notmatch '\.') { $v = "$v.0" }; return [version]$v }
function Test-Newer($a, $b) { return (ConvertTo-Version $a) -gt (ConvertTo-Version $b) }

# Sets the version in $path to one step above $remoteVersion, unless it is already higher.
function Update-FileVersion($path, $remoteVersion) {
    $text = Read-Text $path
    $local = Get-UpdateVersion $text
    if (-not $local) {
        Write-Host "  WARNING  $path has no <update version=...> line, Aurora cannot update it." -ForegroundColor Yellow
        return
    }
    if ($remoteVersion -and (Test-Newer $local $remoteVersion)) {
        Write-Host "  ok       $path is already $local (GitHub has $remoteVersion)"
        return
    }
    if (-not $remoteVersion) {
        Write-Host "  ok       $path is new, keeping version $local"
        return
    }
    $new = Step-Version $remoteVersion
    $regex = New-Object System.Text.RegularExpressions.Regex($updateRx)
    $text = $regex.Replace($text, "<update version=""$new""", 1)
    Save-Text $path $text
    Write-Host "  bumped   $path  $remoteVersion -> $new" -ForegroundColor Green
}

Write-Host "Checking GitHub for the latest versions..."
Invoke-Git fetch origin --quiet | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not reach GitHub (git fetch failed)." }

# Changed tracked files (committed or not) plus brand-new files
$changed = @(Invoke-Git diff --name-only origin/main -- $folder) +
           @(Invoke-Git ls-files --others --exclude-standard -- $folder) |
           Where-Object { $_ -like '*.xml' } | Sort-Object -Unique

if (-not $changed) { Write-Host "No content files changed since GitHub. Nothing to do." }

foreach ($path in $changed) {
    if (-not (Test-Path -LiteralPath $path)) { continue }   # deleted file
    $remote = Get-RemoteText $path
    $remoteVersion = if ($remote) { Get-UpdateVersion $remote } else { $null }
    Update-FileVersion $path $remoteVersion

    # Warn when the file name in the update line doesn't match the real file name
    $m = [regex]::Match((Read-Text $path), '<update[^>]*>\s*<file\s+name="([^"]+)"')
    $realName = Split-Path $path -Leaf
    if ($m.Success -and $m.Groups[1].Value -ne $realName) {
        Write-Host "  WARNING  $path says name=""$($m.Groups[1].Value)"" in its update line, should be ""$realName""." -ForegroundColor Yellow
    }
}

# Add any content file missing from the index
$indexText = Read-Text $index
$nl = if ($indexText -match "`r`n") { "`r`n" } else { "`n" }
foreach ($file in Get-ChildItem -LiteralPath $folder -Filter *.xml) {
    $url = $baseUrl + $file.Name
    if ($indexText -notmatch [regex]::Escape("url=""$url""")) {
        $entry = "    <file name=""$($file.Name)"" url=""$url"" />$nl"
        $pos = $indexText.LastIndexOf('</files>')
        $lineStart = $indexText.LastIndexOf("`n", $pos) + 1
        $indexText = $indexText.Insert($lineStart, $entry)
        Write-Host "  added    $($file.Name) to $index" -ForegroundColor Green
    }
}
Save-Text $index $indexText

# Bump the index if its content differs from GitHub
Invoke-Git diff --quiet origin/main -- $index | Out-Null
if ($LASTEXITCODE -ne 0) {
    $remoteIndex = Get-RemoteText $index
    Update-FileVersion $index (Get-UpdateVersion $remoteIndex)
}

Write-Host ""
Write-Host "Done. Now commit and push (e.g. in GitHub Desktop)."
