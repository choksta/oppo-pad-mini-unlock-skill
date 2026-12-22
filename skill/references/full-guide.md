# OPD2515 解锁与 Root 全流程命令参考

> 实机基准：OPD2515，ColorOS `17.0.1.201(CN01)`（内核 `6.12.69-android16-6-g5fd39602326e-ab16372235-4k`，槽位 `_b`）→ `16.0.8.310(CN01)`（内核 `6.12.58-android16-6-g7704a1ae279b-ab15213644-4k`，槽位 `_a`）。2026-12-22 签收。
> 上级教程：<https://github.com/GuangYiDing/OPPO-Pad-Mini-macOS-Release>（`docs/UNLOCK_AND_ROOT_GUIDE.md`、`docs/FIRST_TIME_INSTALL.md`）。
> 机器上：Windows + Git Bash；`MSYS_NO_PATHCONV=1` 用于含 `/data/...` 或 `D:/` 的 adb 参数。路径以 `D:/ColorOSData` 为例。

## 0. 版本与基线

| 项 | 值 |
|---|---|
| 机型 | OPD2515 / OP6548L1（SM8845P，骁龙 8 Gen 5） |
| 出厂系统 | ColorOS 16.1（如 `16.0.10.490/500`） |
| 降级目标 | `OPD2515_16.0.8.310(CN01)`，Android 16，安全补丁 2026-06-01，内核 `6.12.58-android16-6-g7704a1ae279b-ab15213644-4k`，OTA 版本 `OPD2515_11.A.32_0320_202606152300` |
| 整包 | 文件名 `17382ffdf41a49d1a24518cc5a27f2ed.zip`，9,288,049,464 bytes，MD5 `2b47024d72064fad93fd5a2886a3b458`，带 wipe=1 |
| ARB | `17.0.1.201` 实机经 OPLUSBox 检测 **ARB=0**；`17.0.2.300` 未确认，勿先升级 |
| 常见路径 | 设备端 `/data/local/tmp`、`/sdcard`、`/mnt/vendor/persist/efisp/`；PC 端 `D:/ColorOSData/` |

## 1. 材料下载来源（全部开源/官方，下载后必核对 SHA-256）

| 材料 | 来源 URL | 大小 | SHA-256 |
|---|---|---|---|
| 16.0.8.310 官方整包 | `https://downgradefs.coloros.com/downgrade/26/08/05/17382ffdf41a49d1a24518cc5a27f2ed.zip`（需 UA `ColorOSAssist/1.4.42 (Windows)` 或空 UA） | 9,288,049,464 | MD5 `2b47024d72064fad93fd5a2886a3b458` |
| ByteJuno 研究材料包 | GitHub `ByteJuno/OPPO-Pad-Mini-Root-Research` Release `research-2026-10-22-r1` → `OPD2515-research-materials-20261022.zip` | 97,980,526 | `6683f799c89f91f63bb485fb0656a1919a63e20eb5ce29c8d7e0d72b5d0bb83b` |
| Oplus-Multi-Root | **优先** 本仓库 `apks-v1` 镜像 `https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/download/apks-v1/Oplus.Root_2.57-multi.apk`；上游 `touchscale/Oplus-Multi-Root` Release `v2.57-multi` → `Oplus.Root_2.57-multi.apk` | 9,767,033 | `6f69d525d90d3f2e4166649329543417318b14c3cde900e32252447c585783fe` |
| KernelSU v3.3.2 | **优先** 本仓库 `apks-v1` 镜像 `https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/download/apks-v1/KernelSU_v3.3.2_32767-release.apk`；上游 `tiann/KernelSU` Release `v3.3.2` → `KernelSU_v3.3.2_32767-release.apk` | 14,877,611 | `6ec8cf9be90b88328e9298702b43be42c1d12f8843c34dddf8de6bee38115790` |
| OPLUSBox 2.6.7 | **未镜像**（上游无开源许可）`daxiaamu/OPlusBox` Release `v2.6.7` → `OPLUSBox-2.6.7.apk` | 9,768,628 | `da7ba1db3f94f0cceb3a9bc5b449a7d9ec2418289ffc7f024b4c88076c289183` |
| Shizuku 13.6.0 | **优先** 本仓库 `apks-v1` 镜像 `https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/download/apks-v1/shizuku-v13.6.0.r1086.2650830c-release.apk`；上游 `RikkaApps/Shizuku` Release `v13.6.0` → `shizuku-v13.6.0.r1086.2650830c-release.apk` | 2,571,773 | `6e273ab0e991c4e79bc8b1bbb9b9dd739ccac1a8712a541a214078886b7b790f`（上游 API 无 digest，实测值；以字节数交叉核对） |
| Superturtle toolkit | `SuperTurtleDev/gbl_root_canoe` Release `6.2.216` → `toolkit_windows.zip`（含 `bin/extractfv.exe`、`bin/patch_abl.exe`、BDS/tools） | 410,025 | `418804bb7cde397a5d4bd96d5e407b112262477d7f2197eb7051c011a3b5c034` |

