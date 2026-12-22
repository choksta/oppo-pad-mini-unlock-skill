#!/usr/bin/env bash
# 一键安装 oppo-pad-mini-unlock 技能（macOS / Linux / Windows Git Bash）
# 用法：curl -fsSL https://raw.githubusercontent.com/choksta/oppo-pad-mini-unlock-skill/main/install.sh | bash
# 可选环境变量：
#   SKILL_TAG=latest        指定 Release tag（默认 latest）
#   SKILLS_DIR=~/.workbuddy/skills   安装父目录（默认 WorkBuddy 用户级技能目录）
#   GH_MIRROR=https://gh-proxy.com/  直连失败时使用的镜像前缀（设为空可禁用）
set -euo pipefail

NAME="oppo-pad-mini-unlock"
REPO="choksta/oppo-pad-mini-unlock-skill"
TAG="${SKILL_TAG:-latest}"
TARGET_ROOT="${SKILLS_DIR:-$HOME/.workbuddy/skills}"
MIRROR="${GH_MIRROR-https://gh-proxy.com/}"

if [ "$TAG" = "latest" ]; then
  URL="https://github.com/$REPO/releases/latest/download/$NAME.zip"
else
  URL="https://github.com/$REPO/releases/download/$TAG/$NAME.zip"
fi

TMP="$(mktemp -d 2>/dev/null || mktemp -d -t opm)"
trap 'rm -rf "$TMP"' EXIT
ZIP="$TMP/$NAME.zip"

fetch() {
  if command -v curl >/dev/null 2>&1; then
    curl -fL --retry 3 --connect-timeout 20 -o "$ZIP" "$1"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$ZIP" "$1"
  else
    echo "[x] 需要 curl 或 wget" >&2; return 1
  fi
}

echo "[*] 下载 $URL"
if ! fetch "$URL"; then
  if [ -n "$MIRROR" ]; then
    echo "[*] 直连失败，改用镜像 ${MIRROR}${URL}"
    fetch "${MIRROR}${URL}"
  else
    echo "[x] 下载失败，请检查网络后重试" >&2; exit 1
  fi
fi

if command -v unzip >/dev/null 2>&1; then
  unzip -q -o "$ZIP" -d "$TMP/out"
else
  python -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$ZIP" "$TMP/out"
fi

SRC="$TMP/out/$NAME"
if [ ! -f "$SRC/SKILL.md" ]; then
  echo "[x] 压缩包结构异常：未找到 $NAME/SKILL.md" >&2; exit 1
fi

mkdir -p "$TARGET_ROOT"
rm -rf "${TARGET_ROOT:?}/$NAME"
cp -r "$SRC" "$TARGET_ROOT/$NAME"

echo "[+] 已安装到: $TARGET_ROOT/$NAME"
find "$TARGET_ROOT/$NAME" -type f | sed "s|$TARGET_ROOT/$NAME/|    |"
echo "[+] 完成。打开 Agent 客户端新开会话，说「用 oppo-pad-mini-unlock 技能...」即可。"
echo "    注意：仅适用于 OPPO Pad Mini (OPD2515)，流程会清空数据两次，先看 SKILL.md 的红线与风险。"
