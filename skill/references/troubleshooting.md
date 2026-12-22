# 实测踩坑与排查记录（OPD2515，2026-12-22）

按时间线整理，排后面的坑都是前一步的解法。

## A. 官方降级通道已关闭（别再走官方/只读查询）

- `downgrade.coloros.com/downgrade/query-v3` 对本机 `OPD2515`（17.0.1.201 / DUID 正常 / Socket 认证成功）返回 `{"code":200,"message":"success"}`，**响应中无 data / downgradeVoList** → 工具判定「查询失败」，即官方当前未给 OPD2515 下发任何降级包。
- 与上游教程 Q1.4 和 GitHub Discussions #38 的社区实测一致（ColorOS 助手 V1.4.42 日志 `PackageInfo state:6`）。
- 所以：**不要花时间在 ColorOS 助手 / VioletToolBox-Plus 的降级查询上**，直接走 Discussion #38 的社区绕法（官方整包 + 临时 Root + OPLUSBox 增强型本地安装）。
- 也**不要用 EDL 9008 强刷** ColorOS 16 OFP：欧加线刷无 ARB 防护。

## B. VioletToolBox-Plus 4.1.0 降级助手的坑（已绕过，仅作记录）

- 安装目录（`D:\VioletToolBox\`）里**没有**内置 `OTA_113.apk`，代码却默认找它。
- 作者提供的蓝奏云 APK 链接（`wwauy.lanzouv.com/i7s3z3l8dmve`）脚本下载会先遇到 `acw_sc__v2` 挑战，过掉后又返回 `{"rel":"-1","status":"0","view_info":"文件未授权"}`。
- 从官方 ColorOS 助手插件 `OTA_113.dll`（`dfs-serverauto-cn.allawnfs.com`，插件版本 1.2.12）里切出的 `OTA_113.apk` 是 `com.color.otaassistant` **1.2.8**（targetSdk 33）：装到 Android 17 平板后，广播 `oplus.intent.action.OTA_ASSISTANT_PC_TOOL_RECEIVER` 拉起会崩：

  ```
  java.lang.RuntimeException: Unable to start receiver com.color.otaassistant.OtaAssistantReceiver
  Caused by: android.app.ForegroundServiceStartNotAllowedException: startForegroundService() not allowed: service com.color.otaassistant/.OtaAssistantService
  ```

  给应用开悬浮窗权限、发前台广播、`force-stop` 重装都没绕过去（ColorOS 还会因应用在自启动管控名单里让广播 `startProcessLocked failed`）。
- 解法：**启动一次官方 ColorOS 助手**（`C:\Program Files\coloros-assist\coloros-assist.exe`），它会从服务器拉插件（`QueryAllPlugins`）到 `C:\Program Files\coloros-assist\apk\`（`OTA_17.dll/.ini`、`BACKUP_RESTORE_*.apk` 等），并把 `OTA_17` 插件里的 `OTA_17.apk`（`com.color.otaassistant` **1.2.10**，targetSdk 37）装到平板并在后台运行（`ps -A | grep otaassistant`）。之后 VioletToolBox 的 `downgrade_run(queryOnly=true)` 能完成 Socket 认证、拿到 DUID，但查询依然返回空（见 A）。
- VioletToolBox GUI 开着时，它的 `--mcp-stdio` 进程会拒绝启动：`VioletToolBox is already running; refusing to start a second device writer`（要用 MCP 先关桌面端）。
- 结论：工具链本身可用但无用武之地，最终没有用它完成降级。

## C. 官方整包 CDN 直链的 403

- `https://downgradefs.coloros.com/downgrade/26/08/05/17382ffdf41a49d1a24518cc5a27f2ed.zip` 用浏览器 UA 访问返回 `403 Forbidden`（openresty，Content-Length 150/552）。
- 用 UA `ColorOSAssist/1.4.42 (Windows)` 或 **空 UA** 返回 `206 Partial Content`，可断点续传。下载完校验 9,288,049,464 B + MD5 `2b47024d72064fad93fd5a2886a3b458` 完全一致。

## D. GitHub Release 附件下载被 reset

- 直连 `github.com/.../releases/download/...` 报 `curl: (56) Recv failure: Connection was reset`（IPv4/HTTP1.1/retry 都无效），但 `api.github.com` 正常。
- 解法：先从 `api.github.com/repos/<repo>/releases/tags/<tag>` 取资产 `digest`（sha256），再用镜像前缀下载并核对，例如 `https://gh-proxy.com/https://github.com/...`（实测可用）。
- 研究材料包（ByteJuno）97MB 也通过镜像下载，sha256 与 API digest 一致（`6683f799…`）。

