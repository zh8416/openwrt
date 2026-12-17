# BE7000 a73 移植状态

本仓库基于 OpenWrt mainline 基线（首次同步提交 `113edb8ac59c`，Linux 6.18）。

## 已落地

- `target/linux/qualcommbe` 的 `CPU_TYPE` 已由 `cortex-a53` 改为 `cortex-a73`，软件包架构随之为 `aarch64_cortex-a73`。
- 双频/三频切换采用 **zh8416/immortalwrt 版本**（`owrt-ZHrgb-a73` 保留实现），移植为独立包 `package/custom/luci-app-be7000-radio`。
- 该实现是“双频 4x4 / 三频双 2x2”两模式，切换需重启；校准块、ath12k 模块参数、SSID 迁移和回切逻辑都在设备侧脚本中完成。

## 暂未启用

- BE7000 DTS、ath12k 模式补丁、board.bin 与 caldata 适配文件放在 `patches/be7000/`，尚未挂入主线构建。
- 原因：主线 `ipq9574.dtsi` 与 ImmortalWRT 的 `ipq9574-common*.dtsi` 不同，且 ath12k 补丁序号不同；需要逐补丁验证后再启用，避免把不可编译状态提交进主线分支。

## 下一阶段

1. 将 `patches/be7000/` 中的 DTS 适配到主线 `ipq9574.dtsi`。
2. 按主线 ath12k 补丁顺序重放 301/305/911 及必要依赖，运行 `make package/kernel/mac80211/prepare`。
3. 在 `ipq95xx.mk` 中启用 `xiaomi_be7000` 设备，生成首版 a73 sysupgrade。
4. 功能稳定后，再评估是否引入 BeamWRT 的 MLO 第三模式与免重启切换。
