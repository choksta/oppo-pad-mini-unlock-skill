# OPPO Pad Mini（OPD2515）解锁 + KernelSU 永久 Root · AI Agent Skill

把 **OPPO Pad Mini（OPD2515 / OP6548L1）** 从 ColorOS 17 降到 16.0.8.310、部署 GBL、真实解锁 Bootloader、刷入 KernelSU 3.3.0 LKM 永久 Root 的全流程，做成一个 **AI Agent Skill**，同时附带**人人都能跟着做的手动教程**。

> 实机签收（2026-12-22）：`OPD2515_17.0.1.201(CN01)` → `OPD2515_16.0.8.310(CN01)`，槽位 `_a`，内核 `6.12.58-android16-6-g7704a1ae279b-ab15213644-4k`；解锁状态 `orange/unlocked/flash.locked=0`；KernelSU `ksud 3.3.0 (uapi: 2)`，普通重启后 Root 仍保持。
>
> 这是给「后续在 Pad Mini 上跑原生 macOS 27.3」（[GuangYiDing/OPPO-Pad-Mini-macOS-Release](https://github.com/GuangYiDing/OPPO-Pad-Mini-macOS-Release)）铺路的**前置阶段**：本仓库只覆盖到「解锁 + 永久 Root」，不包含 macOS 装机和分区改盘。

---

## ⚠️ 动手前先读

| 风险 | 说明 |
|---|---|
| **数据清空 ×2** | 阶段 1 降级整包带 `wipe=1` 会清空平板；阶段 4 解锁后官方 Recovery 会再清一次。照片、微信/QQ、文档、2FA/TOTP 验证器**必须先备份**。 |
| **仅限 OPD2515** | 只实机验证了 OPPO Pad Mini（OPD2515 / OP6548L1，12+256 / 12+512）。别把它用在别的机型上。 |
| **解锁的代价** | Bootloader 解锁后：官方保修可能受影响、TEE / Play Integrity / Widevine L1 等会降级、部分银行/政企 App 可能检测环境。 |
| **变砖风险** | 本流程大量涉及底层分区写入。全程严格按步骤核对 **SHA-256**、**不碰禁区菜单**、**不混用版本**，风险可控；但任何刷机都有风险，后果自负。 |
| **不要用 EDL 强刷** | 不要为了降级去用 9008/EDL 强刷 ColorOS 16 的 OFP 包——欧加线刷没有可靠 ARB 防护，有熔断变砖风险。 |
| **官方通道已关** | 2026-12 实测 OPPO 官方降级接口 `downgrade.coloros.com/downgrade/query-v3` 对 OPD2515 只返 `code:200` 无降级包。所以阶段 1 走的是社区绕法（官方整包 + 临时 Root + OPLUSBox 增强型本地安装），不是官方助手一键降级。官方后续可能重新开放，届时可简化。 |

---

## 它能帮你做成什么

完成后你的 Pad Mini 会长这样：

```
ro.boot.verifiedbootstate     = orange      # BL 已解锁
ro.boot.vbmeta.device_state   = unlocked
ro.boot.flash.locked          = 0
ro.boot.slot_suffix           = _a
ro.build.display.id           = OPD2515_16.0.8.310(CN01)
uname -r                      = 6.12.58-android16-6-g7704a1ae279b-ab15213644-4k
su -c id                      = uid=0(root) context=u:r:ksu:s0
ksud -V                       = ksud 3.3.0 (uapi: 2)
/proc/modules                 = kernelsu 217088 … Live
```

外加一份 **12 个底层分区的原始备份**（救砖依据）和一个会持久保持的 KernelSU 永久 Root。

---

## 仓库结构

```
.
├── README.md                          # 你正在看的：总览 + 一键安装 + 使用介绍
├── LICENSE                            # MIT（仓库文档与脚本）
├── install.ps1                        # 一键安装脚本（Windows PowerShell）
├── install.sh                         # 一键安装脚本（macOS / Linux / Git Bash）
├── THIRD_PARTY_APKS.md                # Release 镜像 APK 的来源、版本、许可与 SHA-256
├── docs/
│   ├── 使用教程.md                    # 从零到完成的手把手教程（人手可跟随）
│   └── 注意事项与避坑.md              # 注意事项、红线、实机踩坑合集
└── skill/                             # AI Agent Skill（安装到 ~/.workbuddy/skills/ 即用）
    ├── SKILL.md                       # 技能入口：红线、基线、阶段 0~5 流程与验收门
    ├── references/
    │   ├── full-guide.md              # 逐阶段完整命令、素材 URL、全部 SHA-256 基准
    │   └── troubleshooting.md         # 实测踩坑与排查逻辑
    └── scripts/make_abl_normal.sh     # 从本机 abl_a.img 生成并校验 ABL_normal-310.efi
```

---

## ⚡ 一键安装（3 种方式）

### 方式 1：把 GitHub 链接发给 AI，让它自己装（零命令）

把下面这段直接发给你的 AI Agent（WorkBuddy / Claude Code / Codex / Cursor 等能执行命令或下载文件的都可以）：

> 请安装技能：https://github.com/choksta/oppo-pad-mini-unlock-skill
> 下载该仓库 Release `v1.0.1` 的 `oppo-pad-mini-unlock.zip`，解压到 `~/.workbuddy/skills/`，确认存在 `~/.workbuddy/skills/oppo-pad-mini-unlock/SKILL.md` 以及 `references/`、`scripts/` 后告诉我。装好后新开会话，用 `oppo-pad-mini-unlock` 技能帮我操作 OPPO Pad Mini。

### 方式 2：一行命令

**通用 Agent 生态**（Claude Code / Codex / Cursor 等，实测安装到 `~/.agents/skills/oppo-pad-mini-unlock`，覆盖 49 个客户端）：

```bash
npx skills add https://github.com/choksta/oppo-pad-mini-unlock-skill
```

**WorkBuddy / 指定目录**（装到 `~/.workbuddy/skills/oppo-pad-mini-unlock`）：

Windows PowerShell：

```powershell
irm https://raw.githubusercontent.com/choksta/oppo-pad-mini-unlock-skill/main/install.ps1 | iex
```

macOS / Linux / Git Bash：

```bash
curl -fsSL https://raw.githubusercontent.com/choksta/oppo-pad-mini-unlock-skill/main/install.sh | bash
```

两个安装脚本都是下载本仓库 Release 的 `oppo-pad-mini-unlock.zip` 并解压到技能目录，直连失败会自动改走 `https://gh-proxy.com/` 镜像；想换安装目录可设环境变量 `SKILLS_DIR`（PowerShell 里是 `$env:SKILLS_DIR`）。

### 方式 3：手动

1. 从 [Release v1.0.1](https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/tag/v1.0.1) 下载 `oppo-pad-mini-unlock.zip`（或直接拷仓库 `skill/` 目录）。
2. 解压到 `C:\Users\<你>\.workbuddy\skills\oppo-pad-mini-unlock\`（其它客户端放各自 skills 目录，只要认 `SKILL.md` 结构即可）。
3. 平板打开 USB 调试并连上电脑，确认 `adb devices` 能看到设备，然后对 Agent 说触发词：
   - 「用 `oppo-pad-mini-unlock` 技能，帮我按流程把 OPD2515 降级到 16.0.8.310 并解锁 BL + 刷 KernelSU 永久 Root」
   - 或更口语：「帮我把这台 OPPO Pad Mini 解锁 BL 并刷 KernelSU 永久 Root」

Agent 会按 `SKILL.md` 的阶段 0~5 执行，每阶段做验收门检查，并在需要你按物理键（音量上键进 GBL、电源键确认解锁、长按电源、清除数据）时停下来提示你。

### 不想用 Agent 也行

直接看 [`docs/使用教程.md`](docs/使用教程.md) 手动跟随；每阶段都有要准备什么、具体命令、屏幕/设备上做什么、怎么验收。细节命令与全部 SHA-256 基准在 `skill/references/full-guide.md`，踩坑提醒在 `docs/注意事项与避坑.md`。

### 可选 APK 镜像（Release）

为了省去 GitHub 下载被 reset 的麻烦，[Release `apks-v1`](https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/tag/apks-v1) 附上了 4 个**未经修改的原版开源 APK**（SHA-256 与上游官方摘要一致）：

| 文件 | 用途 | 许可 |
|---|---|---|
| `shizuku-v13.6.0.r1086.2650830c-release.apk` | Shizuku 13.6.0（给 Oplus Root 授权） | Apache-2.0 |
| `Oplus.Root_2.57-multi.apk` | Oplus-Multi-Root 2.57-multi（CVE-2026-99491 临时提权） | GPL-2.0 |
| `KernelSU_v3.3.2_32767-release.apk` | KernelSU 3.3.2（阶段 1 临时 root 的管理器） | GPL-3.0 |
| `KernelSU_v3.3.0_32601-release.apk` | KernelSU 3.3.0（阶段 5 永久 Root，须与 LKM/ksuinit 同版本） | GPL-3.0 |

**OPLUSBox 2.6.7 没有镜像**：上游仓库未声明开源许可（默认保留所有权利），请自行到 [daxiaamu/OPlusBox Releases v2.6.7](https://github.com/daxiaamu/OPlusBox/releases/tag/v2.6.7) 下载并核对 SHA-256 `da7ba1db3f94f0cceb3a9bc5b449a7d9ec2418289ffc7f024b4c88076c289183`。
来源、校验值与许可细节见 [`THIRD_PARTY_APKS.md`](THIRD_PARTY_APKS.md)。**16.0.8.310 官方整包（9.29 GB，OPPO 版权）不在本仓库分发**，请按教程从 OPPO 官方 CDN 下载。

---

## 全流程一览（实测耗时）

| 阶段 | 做什么 | 实测耗时 | 谁动手 | 验收关键 |
|---|---|---|---|---|
| **0 准备** | 装 `adb/fastboot/python3/curl`；平板开 USB 调试；全量备份；电量>30%；建工作目录 | 10 分钟 | 人 | `adb devices` 出设备 |
| **1 降级** | 下载官方 `16.0.8.310` 整包(9.29 GB,需特定 UA) → 4 个 APK → Shizuku → Oplus-Multi-Root 一键提权 → OPLUSBox「增强型本地安装」→ 100% 自动重启清数据 | 30–60 分钟 | Agent 驱动为主；**安全验证滑块**需人/模拟滑动 | `16.0.8.310(CN01)`、`slot _a`、内核 `6.12.58` |
| **2 临时 Root** | 推 `preload.so`(CVE-2026-43499) → **熄屏+锁屏**下 `LD_PRELOAD` 触发 → `su` 可用 | 2–5 分钟（触发后可能自动重启，重试） | Agent | `su -c id` → `u:r:kernel:s0` |
| **3 备份 + GBL** | 12 分区备份到电脑并逐个核对 SHA-256 → 现场生成 `ABL_normal-310.efi` → 部署 `/mnt/vendor/persist/efisp/` → 写 `BDS.efi` 到 `efisp` 前 71 块 → 写旧签名 ABL 到 `abl_a`，全部回读校验 | 10–15 分钟 | Agent | 回读 `d485e2de…` / `0210487c…` / `ee8e89b0…` |
| **4 解锁 BL** | 按住**音量上键**重启进 GBL 菜单 → `Normal Boot` 验证 → `Android Tools → BL Tools → Unlock Device` → `Done.` → **长按电源 8–10s** → Recovery 清数据 | 5–10 分钟 | **人按物理键**，Agent 负责 `adb reboot` 与验收 | `orange / unlocked / 0` |
| **5 KernelSU** | `ksud boot-patch` 原厂 `init_boot_a` → `adb reboot bootloader` 进 GBL Fastboot (`product=canoe`) → `fastboot flash init_boot_a` → 装管理器 → 给 Shell 授权（显示系统应用） → 重启复验 | 10–15 分钟 | Agent（KernelSU 界面授权需点几下） | `uid=0 ksu`、`ksud 3.3.0`、`kernelsu Live`，重启保持 |

> 实际全程（含 9.29 GB 下载 + 刷机 + 重启清数据）大约 **1.5–2 小时**，大头是下载和等待。

---

## 环境与基线（别记错版本号）

| 项 | 值 |
|---|---|
| 机型 | OPD2515 / OP6548L1，SM8845P（骁龙 8 Gen 5） |
| 宿主机 | Windows 10/11 + `adb`/`fastboot`（platform-tools）、`python3`、`curl`（Linux/macOS 理论可行，未验证） |
| 降级源 | `OPD2515_17.0.1.201(CN01)`（实机经 OPLUSBox 检测 **ARB=0**）/ `17.0.0.104` 等；`17.0.2.300` 的 ARB 未确认，**别先升过去** |
| 降级目标 | `OPD2515_16.0.8.310(CN01)`（Android 16，内核 `6.12.58-…-ab15213644-4k`）；`16.0.10.500` 也可作基线，但 Normal EFI 不同（310 用 770,048 B / 500 用 774,144 B，**不可混用**） |
| 降级整包 | `17382ffdf41a49d1a24518cc5a27f2ed.zip`，9,288,049,464 B，MD5 `2b47024d72064fad93fd5a2886a3b458` |
| 永久 Root | KernelSU **3.3.0** LKM（`lkm-aarch64-android16-6.12_kernelsu.ko` + `ksuinit-aarch64` + `KernelSU-v3.3.0.apk`，必须同版本） |

**为什么必须先降到 16.0.8.310？** 17 的内核是 `6.12.69`，与社区验证过的临时提权模块 `preload.so`（CVE-2026-43499）不兼容；16.0.8.310 内核是 `6.12.58`，且 12 项底层固件 ARB 全为 0、兼容旧签名 ABL——GBL 解锁链的基础。

---

## 几个容易踩的点（详情看 `docs/注意事项与避坑.md`）

- **降级包 CDN 直链要换 UA**：`downgradefs.coloros.com` 用浏览器 UA 会 `403`，要用 `ColorOSAssist/1.4.42 (Windows)` 或空 UA。
- **官方降级通道目前是空的**：别再折腾 ColorOS 助手 / VioletToolBox-Plus 查询；`VioletToolBox` 的旧 APK（1.2.8）在 Android 17 上启动还会因前台服务限制崩溃（官方助手实际下发的是 1.2.10）。
- **`preload.so` 必须熄屏 + 锁屏**才触发；触发后设备可能几十秒内自己重启——重试，并把触发与备份命令串在同一条 `adb shell` 里抢时间窗口。
- **`ABL_normal-310.efi` 要现场生成**：用 `extractfv.exe` 先从**本机 `abl_a.img`** 解出 `LinuxLoader.efi`，再 `patch_abl … normal`；直接拿 `abl.img` 喂 patcher 会失败并原样输出。
- **GBL 菜单只碰两处**：`Normal Boot` 和 `Android Tools → BL Tools → Unlock Device`。`Unlock Critical`、`Lock Device`、`Write DeviceInfo`、`ARB Tools` 一律别碰。
- **`Done. Reboot for the change to take effect.` 之后要长按电源 8–10 秒**强制重启；之后进 Recovery「清除数据」→ 确认 → 重启。
- **解锁后再刷机不需要按音量键**：`adb reboot bootloader` 会直接进 GBL Fastboot，`fastboot getvar product` 必须返回 `canoe`。
- **KernelSU 装完但 `adb shell su` 报权限/找不到**：还没在 KernelSU 管理器里给 Shell 授权——`超级用户 → 右上角 ⋯ → 显示系统应用 → 搜 shell → 开关打开`。
- **做出结果后立刻关系统自动更新**（设置 → 系统更新 → 右上角设置），否则 OTA 会覆盖 `init_boot` 和 `abl`。
- **槽位 `_a`/`_b` 每次实测**（`getprop ro.boot.slot_suffix`），一切写入按实际值来。

---

## 机型 / 内存版本适用性

本仓库只针对 **OPD2515 / OP6548L1**。OPPO Pad Mini 国行在售有三种内存/存储组合（8+256、12+256、12+512），另外还有「柔光版」——OPPO 海外规格页把 Matte Display Edition 标为 **OPD2516**（国内柔光版是否同 SKU 未核实）。适用性如下：

| 机型 / 版本 | 本流程（降级→解锁→KernelSU） | 依据 / 说明 |
|---|---|---|
| **OPD2515 12+256** | ✅ **实机签收** | 本仓库流程来源设备：17.0.1.201 → 16.0.8.310 → 解锁 → KernelSU 3.3.0，普通重启后 Root 保持 |
| **OPD2515 12+512** | ✅ **实机签收** | 上游作者设备（GuangYiDing 仓库文档标注 12GB/512GB 实机验证） |
| OPD2515 8+256 | ⚠️ **未验证**（理论可行，自担风险） | 同机型、同 SoC、同官方 16.0.8.310 包。降级+解锁的每一步都只跟**系统构建**走：Oplus Root 的临时提权按 `uname -r` 匹配（12G 机上 17.0.1.201 是 `6.12.69-…-g5fd39602326e`），`preload.so` 对应 `6.12.58-…-ab15213644`。若 8+256 的 `uname -r` 与这两串完全一致，流程逻辑上一致；但**没有 8+256 的实机签收记录**（上游只把 8G 列为 macOS 装机的实验性支持）。先按下面「三步自检」确认再决定。 |
| OPD2516（柔光版 / Matte Display Edition） | ❌ **不要用** | 不同型号 SKU（海外规格页标 OPD2516），未做任何验证。 |

**三步自检（任何版本动手前都跑一遍，不匹配就停）：**

```bash
adb shell "getprop ro.product.model"          # 必须是 OPD2515
adb shell "uname -r"                          # 17 源应为 6.12.69-…-g5fd39602326e；16 目标应为 6.12.58-…-ab15213644-4k
# 进入 OPLUSBox → 信息页：ARB 必须显示 0（需要先获得 ROOT 授权才能检测）
```

> 注：内存/存储大小本身**不影响**解锁与 Root 步骤（不涉及分区改盘）。真正跟内存/容量有关的区别在后续的 **macOS 装机阶段**（`p16 unixnu` 容量档位、Data 种子大小、8G 运存的省内存参数），那部分请看上游仓库 `docs/FIRST_TIME_INSTALL.md`。

## FAQ

**Q：这真的能成吗，不会变砖吧？**
A：本仓库记录的状态是在 2026-12-22 实机上从降级到永久 Root 全程签收的结果。变砖风险主要来自：碰了禁区菜单、混用不同版本的 ABL/Normal EFI、断电、用 EDL 强刷。按流程逐项核对 SHA-256 和回读，风险是可控的；但任何刷机都有风险，自己评估。

**Q：为什么非要用「社区绕法」降级，官方降级不行吗？**
A：官方 `query-v3` 对 OPD2515 只返 `code:200`、无降级包（ColorOS 助手日志 `PackageInfo state:6`），已确认关闸。社区绕法本质是：用官方 16.0.8.310 整包 + 临时 root 让本地安装过校验。

**Q：降级后为什么还要再 Root 一次？**
A：阶段 2 的临时 root（`preload.so`）只在本次开机内有效，只是用来做底层备份和写 GBL；阶段 5 的 KernelSU 才是持久 root。

**Q：解锁后还能回锁吗？**
A：本流程**没有验证过回锁**。GBL 菜单里的 `Lock Device` 等选项属于禁区，不要在不懂的情况下碰。解锁前想清楚。

**Q：做完能直接刷 macOS 吗？**
A：解锁+Root 是前置阶段。后续属于另一个大工程（改 GPT 缩 F2FS、从 Apple IPSW 构建根盘、在 Mac 上编译启动镜像等），请看 [GuangYiDing/OPPO-Pad-Mini-macOS-Release](https://github.com/GuangYiDing/OPPO-Pad-Mini-macOS-Release) 的 `docs/FIRST_TIME_INSTALL.md`。

**Q：升级到 17.0.2.300 了还能做吗？**
A：未验证。17.0.2.300 的内核与 ARB 状态社区还在确认，别先升级；如果你已经在 17.0.2.300，先去仓库 Discussion 看有没有新的实测再动手。

**Q：12+256 能做吗？8+256 呢？**
A：解锁/Root 流程本身与内存、存储容量无关，只跟机型 SKU 和系统/内核构建有关。12+256（本仓库实机）与 12+512（上游作者实机）已签收；8+256 未验证（见〈机型 / 内存版本适用性〉）。后续刷 macOS 时才需要按容量选 `p16 unixnu` 档位（256G 选 150/118/86 GiB）。

---

## 致谢与上游来源

本仓库的流程整理自以下开源/公开工作，**没有它们就没有这份技能**：

- **[GuangYiDing/OPPO-Pad-Mini-macOS-Release](https://github.com/GuangYiDing/OPPO-Pad-Mini-macOS-Release)** — `docs/UNLOCK_AND_ROOT_GUIDE.md` 教程本体、SHA-256 基准表、Discussion #38 社区降级经验
- **[ByteJuno/OPPO-Pad-Mini-Root-Research](https://github.com/ByteJuno/OPPO-Pad-Mini-Root-Research)** — GBL 部署材料、`preload.so`、KernelSU 3.3.0 工具与校验基准（Release `research-2026-10-22-r1`）
- **[ditvelo/gbl_root_canoe](https://github.com/ditvelo/gbl_root_canoe) / [SuperTurtleDev/gbl_root_canoe](https://github.com/SuperTurtleDev/gbl_root_canoe)** — GBL / SuperFb 工具链（BDS.efi、BLTools 等，GPL）
- **[koaaN/x9u-preload-builder](https://github.com/koaaN/x9u-preload-builder)** — `preload.so` 提权模块构建器
- **[tiann/KernelSU](https://github.com/tiann/KernelSU)** — 永久 Root 框架
- **[touchscale/Oplus-Multi-Root](https://github.com/touchscale/Oplus-Multi-Root)、[daxiaamu/OPlusBox](https://github.com/daxiaamu/OPlusBox)、[RikkaApps/Shizuku](https://github.com/RikkaApps/Shizuku)** — 降级阶段用到的提权与本地安装工具
- OPPO 官方固件与 ColorOS 助手（官方整包下载源）

本仓库**不包含**任何官方固件、闭源 APK、Apple 二进制或破解素材；仅在 Release `apks-v1` 中镜像了 4 个未修改的开源 APK（来源/许可/哈希见 [`THIRD_PARTY_APKS.md`](THIRD_PARTY_APKS.md)），其余文件由使用者从上述公开渠道自行获取并核对 SHA-256。

## 许可

本仓库的文档与脚本（`README.md`、`docs/`、`skill/`）采用 **MIT License**（见 [LICENSE](LICENSE)）。
上游组件（GBL 工具、KernelSU、OPLUSBox 等）遵循其各自许可协议，使用时请遵守原项目许可。

## 免责声明

本项目属于社区研究/折腾向内容，不提供任何稳定性或安全性担保。刷机、解锁 Bootloader、Root 可能导致**数据丢失、设备损坏、保修失效、支付/银行类应用不可用**等后果，请自行承担风险。操作前务必备份完整数据。本仓库内容不构成任何官方建议或背书。
