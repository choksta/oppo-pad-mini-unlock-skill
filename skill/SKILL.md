---
name: oppo-pad-mini-unlock
description: OPPO Pad Mini（OPD2515 / OP6548L1）解锁 Bootloader 并刷入 KernelSU 永久 Root 的完整可复用流程：从 ColorOS 17 降级到 16.0.8.310 → 临时 Root + 12 分区备份 → 部署 GBL/SuperFb → 解锁 BL → KernelSU 3.3.0 LKM 永久 Root。当用户要解锁 OPPO Pad Mini、降级 ColorOS 17→16、部署 GBL、给 OPD2515 刷 KernelSU/root，或为后续刷 macOS/Linux 做准备时使用。只适用于 OPD2515，不适用于其他机型。
agent_created: true
---

# OPPO Pad Mini（OPD2515）解锁 + 永久 Root

在 Windows 宿主机（adb + fastboot + python + curl）上完成 OPD2515 从 ColorOS 17 到「Unlocked Bootloader + KernelSU 3.3.0 LKM 永久 Root」的全流程。仅适用于 **OPPO Pad Mini（OPD2515 / OP6548L1，SM8845P）**。步骤基于 2026-12-22 实机签收记录（`OPD2515_17.0.1.201(CN01)` → `OPD2515_16.0.8.310(CN01)`，槽位 `_a`）。

上级教程：`https://github.com/GuangYiDing/OPPO-Pad-Mini-macOS-Release`（`docs/UNLOCK_AND_ROOT_GUIDE.md`）。细节命令、全部 SHA-256 基准、实测坑位见本技能 `references/`。

## 红线（先读）

1. **绝不对 `boot_a/b`、`abl_*`、`xbl_*`、`efisp`、`persist` 执行 `fastboot erase/format` 或手改**；对 persist 只把 GBL 文件放到 `/mnt/vendor/persist/efisp/`。
2. **GBL 菜单只允许用 `Normal Boot` 与 `Android Tools → BL Tools → Unlock Device`**；严禁触碰 `Unlock Critical`、`Lock Device`、`Write DeviceInfo`、`ARB Tools`。
3. **槽位（`_a`/`_b`）每次实测**：`adb shell getprop ro.boot.slot_suffix`，所有写入按实测值替换 `<SLOT>`，不照抄教程。
4. **每一步写盘前核对 SHA-256 与字节数**，写后回读 `sha256sum` 必须与基准一致才继续。
5. 降级与解锁会**清空数据两次**（降级 wipe=1；解锁后 Recovery 清数据）——动手前与用户确认已备份（照片/微信/文档/2FA/验证器）。
6. 不做 EDL 9008 强刷 ColorOS 16 OFP（欧加未防 ARB，熔断风险）。

## 关键基线

| 项 | 值 |
|---|---|
| 目标系统 | `OPD2515_16.0.8.310(CN01)`（或 `16.0.10.500`），Android 16 |
| 目标内核 | `6.12.58-android16-6-g7704a1ae279b-ab15213644-4k` |
| OTA 版本号 | `OPD2515_11.A.32_0320_202606152300`（310） |
| 降级源（任选） | 17.0.1.201(CN01)（已验证 ARB=0）/ 17.0.0.104 等；17.0.2.300 的 ARB 未确认，别先升过去 |
| 存储要求 | 12+512 推荐；12+256 可用；8+256 实验性 |

## 阶段总览（每阶段过验收门再进下一阶段）

### 阶段 0：准备
- 宿主机：`adb`、`fastboot`（platform-tools）、`python3`、`curl`。
- 平板：USB 调试打开并授权，稳定数据线直连主板口，电量 >30%。
- 建工作目录（示例 `D:\ColorOSData`）：`apks/`、`backup/live-310/`、`gbl/`、`ksu-output/`。

### 阶段 1：降级到 16.0.8.310（官方通道已关，走社区绕法）

官方 `downgrade.coloros.com/downgrade/query-v3` 目前对 OPD2515 只返 `code 200` 无 data（无降级包）→ 直接走社区路线（来源：GuangYiDing 仓库 Discussion #38）：

