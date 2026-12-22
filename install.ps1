# One-click installer for the oppo-pad-mini-unlock agent skill (Windows, PS 5.1+ / PS 7).
# Usage: irm https://raw.githubusercontent.com/choksta/oppo-pad-mini-unlock-skill/main/install.ps1 | iex
# ASCII-only on purpose: Windows PowerShell 5.1 reads BOM-less .ps1 files as ANSI, and
# raw.githubusercontent.com strips BOM, so non-ASCII literals here would break on some setups.
#
# Optional environment variables:
#   $env:SKILL_TAG   Release tag to install (default: latest)
#   $env:SKILLS_DIR  Parent directory for skills (default: %USERPROFILE%\.workbuddy\skills)
#   $env:GH_MIRROR   Mirror prefix used when direct download fails (default: https://gh-proxy.com/; empty string disables)

$ErrorActionPreference = "Stop"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

$name = "oppo-pad-mini-unlock"
$repo = "choksta/oppo-pad-mini-unlock-skill"
$tag = if ($env:SKILL_TAG) { $env:SKILL_TAG } else { "latest" }
$skillsDir = if ($env:SKILLS_DIR) { $env:SKILLS_DIR } else { Join-Path $env:USERPROFILE ".workbuddy\skills" }
$mirror = if ($null -ne $env:GH_MIRROR) { $env:GH_MIRROR } else { "https://gh-proxy.com/" }

if ($tag -eq "latest") {
  $url = "https://github.com/$repo/releases/latest/download/$name.zip"
} else {
  $url = "https://github.com/$repo/releases/download/$tag/$name.zip"
}

$tmp = Join-Path $env:TEMP ("opm-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
$zip = Join-Path $tmp "$name.zip"

function Get-Pkg([string]$u) {
  try {
    Invoke-WebRequest -Uri $u -OutFile $zip -UseBasicParsing -TimeoutSec 60
  } catch {
    (New-Object System.Net.WebClient).DownloadFile($u, $zip)
  }
}

Write-Host "[*] Downloading $url"
try {
  Get-Pkg $url
} catch {
  if ($mirror) {
    Write-Host "[*] Direct download failed, retrying via mirror $mirror$url"
    Get-Pkg ($mirror + $url)
  } else {
    throw
  }
}

$out = Join-Path $tmp "out"
Expand-Archive -Path $zip -DestinationPath $out -Force
$src = Join-Path $out $name
if (-not (Test-Path (Join-Path $src "SKILL.md"))) {
  throw "Unexpected archive layout: $name\SKILL.md not found"
}

New-Item -ItemType Directory -Path $skillsDir -Force | Out-Null
$dest = Join-Path $skillsDir $name
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $src $dest
Remove-Item -Recurse -Force $tmp

Write-Host "[+] Installed to: $dest"
Get-ChildItem -Recurse -File $dest | ForEach-Object { Write-Host ("    " + $_.FullName.Substring($dest.Length + 1)) }
Write-Host "[+] Done. Start a new agent session and ask it to use the 'oppo-pad-mini-unlock' skill."
Write-Host "    Note: OPPO Pad Mini (OPD2515) only. The flow wipes the tablet twice - read SKILL.md first."