> 实机网络下 GitHub Release (`objects.githubusercontent.com`) 常被 reset：用镜像前缀 `https://gh-proxy.com/https://github.com/...` 下载，**并核对上表 GitHub API 给出的 digest**。
> 本仓库 Release `apks-v1` 已镜像 4 个未修改的开源 APK（Shizuku / Oplus.Root / KernelSU 3.3.2 / KernelSU 3.3.0），校验值见 `THIRD_PARTY_APKS.md`；OPLUSBox 因上游未声明开源许可不镜像，仍按上表上游链接下载并核对 digest。

ByteJuno 材料包解压后（`unzip research-materials.zip -d materials/`）关键条目：

| 目标产物名 | 包内路径 | 大小 | SHA-256 |
|---|---|---|---|
| `preload_310.so` / `preload.so` | `root-work/preload-release/preload.so` | 89,840 | `8d7c1957b1485f351238cbb1b55afc5953e5d2285f523a85357966a78ae09fb6` |
| `abl-original-signed.img` | `root-work/coolapk-original/oppo_pad_mini_root_file/abl_a.img` | 1,048,576 | `0210487cbc59bdcdb03bb2ee61d9d80fffad8f2ccf35bc7d28d7d9569ad59802` |
| `BDS.efi` | `root-work/gbl/deploy-original-20261012_144259/payload/BDS.efi` | 290,816 | `d485e2de52ef7827fd6c5f6b1c56357da422f9a43f86e10b46a945bd17a4e49c` |
| `ABL_normal.efi`（500 版） | `root-work/gbl/compatibility-20261012_122445/current_b/ABL_normal.efi` | 774,144 | `6fa5baed02ca05743491afe32e30470f1ec1afb0cca94fe1cd6dbd560242e503` |
| `BOOTENTRIES` | `root-work/ota-diagnostics/pre17-live-20261014_101632/efi-readonly-backup/BOOTENTRIES` | 56 | `055b05099826d062e6bec3cfe0e8f1511d910ea407e35666516d51db7a27db70` |
| `tools/BLTools.efi` | `root-work/gbl/deploy-original-20261012_144259/payload/efisp/tools/BLTools.efi` | 28,672 | `daddd2bebcab33eb8ad53868b3cde0f75e2023fa3af175125ee8eb63a53178fa` |
| `tools/RebootTools.efi` | 同上目录 | 32,768 | `983f549a62b52c705f1b0e01eaaeb72c05d96184fd4c200ac3547d003244431a` |
| `tools/ArbTools.efi` | 同上目录 | 28,672 | `04465d99fc80626ce4b3cc218077129dcef770cf441cc141ed523da41b5334b1` |
| `tools/ENTRIES` | 同上目录 | 93 | `0fea2a1630cef51000e9a5523f3bb859e7f062b63e51a0033077b89bb37872f3` |
| `KernelSU-v3.3.0.apk` | `root-work/tools/KernelSU-v3.3.0.apk`（同文件亦有本仓库 `apks-v1` 镜像 `KernelSU_v3.3.0_32601-release.apk`） | 10,777,987 | `c197060ecb89702e7d54a4c95e29cf5e8d97369bbbb436979ab7fd6bcde7b077` |
| `ksuinit-aarch64` | `root-work/tools/ksuinit-aarch64` | 607,360 | `b49fff3252cdcd14bf80472becbd96c4f17028a632b364e8d455d335b94f1345` |
| `lkm-aarch64-android16-6.12_kernelsu.ko` | `root-work/tools/lkm-aarch64-android16-6.12_kernelsu.ko` | 386,624 | `877286f81d500c4ec546c96e9718c186b7379573c97ba5d5a35dd9a91465d076` |
| `ksud`（Windows） | `root-work/tools/ksud-x86_64-pc-windows-gnu.exe` | 6,635,087 | 随 3.3.0 发布 |
| `ABL_normal-310.efi`（**现场生成**） | 由本机 `abl_a.img` 经 extractfv + patch_abl normal 生成 | 770,048 | `ee8e89b0955e0d7958882c7e0ffdfe9bf39a8d49dd42d7613beece835d359d0c` |

