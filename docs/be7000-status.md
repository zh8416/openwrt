# BE7000 a73 移植状态

本仓库基于 OpenWrt mainline（首次同步 `113edb8ac59c`）。用户已决策放弃 6.18 LTS，切换到 Linux 7.3.8 内核（与 BeamWRT/ZWRT 相同的 vanilla 内核 + 自适配路线），以便后续获得更完整的 Wi-Fi 7 / ath12k 能力。

## 内核基线（7.3.8）

- `KERNEL_PATCHVER:=7.3`（`target/linux/qualcommbe/Makefile`），精确版本 7.3.8，SHA256 已写入 `target/linux/generic/kernel-7.3`。
- 内核源码 `linux-7.3.8.tar.xz` 已放入 `dl/`（构建期可自动下载校验）。
- 已通过 `make target/linux/prepare` 全量补丁验证：7.3.8 原生包含大部分 upstream 特性，因此 generic 层 backport/hack/pending 三个目录清空（无需 6.18 时代的 610 个前瞻补丁）。
- qualcommbe 层 76 个高通驱动补丁中，70 个在 7.3.8 上干净应用；6 个被禁用并移入 `patches-7.3/_disabled/`（均为 BE7000 无关：RDP433 参考板 DTS ×3、IPQ6018 PWM ×3）。
- BE7000 必需的 QCA8084 PHY / PCS / PPE / EDMA / NSSNOC 时钟补丁全部保留并应用成功。

## 已落地（与内核版本无关的用户态部分）

- `target/linux/qualcommbe/Makefile` 的 `CPU_TYPE` 为 `cortex-a73`，软件包架构 `aarch64_cortex-a73`。
- 双频/三频切换采用 zh8416/immortalwrt 版本（`owrt-ZHrgb-a73`），独立包 `package/custom/luci-app-be7000-radio`，两模式、需重启，校准/模块参数/SSID 迁移/回切逻辑完整。
- `ipq-wifi` 含 `xiaomi_be7000` 板卡定义；caldata 含 BE7000 ART 偏移。

## 待完成

1. `config-7.3`（从 6.18 复制）需在完整工具链就绪后跑 `make target/linux/compile`，收敛不兼容的 config 符号与驱动编译错误。
2. BE7000 机型层尚未启用：`patches/be7000/dts/ipq9554-be7000.dts` 依赖旧 fork 的 `ipq9574-common*.dtsi`，需适配主线 7.3 的 `ipq9574.dtsi`，再在 `ipq95xx.mk` 启用 `xiaomi_be7000`。
3. ath12k 三模式/双射频补丁（BeamWRT 的 308-315 思路）作为增强目标，按用户要求后续评估；当前先保留 zh8416 两模式实现。
4. 首次产出 a73 sysupgrade 并实机验证。
