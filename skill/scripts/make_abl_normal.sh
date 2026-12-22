#!/usr/bin/env bash
# make_abl_normal.sh — 从本机 stock abl_a.img 生成并校验 ABL_normal-310.efi (OPD2515 16.0.8.310)
#
# 用法:
#   bash make_abl_normal.sh <stock_abl.img> <extractfv.exe> <old_patch_abl.exe> <out.efi>
#
# 示例:
#   bash make_abl_normal.sh \
#     D:/ColorOSData/backup/live-310/abl_a.img \
#     D:/ColorOSData/turtle_toolkit/bin/extractfv.exe \
#     D:/ColorOSData/materials/root-work/gbl-source/submodules/patcher/build/patch_abl.exe \
#     D:/ColorOSData/gbl/ABL_normal-310.efi
#
# 说明:
#   - extractfv.exe 来自 SuperTurtleDev/gbl_root_canoe release toolkit_windows.zip 的 bin/extractfv.exe
#   - old_patch_abl.exe 来自 ByteJuno/OPPO-Pad-Mini-Root-Research release research-2026-10-22-r1 的
#     root-work/gbl-source/submodules/patcher/build/patch_abl.exe（96,414 B，支持 normal 参数）
#   - 新版 toolkit 自带的 patch_abl.exe（270,706 B，2 参数）对 310 的 LinuxLoader 不适用
#   - 成功标准: 输出 770,048 字节, sha256 = ee8e89b0955e0d7958882c7e0ffdfe9bf39a8d49dd42d7613beece835d359d0c
set -euo pipefail

if [ "$#" -ne 4 ]; then
  echo "usage: $0 <stock_abl.img> <extractfv.exe> <old_patch_abl.exe> <out.efi>" >&2
  exit 2
fi

STOCK_ABL="$1"
EXTRACTFV="$2"
PATCHER="$3"
OUT="$4"

for f in "$STOCK_ABL" "$EXTRACTFV" "$PATCHER"; do
  [ -f "$f" ] || { echo "[!] missing file: $f" >&2; exit 1; }
done

EXPECT_SIZE=770048
EXPECT_SHA256=ee8e89b0955e0d7958882c7e0ffdfe9bf39a8d49dd42d7613beece835d359d0c

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp "$STOCK_ABL" "$WORK/abl.img"
OUT_ABS="$(cd "$(dirname "$OUT")" 2>/dev/null && pwd || (mkdir -p "$(dirname "$OUT")" && cd "$(dirname "$OUT")" && pwd))/$(basename "$OUT")"
mkdir -p "$(dirname "$OUT_ABS")"

echo "[*] extractfv: $STOCK_ABL"
( cd "$WORK" && "$EXTRACTFV" "abl.img" )
LL="$WORK/extracted/LinuxLoader.efi"
[ -f "$LL" ] || { echo "[!] extractfv did not produce extracted/LinuxLoader.efi" >&2; exit 1; }
echo "[*] LinuxLoader.efi size = $(stat -c %s "$LL" 2>/dev/null || wc -c < "$LL")"

echo "[*] patch_abl normal -> $OUT_ABS"
"$PATCHER" "$LL" "$OUT_ABS" normal

SIZE="$(stat -c %s "$OUT_ABS" 2>/dev/null || wc -c < "$OUT_ABS")"
SHA="$(sha256sum "$OUT_ABS" | awk '{print $1}')"
echo "[*] output size = $SIZE"
echo "[*] output sha256 = $SHA"

if [ "$SIZE" != "$EXPECT_SIZE" ] || [ "$SHA" != "$EXPECT_SHA256" ]; then
  echo "[!] MISMATCH vs 16.0.8.310 ABL_normal baseline (size $EXPECT_SIZE, sha $EXPECT_SHA256)" >&2
  echo "[!] If this is a 500 device, expected size 774144 / sha 6fa5baed02ca05743491afe32e30470f1ec1afb0cca94fe1cd6dbd560242e503" >&2
  exit 1
fi
echo "[+] OK: ABL_normal-310.efi generated and verified."