## 2. 阶段 1 命令（降级）

```bash
# 工作目录
mkdir -p D:/ColorOSData/{apks,backup/live-310,gbl,ksu-output}

# 1) 整包下载（UA 关键；-C - 支持断点续传）
curl -sS -L -C - -A "ColorOSAssist/1.4.42 (Windows)" \
  -o D:/ColorOSData/OPD2515_16.0.8.310_downgrade.zip \
  "https://downgradefs.coloros.com/downgrade/26/08/05/17382ffdf41a49d1a24518cc5a27f2ed.zip"
md5sum D:/ColorOSData/OPD2515_16.0.8.310_downgrade.zip   # 2b47024d72064fad93fd5a2886a3b458

# 2) 推送到平板（约 5 分钟，31MB/s）
MSYS_NO_PATHCONV=1 adb push "D:/ColorOSData/OPD2515_16.0.8.310_downgrade.zip" "/sdcard/OPD2515_16.0.8.310_downgrade.zip"

# 3) 下载 4 个 APK 并核对 sha256（见 §1 表），安装
#    3 个开源 APK 优先走本仓库 Release apks-v1 镜像；OPLUSBox 未镜像，走上游
mkdir -p D:/ColorOSData/apks && cd D:/ColorOSData/apks
M="https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/download/apks-v1"
curl -sS -L -O "$M/shizuku-v13.6.0.r1086.2650830c-release.apk"
curl -sS -L -O "$M/Oplus.Root_2.57-multi.apk"
curl -sS -L -O "$M/KernelSU_v3.3.2_32767-release.apk"
# 上游被 reset 时在整条 URL 前加 https://gh-proxy.com/
curl -sS -L -o OPLUSBox-2.6.7.apk "https://github.com/daxiaamu/OPlusBox/releases/download/v2.6.7/OPLUSBox-2.6.7.apk"
sha256sum *.apk   # 对照 §1 表：shizuku 6e273ab0… / oplusroot 6f69d525… / ksu332 6ec8cf9b… / oplusbox da7ba1db…
for f in *.apk; do
  MSYS_NO_PATHCONV=1 adb install -r -g "D:/ColorOSData/apks/$f"
done
# 注：adb install 期间平板可能弹出「安全验证」滑块（com.oplus.appdetail InstallGuideActivity），
# 需截屏定位滑块拖动通过（图 1080 宽 × 2.333 = 2520 实际坐标），
# 或 `adb shell input swipe <x1> <y> <x2> <y> 800`。
```

平板 UI 操作（坐标按 uiautomator dump / 1080 宽缩略图 ×2.333 换算）：

