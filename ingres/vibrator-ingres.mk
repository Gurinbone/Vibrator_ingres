#
# Copyright (C) 2026 kingD2N
#
# SPDX-License-Identifier: Apache-2.0
#

# Vibrator ingres (POCO F4 GT / Redmi K50G), sama dengan yang dipakai ROM kingD2N:
#   - HAL vibrator QTI (vendor.qti.hardware.vibrator.service)
#   - excluded-input-devices.xml
#   - overlay Setelan: kekuatan getar 3 level
#
# Pakai di device.mk:
#   $(call inherit-product, vendor/qcom/opensource/vibrator/ingres/vibrator-ingres.mk)
#
# HapticsPolicy.xml sengaja tidak dipasang (ROM kingD2N juga tidak memasangnya),
# jadi HAL memakai pengaturan bawaannya.

PRODUCT_PACKAGES += \
    vendor.qti.hardware.vibrator.service \
    VibratorIngresSettings

PRODUCT_COPY_FILES += \
    vendor/qcom/opensource/vibrator/excluded-input-devices.xml:$(TARGET_COPY_OUT_VENDOR)/etc/excluded-input-devices.xml
