# 一键安装 oppo-pad-mini-unlock 技能（Windows PowerShell 5.1+ / PowerShell 7）
# 用法：irm https://raw.githubusercontent.com/choksta/oppo-pad-mini-unlock-skill/main/install.ps1 | iex
# 可选环境变量：
#   $env:SKILL_TAG   指定 Release tag（默认 latest）
#   $env:SKILLS_DIR  安装父目录（默认 $env:USERPROFILE\.workbuddy\skills）
#   $env:GH_MIRROR   直连失败时的镜像前缀（默认 https://gh-proxy.com/；设为空字符串禁用）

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
    # Windows PowerShell 5.1 的 Invoke-WebRequest 默认不带进度条也会走 IE 引擎，退回 WebClient
    (New-Object System.Net.WebClient).DownloadFile($u, $zip)
  }
}

Write-Host "[*] 下载 $url"
try {
  Get-Pkg $url
} catch {
  if ($mirror) {
    Write-Host "[*] 直连失败，改用镜像 $mirror$url"
    Get-Pkg ($mirror + $url)
  } else {
    throw
  }
}

$out = Join-Path $tmp "out"
Expand-Archive -Path $zip -DestinationPath $out -Force
$src = Join-Path $out $name
if (-not (Test-Path (Join-Path $src "SKILL.md"))) {
  throw "压缩包结构异常：未找到 $name\SKILL.md"
}

New-Item -ItemType Directory -Path $skillsDir -Force | Out-Null
$dest = Join-Path $skillsDir $name
if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
Copy-Item -Recurse -Force $src $dest
Remove-Item -Recurse -Force $tmp

Write-Host "[+] 已安装到: $dest"
Get-ChildItem -Recurse -File $dest | ForEach-Object { Write-Host ("    " + $_.FullName.Substring($dest.Length + 1)) }
Write-Host "[+] 完成。打开 Agent 客户端新开会话，说「用 oppo-pad-mini-unlock 技能...」即可。"
Write-Host "    注意：仅适用于 OPPO Pad Mini (OPD2515)，流程会清空数据两次，先看 SKILL.md 的红线与风险。"