1. 确认 Shizuku 运行：`adb shell "ps -A | grep shizuku_server"`（可用 Shizuku App 内「通过无线调试启动」或 adb）。
2. 打开 Oplus Root（`com.littlecodesauce.oplusroot/.MainActivity`）→ 点「请求授权」→ 在 Shizuku 弹窗允许 → 状态变「就绪 / Shizuku 已授权 / KernelSU 已安装」→「提权」页下滚 → 选 `CVE-2026-99491 … g5fd 标定 profile`（实机内核 `g5fd39602326e`）→ 点「**一键提权**」→ `adb shell su -c id` 应返回 `uid=0`。
3. 打开 OPLUSBox（`com.daxiaamu.oplusbox/.MainActivity`）→ 点 ROOT 授权（KernelSU 弹窗放行）→ 信息页确认「ROOT 授权：已获取」「ARB: 0」「当前系统槽位 B」。
4. 底部「功能」→ 向下滚动到「系统工具」→ 点「**增强型本地安装**」→ 屏幕短暂「正在准备增强型本地安装…」→ 自动跳到系统更新页，显示 `OPD2515_16.0.8.310 | 8.65 GB` 并自动开始安装（按钮显示 `正在安装 x%`）。
5. 监控进度：

```bash
MSYS_NO_PATHCONV=1 adb logcat -d -s update_engine | tail -3
# 期望: Completed 5891/5891 operations (100%), 9288042119/9288042119 bytes downloaded (100%)
```
约 10 分钟后到 100%，设备自动重启（adb 变为无设备/unauthorized），wipe 后需重新走开机向导、开启 USB 调试并授权。
6. 验收：

```bash
adb shell "getprop ro.build.display.id; getprop ro.boot.slot_suffix; uname -r; getprop ro.build.version.ota; getprop ro.boot.verifiedbootstate; getprop ro.boot.flash.locked"
# OPD2515_16.0.8.310(CN01) / _a / 6.12.58-android16-6-g7704a1ae279b-ab15213644-4k / OPD2515_11.A.32_0320_202606152300 / green / 1
```

## 3. 阶段 2 命令（临时 Root，CVE-2026-43499）

```bash
MSYS_NO_PATHCONV=1 adb push D:/ColorOSData/materials/root-work/preload-release/preload.so /data/local/tmp/preload.so
MSYS_NO_PATHCONV=1 adb shell "sha256sum /data/local/tmp/preload.so"   # 8d7c1957...

# 熄屏并锁屏
MSYS_NO_PATHCONV=1 adb shell input keyevent 26
sleep 3
adb shell "dumpsys power | grep -E 'mWakefulness=' | head -1; dumpsys window | grep -E 'mDreamingLockscreen' | head -1"
# 期望: mWakefulness=Asleep / mDreamingLockscreen=true

# 触发（与后续命令串在一条 adb shell 里，避免设备突然重启丢窗口）
MSYS_NO_PATHCONV=1 adb shell "LD_PRELOAD=/data/local/tmp/preload.so /system/bin/true >/dev/null 2>&1; sleep 1; /data/local/tmp/su -c 'id'"
# 期望: uid=0(root) gid=0(root) groups=0(root) context=u:r:kernel:s0
```

## 4. 阶段 3 命令（备份 12 分区 + GBL 部署）

```bash
# 12 分区备份 + 设备端哈希（su 下）
MSYS_NO_PATHCONV=1 adb shell "LD_PRELOAD=/data/local/tmp/preload.so /system/bin/true >/dev/null 2>&1; sleep 1; /data/local/tmp/su -c 'id; mkdir -p /data/local/tmp/bk && for p in boot_a boot_b init_boot_a init_boot_b abl_a abl_b vbmeta_a vbmeta_b xbl_config_a xbl_config_b efisp persist; do dd if=/dev/block/by-name/\$p of=/data/local/tmp/bk/\$p.img bs=1M 2>/dev/null; done && sha256sum /data/local/tmp/bk/*.img'"

mkdir -p D:/ColorOSData/backup/live-310
MSYS_NO_PATHCONV=1 adb pull /data/local/tmp/bk/. "D:/ColorOSData/backup/live-310/"
cd D:/ColorOSData/backup/live-310 && sha256sum *.img   # 与设备端输出逐一比对
# 实机哈希（16.0.8.310/_a）：
#   abl_a db2f8b33…  abl_b bbb5e0da…  boot_a 20fd5e4b…  boot_b 7390c446…
#   efisp bbd05cf6…  init_boot_a 2fb84122…  init_boot_b c38986d2…
#   persist 96dac0bf…  vbmeta_a 9772e779…  vbmeta_b e309de2d…
#   xbl_config_a 9486cad4…  xbl_config_b ef59da39…
```

