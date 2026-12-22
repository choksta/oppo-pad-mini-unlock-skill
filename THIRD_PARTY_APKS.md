# Release 镜像 APK 说明（`apks-v1`）

为方便下载，本仓库 [Release `apks-v1`](https://github.com/choksta/oppo-pad-mini-unlock-skill/releases/tag/apks-v1) 附上了以下 **未经任何修改的原版 APK**。所有文件均与上游 GitHub Release 的官方 SHA-256 摘要逐一核对一致；本仓库不提供破解/改包版本。

| 附件文件名 | 上游项目 | 版本 | 上游许可 | 大小 (B) | SHA-256 |
|---|---|---|---|---|---|
| `shizuku-v13.6.0.r1086.2650830c-release.apk` | [RikkaApps/Shizuku](https://github.com/RikkaApps/Shizuku/releases/tag/v13.6.0) | 13.6.0 (r1086) | Apache-2.0 | 2,571,773 | `6e273ab0e991c4e79bc8b1bbb9b9dd739ccac1a8712a541a214078886b7b790f` |
| `Oplus.Root_2.57-multi.apk` | [touchscale/Oplus-Multi-Root](https://github.com/touchscale/Oplus-Multi-Root/releases/tag/v2.57-multi) | 2.57-multi | GPL-2.0 | 9,767,033 | `6f69d525d90d3f2e4166649329543417318b14c3cde900e32252447c585783fe` |
| `KernelSU_v3.3.2_32767-release.apk` | [tiann/KernelSU](https://github.com/tiann/KernelSU/releases/tag/v3.3.2) | v3.3.2 | GPL-3.0 | 14,877,611 | `6ec8cf9be90b88328e9298702b43be42c1d12f8843c34dddf8de6bee38115790` |
| `KernelSU_v3.3.0_32601-release.apk` | [tiann/KernelSU](https://github.com/tiann/KernelSU/releases/tag/v3.3.0) | v3.3.0 | GPL-3.0 | 10,777,987 | `c197060ecb89702e7d54a4c95e29cf5e8d97369bbbb436979ab7fd6bcde7b077` |

校验方式（下载后执行，逐个对上表）：

```bash
sha256sum shizuku-v13.6.0.r1086.2650830c-release.apk Oplus.Root_2.57-multi.apk
sha256sum KernelSU_v3.3.2_32767-release.apk KernelSU_v3.3.0_32601-release.apk
```

> 注：Shizuku v13.6.0 的 GitHub Release API 未提供 digest 字段，此处 SHA-256 为本仓库下载后实测并记录的值，同时以 2,571,773 字节的文件大小交叉核对。

## 各 APK 的用途

| APK | 用在哪 | 说明 |
|---|---|---|
| Shizuku 13.6.0 | 阶段 1.4 | 运行后给 Oplus Root 提供 ADB 级权限（`请求授权` 时弹窗允许） |
| Oplus-Multi-Root 2.57-multi | 阶段 1.4 | 内核漏洞临时提权（CVE-2026-99491 profile；按 `uname -r` 匹配） |
| KernelSU v3.3.2 | 阶段 1.4 | 阶段 1 临时提权的 su 管理器（Oplus Root 一键提权后自动接管管理） |
| KernelSU v3.3.0 | 阶段 5 | 永久 Root 的管理器，须与 ksud、ksuinit、LKM `.ko` 同版本 3.3.0（阶段 1 用 v3.3.2 即可） |

## 未镜像的项（需要自行下载）

| 项 | 原因 | 去哪拿 + 校验 |
|---|---|---|
| **OPLUSBox 2.6.7** (`OPLUSBox-2.6.7.apk`) | 上游仓库 [daxiaamu/OPlusBox](https://github.com/daxiaamu/OPlusBox) **未声明开源许可**（License 为空，默认保留所有权利），本仓库不转发该 APK | [Release v2.6.7](https://github.com/daxiaamu/OPlusBox/releases/tag/v2.6.7) · 9,768,628 B · SHA-256 `da7ba1db3f94f0cceb3a9bc5b449a7d9ec2418289ffc7f024b4c88076c289183` |
| **ColorOS 16.0.8.310 官方整包** (`17382ffdf41a49d1a24518cc5a27f2ed.zip`, 9.29 GB) | OPPO 版权固件，且体积过大 | 按教程从 OPPO 官方 CDN 下载（需特定 UA）· MD5 `2b47024d72064fad93fd5a2886a3b458` |
| **ByteJuno 研究材料包**（`preload.so`、GBL 文件、`ksud`/`ksuinit`/LKM 等） | 由上游 [ByteJuno/OPPO-Pad-Mini-Root-Research](https://github.com/ByteJuno/OPPO-Pad-Mini-Root-Research) Release 托管 | [Release `research-2026-10-22-r1`](https://github.com/ByteJuno/OPPO-Pad-Mini-Root-Research/releases/tag/research-2026-10-22-r1) → `OPD2515-research-materials-20261022.zip` · SHA-256 `6683f799c89f91f63bb485fb0656a1919a63e20eb5ce29c8d7e0d72b5d0bb83b` |

## 许可与合规说明

- 本仓库镜像的 APK **未做任何修改**，各自遵循上游许可：Shizuku（Apache-2.0）、Oplus-Multi-Root（GPL-2.0）、KernelSU（GPL-3.0）。
- 对应源码请见上表上游项目链接；再分发时请保留原许可与本说明。
- 本仓库自身文档与脚本为 MIT（见 `LICENSE`）。如任何上游作者希望撤下镜像附件，请开 Issue，会立即移除。
