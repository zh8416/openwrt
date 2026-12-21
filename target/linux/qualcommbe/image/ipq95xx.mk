DTS_DIR := $(DTS_DIR)/qcom

# Xiaomi BE7000 FIT config aliases.
# The third-party U-Boot config_select() walks a machid-derived candidate
# list and boots the first config name it finds in the FIT.  The real board
# has been observed reporting both AL02_C6 and AL02_C1 style candidate sets,
# so ship all aliases (same kernel+fdt) to match whichever one it asks for.
# This mirrors the known-good BeamWRT 1.6.8 kernel.its.
BE7000_DTS_CONFIG ?= config@al02-c6 config@al02-c1 config-al02-c1 config@rdp418 config-rdp418

define Device/8devices_kiwi-dvk
	$(call Device/FitImage)
	$(call Device/EmmcImage)
	DEVICE_VENDOR := 8devices
	DEVICE_MODEL := Kiwi-DVK
	DEVICE_DTS_CONFIG := config@8dev-kiwi
	SOC := ipq9570
	DEVICE_PACKAGES := kmod-ath12k ath12k-firmware-qcn9274 \
		ipq-wifi-8devices_kiwi f2fsck mkf2fs kmod-sfp \
		kmod-phy-maxlinear kmod-phy-realtek rtl826x-firmware
	IMAGE/factory.bin := qsdk-ipq-factory-nor
endef
TARGET_DEVICES += 8devices_kiwi-dvk

define Device/askey_sbe1v1k
	$(call Device/FitImage)
	$(call Device/EmmcImage)
	DEVICE_VENDOR := Askey
	DEVICE_MODEL := SBE1V1K
	DEVICE_ALT0_VENDOR := Askey
	DEVICE_ALT0_MODEL := RTQ7300T
	DEVICE_ALT1_VENDOR := Spectrum
	DEVICE_ALT1_MODEL := SBE1V1K
	DEVICE_ALT2_VENDOR := Askey
	DEVICE_ALT2_MODEL := EBE1V1K
	DEVICE_ALT3_VENDOR := Spectrum
	DEVICE_ALT3_MODEL := EBE1V1K
	DEVICE_DTS_CONFIG := config@rtq7300t-rev0
	KERNEL_LOADADDR := 0x42200000
	SOC := ipq9570
	DEVICE_PACKAGES := ath12k-firmware-qcn9274 f2fsck ipq-wifi-askey_sbe1v1k kmod-ath12k \
		kmod-hwmon-pwmfan kmod-leds-pwm kmod-phy-realtek mkf2fs rtl826x-firmware
endef
TARGET_DEVICES += askey_sbe1v1k

define Device/linksys_ln6001
	$(call Device/FitImage)
	DEVICE_VENDOR := Linksys
	DEVICE_MODEL := LN6001
	DEVICE_DTS := ipq9554-linksys-ln6001
	SOC := ipq9554
	DEVICE_PACKAGES += bluetooth-uart kmod-leds-pwm kmod-fs-f2fs mkf2fs f2fsck
	IMAGE/sysupgrade.bin/squashfs := append-rootfs | pad-to 64k | \
		check-size 128m | sysupgrade-tar rootfs=$$$$@ | append-metadata
endef
TARGET_DEVICES += linksys_ln6001

define Device/qcom_rdp433
	$(call Device/FitImageLzma)
	DEVICE_VENDOR := Qualcomm Technologies, Inc.
	DEVICE_MODEL := RDP433
	DEVICE_VARIANT := AP-AL02-C4
	BOARD_NAME := ap-al02.1-c4
	DEVICE_DTS_CONFIG := config@rdp433
	DEVICE_DTS_DIR := $(DTS_DIR)
	SOC := ipq9574
	KERNEL_INSTALL := 1
	KERNEL_SIZE := 6096k
	IMAGE_SIZE := 25344k
	IMAGE/sysupgrade.bin := append-kernel | pad-to 64k | append-rootfs | pad-rootfs | check-size | append-metadata
endef
TARGET_DEVICES += qcom_rdp433

define Device/xiaomi_be7000
	$(call Device/FitImage)
	$(call Device/UbiFit)
	DEVICE_VENDOR := Xiaomi
	DEVICE_MODEL := BE7000
	DEVICE_DTS := ipq9574-be7000
	DEVICE_DTS_CONFIG := $(BE7000_DTS_CONFIG)
	# Align with known-good BeamWRT 1.6.8 UBI layout:
	#   kernel(0) / rootfs(1) / rootfs_data(2), root on ubiblock0_1.
	# No debuglog volume, so rootfs is vol1.
	DEVICE_FIT_BOOTARGS := ubi.mtd=rootfs ubi.block=0,rootfs root=/dev/ubiblock0_1 clk_ignore_unused loglevel=8
	BLOCKSIZE := 128k
	PAGESIZE := 2048
	SOC := ipq9574
	# Linux 7.3 kernel ITB is ~6180k (vs 6.18's ~5900k); raise the packaging
	# check-size ceiling. UBI kernel volume is auto-sized to the image, so this
	# only affects the build-time guard, not the on-flash partition layout.
	KERNEL_SIZE := 6400k
	IMAGE_SIZE := 32116k
	DEVICE_PACKAGES := kmod-ath11k-ahb ath11k-firmware-ipq9574 kmod-ath12k ath12k-firmware-qcn9274 ipq-wifi-xiaomi_be7000
	IMAGE/sysupgrade.bin := append-kernel | pad-to 64k | append-rootfs | pad-rootfs | check-size | append-metadata
endef
TARGET_DEVICES += xiaomi_be7000