生成 `ABL_normal-310.efi`：

```bash
cd D:/ColorOSData
# extractfv 会解出 ./extracted/LinuxLoader.efi（770,048 B）
D:/ColorOSData/turtle_toolkit/bin/extractfv.exe D:/ColorOSData/backup/live-310/abl_a.img
D:/ColorOSData/materials/root-work/gbl-source/submodules/patcher/build/patch_abl.exe \
  D:/ColorOSData/turtle_toolkit/extracted/LinuxLoader.efi D:/ColorOSData/gbl/ABL_normal-310.efi normal
sha256sum D:/ColorOSData/gbl/ABL_normal-310.efi  # ee8e89b0955e0d7958882c7e0ffdfe9bf39a8d49dd42d7613beece835d359d0c
```
（或运行本技能 `scripts/make_abl_normal.sh`。）

部署 GBL（临时 root 仍存活时执行）：

```bash
# 推材料
MSYS_NO_PATHCONV=1 adb shell "mkdir -p /data/local/tmp/gbl/tools"
MSYS_NO_PATHCONV=1 adb push D:/ColorOSData/gbl/abl-original.img /data/local/tmp/gbl/abl-original.img
MSYS_NO_PATHCONV=1 adb push D:/ColorOSData/gbl/BDS.efi /data/local/tmp/gbl/BDS.efi
MSYS_NO_PATHCONV=1 adb push D:/ColorOSData/gbl/ABL_normal-310.efi /data/local/tmp/gbl/ABL_normal.efi
MSYS_NO_PATHCONV=1 adb push D:/ColorOSData/gbl/BOOTENTRIES /data/local/tmp/gbl/BOOTENTRIES
for t in ArbTools.efi BLTools.efi ENTRIES RebootTools.efi; do MSYS_NO_PATHCONV=1 adb push D:/ColorOSData/gbl/tools/$t /data/local/tmp/gbl/tools/$t; done
MSYS_NO_PATHCONV=1 adb shell "cd /data/local/tmp/gbl && sha256sum abl-original.img BDS.efi ABL_normal.efi BOOTENTRIES tools/*"

# 1) /mnt/vendor/persist/efisp/
MSYS_NO_PATHCONV=1 adb shell "/data/local/tmp/su -c 'mkdir -p /mnt/vendor/persist/efisp/tools && cp /data/local/tmp/gbl/ABL_normal.efi /mnt/vendor/persist/efisp/ABL_normal.efi && cp /data/local/tmp/gbl/BOOTENTRIES /mnt/vendor/persist/efisp/BOOTENTRIES && cp /data/local/tmp/gbl/tools/* /mnt/vendor/persist/efisp/tools/ && sync && cd /mnt/vendor/persist/efisp && sha256sum ABL_normal.efi BOOTENTRIES tools/*'"

# 2) BDS.efi → efisp 前 71 块；回读应 d485e2de…
MSYS_NO_PATHCONV=1 adb shell "/data/local/tmp/su -c 'dd if=/data/local/tmp/gbl/BDS.efi of=/dev/block/by-name/efisp bs=4096 count=71 conv=notrunc 2>/dev/null && sync && dd if=/dev/block/by-name/efisp bs=4096 count=71 2>/dev/null | sha256sum'"

# 3) 实测槽位 = _a，写旧签名 abl 到 abl_a；回读应 0210487c…
MSYS_NO_PATHCONV=1 adb shell "getprop ro.boot.slot_suffix"
MSYS_NO_PATHCONV=1 adb shell "/data/local/tmp/su -c 'dd if=/data/local/tmp/gbl/abl-original.img of=/dev/block/by-name/abl_a bs=4096 conv=notrunc 2>/dev/null && sync && dd if=/dev/block/by-name/abl_a bs=1M 2>/dev/null | sha256sum'"

# 4) 清场
MSYS_NO_PATHCONV=1 adb shell "/data/local/tmp/su -c 'rm -rf /data/local/tmp/gbl /data/local/tmp/bk && sync'"
```