## E. 降级安装（OPLUSBox 增强型本地安装）细节

- 装 APK 时平板会弹 OPPO **「安全验证」滑块**（`com.oplus.appdetail/InstallGuideActivity`，拖动拼图）：`adb install` 会卡住等它；用 `adb exec-out screencap -p` 截图、把 1080 宽缩略图坐标 × 2.333 换成 2520 实际坐标，`input swipe` 拖滑块即可过（也可让用户手点）。
- Oplus Root 提权：先后顺序必须是 **Shizuku 运行中 → 请求授权（允许）→ 状态就绪 → 提权页滚动 → 一键提权**；实机选中的 profile 是 `CVE-2026-99491`（`g5fd` 标定，对应内核 `6.12.69-…-g5fd39602326e`）。成功后 Oplus Root 显示「工作中 [越狱模式]」。
- OPLUSBox 要先点 ROOT 授权（KernelSU 弹窗放行），信息页会显示 **ARB = 0**、当前槽位 `B`、ROOT 授权已获取。
- 入口路径：底部「功能」标签 → 向下滚动到「系统工具」→「**增强型本地安装**」。点下去会先显示「正在准备增强型本地安装…」然后**自动**跳到系统更新页并自动开始安装（不需要再点「立即安装」）。实机屏幕显示 `OPD2515_16.0.8.310 | 8.65 GB`、`正在安装 x%`。
- 进度别靠 uiautomator 文本（进度在按钮里不一定可读），用 `adb logcat -d -s update_engine | tail` 看 `overall progress NN%`；实机约 10 分钟到 100%。
- 装完 100% 后**设备自动重启**，重启后 `adb devices` 先无设备、再出现即变 `unauthorized`：因为 wipe 清掉了 adb 授权密钥且 USB 调试被关闭。**必须让用户在平板上走完开机向导 + 重新打开 USB 调试 + 允许这台电脑调试**，宿主侧才能继续。重启后 `ro.boot.slot_suffix` 变为 `_a`。

## F. preload.so 临时提权（阶段 2）

- 前置：**屏幕熄灭且锁屏**。实测 `adb shell input keyevent 26`（或 223 sleep）后检查 `dumpsys power` 的 `mWakefulness=Asleep` 且 `dumpsys window` 的 `mDreamingLockscreen=true` 才有效；若状态是 Awake 就触发会失败/重启。
- 触发命令：`adb shell "LD_PRELOAD=/data/local/tmp/preload.so /system/bin/true"`（日志会打印 slide/direct 等字样），成功后出现 `/data/local/tmp/su`（`su -c id` → `uid=0(root) context=u:r:kernel:s0`）。
- **实机上触发后设备可能几十秒内重启**（试了两次都如此）。处理：等重启上线 → 重新熄屏锁屏 → 重触发 → **同一条 `adb shell` 里串上 trigger 和备份命令**（`LD_PRELOAD=... true; sleep 1; /data/local/tmp/su -c '...'`），在窗口内完成。重启后 `/data/local/tmp/bk` 下的备份文件仍在，可 `adb pull`（拷完校验）。
- 触发后 `boot_id` 与 `/dev/ashmem<boot_id>` 不一致：新起的 App、系统设置、`adb install` 都会异常；**别开 App、别装包**，直接 reboot 恢复。
- 该状态恢复后 `verifiedbootstate` 等均不变。

## G. 生成 ABL_normal-310.efi（最绕的一步）

- 两份 `patch_abl.exe`：
  - ByteJuno 材料包里的旧版（`root-work/gbl-source/submodules/patcher/build/patch_abl.exe`，96,414 B）：`patch_abl.exe <in> <out> [normal|fake_locked]`；
  - SuperTurtleDev toolkit 里的新版（`toolkit_windows.zip → bin/patch_abl.exe`，270,706 B）：只接受 `<in> <out>`。
