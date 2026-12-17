# BE7000 a73 移植状态

本仓库基于 OpenWrt mainline（首次同步 `113edb8ac59c`）。内核基线为 **Linux 7.3.8**（vanilla stable + 自主迁移高通补丁，与 BeamWRT/ZWRT 同类做法），详见下文。

## 内核基线（7.3.8）—— 已验证可编译

- `KERNEL_PATCHVER:=7.3`，精确版本 7.3.8，SHA256 锁在 `target/linux/generic/kernel-7.3`；源码 `linux-7.3.8.tar.xz` 在 `dl/`。
- `make target/linux/prepare` 全量通过；generic 层 backport/hack/pending 全清（7.3.8 原生含 upstream 特性）；qualcommbe 层 69 个补丁应用成功，7 个禁用（`patches-7.3/_disabled/`，均为 BE7000 无关的参考板/PWM）。
- **`make target/linux/compile -j4` 成功（rc=0）**：vmlinux 80MB + 107 个 .ko，零错误。证明 7.3.8 迁移路线完整可行。
- `CPU_TYPE:=cortex-a73`，软件包架构 `aarch64_cortex-a73`。

## BE7000 机型层 —— DTS 已验证可编译，镜像方案待定

- 采用 OpenWrt 主线 PR #20604（`dima424658/openwrt-be7000`）的**主线风格 DTS**（719 行，基于原生 `ipq9574.dtsi` 节点体系，不依赖 ImmortalWRT 的 `ipq9574-common*.dtsi`），落地为 `target/linux/qualcommbe/dts/ipq9574-be7000.dts`。
- 相对 PR 原版做了两处 7.3.8 适配修复：
  1. 禁用 `0402-add-pwm-node` 补丁（7.3.8 内核已原生带 `pwm@1941010`，补丁导致节点重复）。
  2. 补入 `sdc_default_state` pinctrl 定义（dtsi 的 `sdhc_1` 引用该 label，PR 原版缺失）。
- **验证：gcc -E 预处理 + dtc 编译通过，生成 40KB dtb。** 这是机型层落地的关键前提。
- PR 原始 5 个设备层文件暂存于 `patches/be7000/mainline-pr20604/` 供参考。

### 待定决策点（镜像打包方案）

BE7000 用 `qcom,smem-part` 动态分区 + UBI（`bootargs root=/dev/ubiblock0_1`）。PR #20604 写 `DEVICE_DTS_CONFIG := config@be7000`，但已实机验证的旧 fork 用的是 `config@al02-c6`（对应内核 `ipq9574-rdp449.dts` 的 ap-al02-c6 分区布局）。两者不一致，且 PR 未合并、已落后主线。故设备定义（ipq95xx.mk / 02_network / platform.sh / 01_leds）**暂不写入构建树**，待确认 UBI layout 后落地，避免产出错误固件。

## 用户态（与内核版本无关）

- 双频/三频切换采用 zh8416/immortalwrt 版（`owrt-ZHrgb-a73`），独立包 `package/custom/luci-app-be7000-radio`，两模式、需重启。
- `ipq-wifi` 含 `xiaomi_be7000` 板卡定义；caldata 含 BE7000 ART 偏移。

## 下一步

1. 确认 BE7000 的 UBI layout（`config@al02-c6` vs `config@be7000`），跑通 UBI 镜像打包。
2. 增量合并设备层（不覆盖主线现有设备）：ipq95xx.mk Device、02_network 网口、platform.sh NAND 升级、01_leds。
3. 按主线 ath12k 补丁顺序重放 301/305/911，验证 Wi-Fi 与双频切换。
4. 首次产出 a73 sysupgrade 并实机验证。
5. 功能稳定后再评估 BeamWRT 的 MLO 第三模式与免重启切换。