## 5. 阶段 4（物理按键解锁）

1. 用户**按住音量上键** → `adb reboot` → 屏幕 `Entering Boot Menu` 后松手 → 3 秒进 GBL 菜单。
2. `Normal Boot` → 能正常回系统（验证 GBL）。
3. 再按住 Vol+ → `adb reboot` → `Android Tools` → `BL Tools` → `Unlock Device` → 电源键 → 二次确认电源键 → `Done. Reboot for the change to take effect.` → **长按电源键 8–10 秒强制重启** → 官方 Recovery 提示清除数据 → 清除数据 → 重启（如在 GBL 菜单选 `Normal Boot`）。
4. 走向导、开 USB 调试授权，验收：

```bash
adb shell "getprop ro.boot.verifiedbootstate; getprop ro.boot.vbmeta.device_state; getprop ro.boot.flash.locked; getprop ro.boot.slot_suffix; getprop ro.build.display.id"
# orange / unlocked / 0 / _a / OPD2515_16.0.8.310(CN01)
```

## 6. 阶段 5（KernelSU 3.3.0 LKM 永久 Root）

```bash
cd D:/ColorOSData
mkdir -p ksu-output
./materials/root-work/tools/ksud-x86_64-pc-windows-gnu.exe boot-patch \
  --boot ./backup/live-310/init_boot_a.img \
  --module ./materials/root-work/tools/lkm-aarch64-android16-6.12_kernelsu.ko \
  --init ./materials/root-work/tools/ksuinit-aarch64 \
  --kmi android16-6.12 --arch aarch64 \
  --out ./ksu-output --out-name kernelsu_patched-init_boot.img
ls -l ksu-output/kernelsu_patched-init_boot.img   # 8,388,608 bytes

adb reboot bootloader
fastboot devices
fastboot getvar product          # 必须 canoe
fastboot getvar current-slot     # a
fastboot flash init_boot_a "D:/ColorOSData/ksu-output/kernelsu_patched-init_boot.img"
fastboot reboot
```

开机后：`adb install -r D:/ColorOSData/materials/root-work/tools/KernelSU-v3.3.0.apk`（或本仓库 `apks-v1` 镜像的 `KernelSU_v3.3.0_32601-release.apk`，sha256 同为 `c197060e…`；**别装成 3.3.2**）→ KernelSU → 超级用户 → 右上角 ⋯ → 显示系统应用 ON → 搜索 `shell` → Shell (com.android.shell) → 超级用户开关 ON。

验收（普通重启前后各一次）：

```bash
adb shell "su -c 'id; getenforce; getprop ro.build.display.id; getprop ro.boot.slot_suffix; uname -r; /data/adb/ksud -V; grep ^kernelsu /proc/modules'"
# uid=0(root) … context=u:r:ksu:s0
# Enforcing
# OPD2515_16.0.8.310(CN01) / _a / 6.12.58-… / ksud 3.3.0 (uapi: 2)
# kernelsu 217088 0 - Live 0x0000000000000000 (O)
```

收尾：设置 → 系统更新 → 右上角设置，关闭自动下载与夜间自动安装。

## 7. 关键备份与产物（清理时别删）

- `backup/live-310/`：12 分区备份（约 343 MB）
- `gbl/`：`ABL_normal-310.efi`、`BDS.efi`、`abl-original.img`、`BOOTENTRIES`、`tools/`
- `ksu-output/kernelsu_patched-init_boot.img`
- `materials/root-work/tools/`、`preload-release/preload.so`、`gbl-source/`（patch_abl）
- `turtle_toolkit/`（extractfv.exe / patch_abl.exe 新版）

可删：9.29 GB 降级整包、`apks/`、截图与调试 JSON/XML、研究材料包中未用的大镜像（partitions、ColorOS17 分析、sources、patched）。
