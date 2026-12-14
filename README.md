# Vibrator ingres (POCO F4 GT / Redmi K50G)

Getar yang dipakai di ROM kingD2N untuk **ingres** (Snapdragon 8 Gen 1, SM8450), dikumpulkan jadi satu source supaya bisa dipakai di ROM lain.

## Isi

| Folder | Isi |
|---|---|
| `aidl/`, `effect/` | HAL vibrator QTI (`vendor.qti.hardware.vibrator.service`). Sama persis dengan LineageOS `android_vendor_qcom_opensource_vibrator` branch `lineage-24.0` (commit `d07eecb`) yang dipakai ROM kita, lengkap dengan riwayat commit aslinya |
| `ingres/vibrator-ingres.mk` | Pasang HAL, `excluded-input-devices.xml`, dan overlay 3 level getar |
| `ingres/overlay/` | Overlay Setelan: kekuatan getar 3 level (rendah, sedang, tinggi) |
| `patches/frameworks_base/` | Tambalan getar sistem dari ROM RROS kita |
| `patches/launcher3/` | Gestur geser ke atas ke gelembung aplikasi, dengan getar yang tidak nyangkut |

## Pasang di ROM dari source (Android 17)

**1. Local manifest.** Source ini menggantikan `vendor/qcom/opensource/vibrator` bawaan ROM:

```xml
<remote name="d2n" fetch="https://github.com/kingD2N" />

<remove-project name="LineageOS/android_vendor_qcom_opensource_vibrator" />
<project name="Vibrator_ingres" path="vendor/qcom/opensource/vibrator" remote="d2n" revision="main" />
```

Kalau nama project vibrator di manifest ROM berbeda, sesuaikan `remove-project`. Kalau ROM tidak punya project itu, hapus baris `remove-project`.

**2. device.mk:**

```make
$(call inherit-product, vendor/qcom/opensource/vibrator/ingres/vibrator-ingres.mk)
```

Kalau device tree sudah memasang `vendor.qti.hardware.vibrator.service` (seperti sm8450-common LineageOS), baris lamanya boleh tetap ada.

**3. Sepolicy dan kernel.** Label SELinux HAL ini (`hal_vibrator_default`) ada di `device/qcom/sepolicy_vndr`, yang sudah dipakai ROM berbasis LineageOS. Driver getar (haptics) sudah ada di kernel ingres stok, LineageOS, maupun MIX.

**4. Cek setelah flash.**

```
getprop init.svc.vendor.qti.vibrator
```

Hasilnya harus `running`. Di Setelan > Suara & getaran > Getaran & haptik, kekuatan getar tampil sebagai slider 3 level.

## Tambalan getar (opsional)

Pasang dari root source ROM. Cek dulu dengan `--check`; kalau tidak ada pesan error, jalankan tanpa `--check`.

```
V=vendor/qcom/opensource/vibrator/patches
git -C frameworks/base apply --check $V/frameworks_base/0006-SystemUI-volume-slider-haptics-smoother.patch
```

| Tambalan | Hasil | Syarat |
|---|---|---|
| `0005-EdgeEffect-scroll-haptic-once` | Getar ujung daftar cukup sekali per sentuhan ujung | ROM dengan fitur getar scroll `rr_scroll_haptics` (ResurrectedRemix) |
| `0006-SystemUI-volume-slider-haptics-smoother` | Getar slider volume lebih halus, tidak beruntun | SystemUI Android 16/17 |
| `0007-volume-key-haptic-once` | Tombol volume getar sekali tiap ditekan; slider volume tanpa getar (bisa dinyalakan lagi lewat `rr_volume_tick`) | ROM dengan setelan `rr_volume_tick` (ResurrectedRemix) |
| `launcher3/0001-overview-gesture-app-bubble` | Geser ke atas melewati batas di Recents membuka aplikasi sebagai gelembung; getarnya tidak nyangkut | Launcher3 dengan pilihan aksi gestur `cr_arrays` (crDroid/RR) |

Untuk Launcher3, ganti `frameworks/base` dengan `packages/apps/Launcher3`.

## ROM port atau tanpa source

Source ini hanya untuk ROM yang dibuild dari source. ROM port (misalnya HyperOS) memakai HAL getar dari vendornya sendiri, dan tambalan framework tidak bisa dipasang di sana.

## Lisensi dan kredit

- HAL (`aidl/`, `effect/`, `excluded-input-devices.xml`): BSD-3-Clause dan BSD-3-Clause-Clear dari The Linux Foundation dan Qualcomm Innovation Center, sesuai header di tiap file. Perubahan LineageOS: Apache-2.0.
- `ingres/` dan `patches/`: Apache-2.0, oleh kingD2N.
- Kredit: Qualcomm / CodeLinaro, The LineageOS Project, ResurrectedRemix (fitur getar scroll dan `rr_volume_tick`), crDroid (aksi gestur Launcher3).