1. 下载官方 16.0.8.310 整包：`https://downgradefs.coloros.com/downgrade/26/08/05/17382ffdf41a49d1a24518cc5a27f2ed.zip`（**必须用 UA `ColorOSAssist/1.4.42 (Windows)` 或空 UA，浏览器 UA 会 403**），校验 9,288,049,464 bytes + MD5 `2b47024d72064fad93fd5a2886a3b458`，推送到 `/sdcard/OPD2515_16.0.8.310_downgrade.zip`。
2. 装 4 个 APK（3 个优先取本技能仓库 Release `apks-v1` 镜像，GitHub 上游被 reset 时也能下；OPLUSBox 未镜像，只能走上游）：
   - 镜像直链前缀 `https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/download/apks-v1/<文件名>`（必要时在整条 URL 前加 `https://gh-proxy.com/`）：
     - `shizuku-v13.6.0.r1086.2650830c-release.apk` — 2,571,773 B，SHA-256 `6e273ab0e991c4e79bc8b1bbb9b9dd739ccac1a8712a541a214078886b7b790f`
     - `Oplus.Root_2.57-multi.apk` — 9,767,033 B，SHA-256 `6f69d525d90d3f2e4166649329543417318b14c3cde900e32252447c585783fe`
     - `KernelSU_v3.3.2_32767-release.apk` — 14,877,611 B，SHA-256 `6ec8cf9be90b88328e9298702b43be42c1d12f8843c34dddf8de6bee38115790`
   - **OPLUSBox 2.6.7**（未镜像，上游未声明开源许可）：`daxiaamu/OPlusBox` Release `v2.6.7` → `OPLUSBox-2.6.7.apk` — 9,768,628 B，SHA-256 `da7ba1db3f94f0cceb3a9bc5b449a7d9ec2418289ffc7f024b4c88076c289183`
   - 上游原始链接与完整 SHA-256 表见 `references/full-guide.md` §1；**下载后先 `sha256sum` 核对再装**。`adb install -r -g` 会被平板「安全验证」滑块拦截，需手动或模拟滑动通过。
3. 启动 Shizuku（adb 或无线调试，确认 `ps -A | grep shizuku_server`）→ Oplus Root 点「请求授权」→ 状态应显示「就绪 / Shizuku 已授权 / KernelSU 已安装」→ 提权页向下滚动点「一键提权」（选匹配内核的 profile；实机用的是 CVE-2026-99491，内核 `g5fd39602326e` 匹配）→ 成功后 `adb shell su -c id` 返回 `uid=0`。
4. OPLUSBox → 点 ROOT 授权（KernelSU 弹窗允许）→ 确认「ROOT 授权：已获取」「ARB: 0」→ 功能页下滚到「系统工具 → 增强型本地安装」→ 自动进入系统更新页显示 `OPD2515_16.0.8.310 | 8.65 GB` 并自动开始安装（进度写入非活动槽）→ 等 `update_engine` 100%（实机约 10 分钟）→ 自动重启并 wipe → 槽位切到 `_a`。
5. 重启后走开机向导 → 重新打开 USB 调试并接受授权 → **验收**：`ro.build.display.id == OPD2515_16.0.8.310(CN01)`、`ro.boot.slot_suffix == _a`、`uname -r == 6.12.58-…-ab15213644-4k`、`ro.build.version.ota == OPD2515_11.A.32_0320_202606152300`。（数据已清空，之前装的 App 全没了。）

### 阶段 2：临时 Root（只用于阶段 3 的备份与写盘）

- 材料：ByteJuno 研究材料包 Release `research-2026-10-22-r1` 的 `OPD2515-research-materials-20261022.zip`（sha256 `6683f799…`，见 `references/full-guide.md`），取 `root-work/preload-release/preload.so`（89,840 B，`8d7c1957…`）。
- `adb push preload.so /data/local/tmp/preload.so` → 校验 → **熄屏+锁屏**（`input keyevent 26`/`223`，确认 `mWakefulness=Asleep` 且 `mDreamingLockscreen=true`）→ `adb shell "LD_PRELOAD=/data/local/tmp/preload.so /system/bin/true"` → `adb shell "/data/local/tmp/su -c id"` 应返回 `uid=0(root) context=u:r:kernel:s0`。
- ⚠️ 触发后可能直接重启（实机试过两次这样）；重试即可。**成功后趁窗口把 trigger 与备份/写盘命令串在一条 `adb shell` 里**。触发后 `boot_id` 不一致：不要启动 App、不要 `adb install`、不要改设置；重启即恢复。

