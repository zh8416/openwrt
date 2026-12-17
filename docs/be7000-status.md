# BE7000 a73 移植状态

本仓库基于 OpenWrt mainline（首次同步 `113edb8ac59c`）。内核基线为 **Linux 7.3.8**（vanilla stable + 自主迁移高通补丁，与 BeamWRT/ZWRT 同类做法），详见下文。

## 内核基线（7.3.8）—— 已验证可编译

- `KERNEL_PATCHVER:=7.3`，精确版本 7.3.8，SHA256 锁在 `target/linux/generic/kernel-7.3`；源码 `linux-7.3.8.tar.xz` 在 `dl/`。
- `make target/linux/prepare` 全量通过；generic 层 backport/pending 为空；qualcommbe 层补丁应用成功。
- **OpenWrt 私有内核符号补丁（commit `fd5ea80906`）**：`hack-7.3/911`（broadcast_uevent）、`hack-7.3/912`（uevent_next_seqnum 原型+实现）。这两个是 OpenWrt 私有符号，vanilla 7.3.8 没有，`gpio-button-hotplug` 依赖；不带则报 implicit declaration / modpost undefined。**教训：清 6.18 补丁时不能一刀切，OpenWrt 私有 hack 必须迁移。**
- **补丁 refresh（commit `366acb472e`）**：22 个从 6.18 迁来的 qualcommbe 补丁行号已刷新到 7.3.8 精确偏移，通过 CI 的 `Validate Refreshed Kernel Patches` 校验；7 个禁用补丁（`_disabled/`，BE7000 无关的 RDP433/PWM）与空目录 gitkeep 被 refresh 清理，可从 git 历史恢复。
- **`make target/linux/compile -j4` 成功（rc=0）**：vmlinux 80MB + 107 个 .ko；`gpio-button-hotplug` 单独重编 rc=0、.ko 正常产出；两个私有符号已进 Module.symvers。证明 7.3.8 迁移路线完整可行。
- `CPU_TYPE:=cortex-a73`，软件包架构 `aarch64_cortex-a73`。

## BE7000 机型层 —— DTS 与设备层均已落地

- 采用 OpenWrt 主线 PR #20604（`dima424658/openwrt-be7000`）的**主线风格 DTS**（719 行，基于原生 `ipq9574.dtsi` 节点体系，不依赖 ImmortalWRT 的 `ipq9574-common*.dtsi`），落地为 `target/linux/qualcommbe/dts/ipq9574-be7000.dts`。
- 相对 PR 原版做了两处 7.3.8 适配修复：
  1. 禁用 `0402-add-pwm-node` 补丁（7.3.8 内核已原生带 `pwm@1941010`，补丁导致节点重复）。
  2. 补入 `sdc_default_state` pinctrl 定义（dtsi 的 `sdhc_1` 引用该 label，PR 原版缺失）。
- **验证：gcc -E 预处理 + dtc 编译通过，生成 40KB dtb。** 这是机型层落地的关键前提。
- PR 原始 5 个设备层文件暂存于 `patches/be7000/mainline-pr20604/` 供参考。

### 镜像打包方案（已决策：短期 A、长期 B，单一变量可切换）

BE7000 用 `qcom,smem-part` 动态分区 + UBI（`bootargs root=/dev/ubiblock0_1`）。主线 PR #20604 写 `DEVICE_DTS_CONFIG := config@be7000`（未合并、仍是 draft、已落后主线，Flash 说明仅覆盖 initramfs tftp 启动，未证明 UBI sysupgrade 实机可用）；旧 fork 实机验证过的是 `config@al02-c6`（内核 `ipq9574-rdp449.dts` 的 ap-al02-c6 分区布局）。

决策：**短期默认 A（`config@al02-c6`）保证可启动，长期目标 B（`config@be7000`）对齐主线**。实现上把 FIT config 名集中为 `ipq95xx.mk` 顶部单一变量 `BE7000_DTS_CONFIG`，设备定义引用它；切换只需一条命令：

```sh
make BE7000_DTS_CONFIG=config@be7000 ...
```

已确认机制安全：`DEVICE_DTS_CONFIG` 仅作为 FIT 的 `-c` config 节点名（image-commands.mk:456），不参与 DTS 文件选择；DTS 由设备定义里显式 `DEVICE_DTS := ipq9574-be7000` 锁定，两者解耦。

设备层已增量合入构建树（不覆盖主线现有设备）：
- `ipq95xx.mk`：新增 `Device/xiaomi_be7000`（FitImage + UbiFit，128k/2048，32MB 镜像）。
- `02_network`：`xiaomi,be7000` → lan2/3/4 + wan=lan1。
- `platform.sh`：`xiaomi,be7000` → `nand_do_upgrade`。
- `01_leds`：新建，仅含 `xiaomi,be7000` 的 WAN LED。

验证计划：分别编 A/B 两版 initramfs itb，真机 U-Boot 下 `tftpboot` + `bootm` 观察 `config@be7000` 能否被 U-Boot 匹配（只进 RAM，不刷 sysupgrade）；B 通过后再切默认并产出正式 sysupgrade。

## 用户态（与内核版本无关）

- 双频/三频切换采用 zh8416/immortalwrt 版（`owrt-ZHrgb-a73`），独立包 `package/custom/luci-app-be7000-radio`，两模式、需重启。
- `ipq-wifi` 含 `xiaomi_be7000` 板卡定义；caldata 含 BE7000 ART 偏移。

## GitHub Actions 编译工作流（2026-12-17）

- 设备层 commit `82d109e0be` 触发的 Build Kernel（run `50050873926`）失败，两个独立 job：
  1. Validate Refreshed Kernel Patches — 22 个补丁行号过时 → commit `366acb472e` refresh 修复。
  2. Build qualcommbe/ipq95xx — `broadcast_uevent` implicit declaration → commit `fd5ea80906` 私有符号补丁修复。
- 两修复已 push（main: `82d109e0be` → `366acb472e` → `fd5ea80906`），下一次 push/重跑应转绿。CI 与本地服务器是两套独立流程。

## 下一步

1. 全量 `make -j4` 产出 A 版（默认 `config@al02-c6`）sysupgrade + initramfs itb。
2. 用变量覆盖编 B 版（`config@be7000`）initramfs itb，核对两版 FIT config 名。
3. 真机 tftpboot 验证 FIT config 匹配（只进 RAM，不刷机）；B 通过后把 `BE7000_DTS_CONFIG` 默认切到 `config@be7000`。
4. 按主线 ath12k 补丁顺序重放 301/305/911，验证 Wi-Fi 与双频切换。
5. 功能稳定后向主线提交更新版 PR（替代落后的 #20604），并评估 BeamWRT 的 MLO 第三模式与免重启切换。