- **直接喂 raw `abl_a.img` 会失败**：旧版打上 `OPlus Warning: patch_fastbootcheck failed / patch_fastboot failed` 后输出与输入逐字节相同（`abl` 副本）；新版报 `ADRL triple not found / Failed to patch ABL Boot State`。
- 正确流程（参考 toolkit 的 `build.bat`）：`extractfv.exe <abl_a.img>` 先在**当前目录**生成 `extracted/LinuxLoader.efi`（**770,048 B**，恰为 310 版 Normal EFI 大小），再用**旧版** `patch_abl.exe extracted/LinuxLoader.efi ABL_normal-310.efi normal`，输出 sha256 = `ee8e89b0…`（与教程基准一致）。本技能 `scripts/make_abl_normal.sh` 自动化了这一步。
- 500 版 `ABL_normal.efi`（774,144 B，`6fa5baed…`）来自 500 的 LinuxLoader，不要混用。500 版与 310 版只认与自己系统版本匹配的；310 设备写 500 的 Normal EFI 可能开不了机。

## H. GBL 菜单与解锁（阶段 4）

- 进菜单：**用户按住音量上键不松**，宿主 `adb reboot`，屏幕出现 `Entering Boot Menu` 后松手。按住时机不对就会像普通重启直接进系统（此时 `verifiedbootstate` 仍 `green`，就是没进菜单/没解锁）。
- 实测用户第一次进了菜单但没解锁成功（可能选了 `Normal Boot`，或 `Unlock Device` 二次确认被音量键取消）。成功那次屏幕显示 `Done. Reboot for the change to take effect.`。
- 该提示之后**不是按一下电源**，而是**长按电源键 8–10 秒**强制重启（或等它自动重启；用户问过“怎么重启”就是这个点）。重启后自动进官方 Recovery，选「清除数据」→ 确认 → 重启。
- 解锁后 `ro.boot.verifiedbootstate=orange`、`ro.boot.vbmeta.device_state=unlocked`、`ro.boot.flash.locked=0`。**没变成 orange 就重来阶段 4**，不要继续往下做。

## I. KernelSU 永久 Root（阶段 5）

- `ksud boot-patch` 若用 Git Bash 直接执行 Windows exe 可能报 `Permission denied`（执行位/参数问题），用 `./xxx.exe` 或 PowerShell/先 `chmod +x` 均可；输出必须是 8,388,608 B。
- 解锁之后 **`adb reboot bootloader` 直接进 GBL Fastboot**（`fastboot getvar product` → `canoe`），不需要按音量键选菜单。务必先确认 `product` 是 `canoe` 再 `fastboot flash init_boot_a ...`（本机 `current-slot: a`）。
- 刷完重启，`ls -l /dev/block` 之类看不到变化也没关系：`grep ^kernelsu /proc/modules` 已出现 `kernelsu … Live`，但 `adb shell su` 会报 `su: inaccessible or not found`/**Permission denied**，因为还没给 `com.android.shell` 授权。
- KernelSU 管理器里授权 Shell 的路径：`超级用户` 页 → 右上角 ⋯（三个点）→ 勾 **「显示系统应用」** → 搜索 `shell` → 点 `Shell (com.android.shell)` → 把「超级用户」开关拨到 ON。（KernelSU 是 Compose UI，`uiautomator dump` 常只抓到导航栏文字，需靠 `screencap` + 缩放看图定位坐标；1080 宽缩略图坐标 ×2.333 即实际坐标。）
- 装 KernelSU 后第一次进 app 可能弹「发现新版本」提示，忽略即可（版本 3.3.0/32601 与 LKM 一致）。
- 验收后记得让用户关掉系统自动更新（设置 → 系统更新 → 右上角设置），避免 OTA 覆写 `init_boot`/`abl`。

## J. 环境小坑

- Git Bash 下 `adb shell "cat /sdcard/..."` 之类会被 MSYS 路径转换坑到，统一 `MSYS_NO_PATHCONV=1`；`input tap/swipe` 的坐标系是**当前屏幕方向的实际像素**（横屏 2520×1680），与 1080 宽缩略图换算 ×2.333；有时 `uiautomator dump` 返回的是竖屏自然坐标（1680×2520），以 dump 出来的 bounds 为准。
- 同一时刻只保留一台 adb 设备；官方 ColorOS 助手带老版 adb（29.0.6）会和平台 adb 抢 5037 端口，用完关掉；它进程有时权限高，PowerShell `Stop-Process` 报「拒绝访问」也不影响 adb。
- ColorOS 官方助手升级插件目录里可能残留 `OTA_17.apk`（1.2.10），要复用它就直接 `adb install -r`。