### 阶段 3：12 分区备份 + 部署 GBL

- 备份 12 个分区：`boot_a boot_b init_boot_a init_boot_b abl_a abl_b vbmeta_a vbmeta_b xbl_config_a xbl_config_b efisp persist` → `/data/local/tmp/bk/*.img` → `adb pull` 到 `backup/live-310/` → 本地 `sha256sum` 与设备端逐一核对。**这是唯一救砖依据。**
- 生成 `ABL_normal-310.efi`（310 专用，770,048 B，`ee8e89b0…`）：用 `extractfv.exe` 从**本机 `abl_a.img`**（`backup/live-310/abl_a.img`）提取 `LinuxLoader.efi`（770,048 B），再用 `patch_abl.exe <LinuxLoader.efi> <out.efi> normal` 打补丁。直接对 raw `abl.img` 跑 patcher 会失败并原样输出。脚本：`scripts/make_abl_normal.sh`。
- GBL 材料（SHA-256 见 `references/full-guide.md`）：`BDS.efi`（`d485e2de…`）、`BOOTENTRIES`（56 B，`055b0509…`）、`tools/{BLTools,RebootTools,ArbTools}.efi + ENTRIES`、`abl-original-signed.img`（1 MiB，`0210487c…`，材料包 `root-work/coolapk-original/oppo_pad_mini_root_file/abl_a.img`）。
- 部署（用临时 root 的 su）：
  1. 推 `/data/local/tmp/gbl/`（含 `abl-original.img`、`BDS.efi`、`ABL_normal.efi`、`BOOTENTRIES`、`tools/*`）并核对设备端 sha256；
  2. 拷 `ABL_normal.efi`、`BOOTENTRIES`、`tools/*` 到 `/mnt/vendor/persist/efisp/`（`ABL_normal-310.efi` 改名为 `ABL_normal.efi`）并回读哈希；
  3. `dd if=BDS.efi of=/dev/block/by-name/efisp bs=4096 count=71 conv=notrunc` → sync → 回读前 71 块应等于 `d485e2de…`；
  4. 实测槽位（实机 `_a`）→ `dd if=abl-original.img of=/dev/block/by-name/abl_a bs=4096 conv=notrunc` → sync → 回读 `dd if=abl_a bs=1M | sha256sum` 应等于 `0210487c…`；
  5. `rm -rf /data/local/tmp/gbl`。

### 阶段 4：进 GBL 菜单并解锁 BL（需用户按物理键）

1. 请用户**按住音量上键**，宿主机执行 `adb reboot`；屏幕出现 `Entering Boot Menu` 后松手等 3 秒。
2. 先选 `Normal Boot`（音量键移动、电源键确认）验证能正常回到 `16.0.8.310` 且槽位不变。
3. 再按住 Vol+ 重启 → `Android Tools` → `BL Tools` → `Unlock Device` → 电源键 → 二次确认再按电源键 → 屏幕出现 `Done. Reboot for the change to take effect.` → **长按电源键 8–10 秒强制重启** → 进入官方 Recovery 清数据（按提示：清除数据 → 确认 → 重启；若停在 GBL 菜单选 `Normal Boot`）。
4. 开机后走向导 → 重开 USB 调试并授权 → **验收**：`ro.boot.verifiedbootstate=orange`、`ro.boot.vbmeta.device_state=unlocked`、`ro.boot.flash.locked=0`、`ro.boot.slot_suffix=_a`。**没有 orange 就是没解锁成功，重来阶段 4。**

### 阶段 5：KernelSU 3.3.0 LKM 永久 Root

1. 材料包 `root-work/tools/`：`ksud-x86_64-pc-windows-gnu.exe`、`lkm-aarch64-android16-6.12_kernelsu.ko`（`877286f8…`）、`ksuinit-aarch64`（`b49fff32…`）、`KernelSU-v3.3.0.apk`（`c197060e…`；同文件也在本仓库 Release `apks-v1` 镜像：`KernelSU_v3.3.0_32601-release.apk`，10,777,987 B，`c197060e…`，材料包丢了时从这里取）。管理器/ksud/ksuinit/LKM 必须同版本 3.3.0（**别用 `apks-v1` 里的 3.3.2 APK 配 3.3.0 的 LKM**）。
2. 打补丁（输出必须是 8,388,608 B）：`ksud.exe boot-patch --boot backup/live-310/init_boot_a.img --module lkm-…ko --init ksuinit-aarch64 --kmi android16-6.12 --arch aarch64 --out ./ksu-output --out-name kernelsu_patched-init_boot.img`
3. 刷入：`adb reboot bootloader` → 直接落到 GBL Fastboot，`fastboot getvar product` 必须是 **`canoe`**、`getvar current-slot` 为 `a`；`fastboot flash init_boot_a <patched.img>` → `fastboot reboot`。
4. 开机后 `adb install -r KernelSU-v3.3.0.apk` → 打开 KernelSU（显示「工作中 / LKM」）→ 超级用户 → 右上角 ⋯ → 勾「显示系统应用」→ 搜索 `shell` → 点 Shell (`com.android.shell`) → 打开「超级用户」开关 → 确认变 ON。
5. **验收**：`adb shell "su -c 'id; getenforce; getprop ro.build.display.id; getprop ro.boot.slot_suffix; uname -r; /data/adb/ksud -V; grep ^kernelsu /proc/modules'"` → `uid=0(root) context=u:r:ksu:s0`、`Enforcing`、`ksud 3.3.0 (uapi: 2)`、`kernelsu 217088 … Live`。**普通重启一次再验一次**仍保持才算完成。
6. 提醒用户：设置 → 系统更新 → 右上角设置，关闭「自动下载」与「夜间自动安装」（否则 OTA 会覆写 `init_boot` 与 `abl`）。

## 常用防坑快查

- 降级包 CDN 403 → 用 UA `ColorOSAssist/1.4.42 (Windows)` 或空 UA。
- GitHub Release 下载被 reset / 卡住 → 三个开源 APK（Shizuku / Oplus.Root / KernelSU 3.3.2）改走本仓库 `apks-v1` 镜像：`https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/download/apks-v1/<文件名>`，不通再加 `https://gh-proxy.com/` 前缀；`apks-v1` 里同时有 `KernelSU_v3.3.0_32601-release.apk` 供阶段 5 用。
- `adb install` 被「安全验证」滑块挡住 → 拖动滑块（截屏算坐标）或用户手动过。
- VioletToolBox-Plus 4.1.0 降级助手：安装目录缺 `OTA_113.apk`；旧 APK 1.2.8 在 Android 17 上广播启动会 `ForegroundServiceStartNotAllowedException` 崩溃；启动官方 ColorOS 助手会自动下发 OTA_17 插件（APK 1.2.10）并装到平板（该 APK 同时也能让 VioletToolBox 查询走通）——但官方查询仍返空。
- `preload.so` 触发后设备重启了 → 重新熄屏锁屏再触发；成功窗口很短，把 trigger 与后续命令串在一条 `adb shell` 里。
- `patch_abl.exe` 直接吃 `abl.img` 会警告失败并原样输出 → 先 `extractfv.exe abl.img`（得到 `extracted/LinuxLoader.efi`，770,048 B），再 `patch_abl ... normal`（旧 patcher 才支持 `normal` 参数；新版 2 参数的 patcher 对 310 的 LinuxLoader 不适用）。
- GBL 菜单里 `Done.` 后重启 → **长按电源 8–10 秒**。
- 解锁后 `adb reboot bootloader` 直接进 GBL Fastboot（`product: canoe`），无需按键。
- KernelSU 装好但 `adb shell su` 报 `inaccessible or not found` → 尚未在管理器里给 Shell 授权（见阶段 5 第 4 步）；LKM 是否加载可先看 `grep ^kernelsu /proc/modules`。

## 详细参考

- `references/full-guide.md`：逐阶段完整命令、材料来源 URL、全部 SHA-256 基准表、验收命令。
- `references/troubleshooting.md`：2026-12-22 实机踩坑与排查逻辑。
- `scripts/make_abl_normal.sh`：从本机 `abl_a.img` 生成并校验 310 专用 `ABL_normal.efi`。
