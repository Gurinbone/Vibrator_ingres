# Vibrator ingres (POCO F4 GT / Redmi K50G) — AxionOS `ax`

Fork dari [kingD2N/Vibrator_ingres](https://github.com/kingD2N/Vibrator_ingres), disesuaikan untuk **AxionOS** (berbasis LineageOS `lineage-23.2` / Android 16).

## Isi

| Folder | Isi |
|---|---|
| `aidl/`, `effect/` | HAL vibrator QTI (`vendor.qti.hardware.vibrator.service`) berbasis LineageOS `lineage-24.0` (`d07eecb`). |
| `ingres/vibrator-ingres.mk` | Opsional: memasang HAL, `excluded-input-devices.xml`, dan overlay 3 level getar (`VibratorIngresSettings`). |
| `patches/frameworks_base/` | Patch haptics yang sudah diadaptasi untuk AOSPA (tanpa dependensi setting RR/crDroid). |
| `patches/apply-patches.sh` | Script idempoten untuk menerapkan/mengecek patch setelah `repo sync` baru. |

## Pasang di AxionOS (LineageOS `lineage-23.2`)

### 1. Local manifest
Tambahkan ke `.repo/local_manifests/vibrator.xml` untuk mengganti `vendor/qcom/opensource/vibrator` bawaan LineageOS/AxionOS:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remove-project name="LineageOS/android_vendor_qcom_opensource_vibrator" />
  <project path="vendor/qcom/opensource/vibrator" name="Gurinbone/Vibrator_ingres" remote="github" revision="ax" />
</manifest>
```

*(Jika manifest ROM Anda tidak mendefinisikan `remote="github"`, tambahkan `<remote name="github" fetch="https://github.com" />`.)*

### 2. Device tree (`device.mk`) — opsional
Jika `device/xiaomi/sm8450-common/common.mk` Anda sudah menyertakan `vendor.qti.hardware.vibrator.service`, `excluded-input-devices.xml`, dan overlay `SettingsResXiaomi` (`config_vibration_supported_intensity_levels = 3`), Anda **tidak perlu** menambah baris apa pun di `device.mk`.

Jika belum, tambahkan:

```make
$(call inherit-product, vendor/qcom/opensource/vibrator/ingres/vibrator-ingres.mk)
```

### 3. Terapkan patch `frameworks/base` (opsional)
Jalankan dari root source ROM setelah `repo sync`:

```bash
# Dry-run terlebih dahulu
bash vendor/qcom/opensource/vibrator/patches/apply-patches.sh --check

# Rekomendasi default (0005 scroll/edge 1x + 0006 slider halus + 0007 getar tombol volume 1x)
bash vendor/qcom/opensource/vibrator/patches/apply-patches.sh
```

Opsi mode lain:
- `--slider-only`: hanya `0006` (getar slider volume lebih halus).
- `--disable-slider`: `0005` + `0007` + `0008` (perilaku seperti kingD2N: scroll 1x, tombol volume 1x, slider volume tanpa getar secara bawaan).
- `--all`: `0005` + `0006` + `0007` + `0008`.

| Patch | Efek | Catatan |
|---|---|---|
| `0005-EdgeEffect-scroll-haptic-once.patch` | 1x getar saat scroll mentok ujung daftar (`400 ms` cooldown per ujung, `150 ms` antar ujung) | Di-port untuk AOSPA (`EdgeEffect.java`, `HapticFeedbackConstants.SCROLL_LIMIT` via `Activity` decorView + fallback `Vibrator`). Bisa dimatikan via `adb shell settings put system scroll_haptics 0`. |
| `0006-SystemUI-volume-slider-haptics-smoother.patch` | Getar slider volume lebih lembut & diberi jeda `40–60 ms` | Langsung dari upstream, terverifikasi di PredatorOS A17. |
| `0007-volume-key-haptic-once.patch` | 1x getar `KEYBOARD_TAP` saat tombol fisik volume ditekan (layar menyala, tidak berulang saat ditahan) | Diadaptasi dari upstream (hanya `PhoneWindowManager.java`, tanpa `rr_volume_tick`). |
| `0008-SystemUI-disable-volume-slider-haptics.patch` | Mematikan getar slider panel & dialog volume secara bawaan (`Haptics.Disabled`) | Tanpa dependensi RR. Bisa dinyalakan lagi saat runtime via `adb shell settings put system volume_slider_haptics 1`. |

> **Perbedaan dari branch `main` (upstream):**
> - `aidl/VibratorOL/Vibrator.cpp` diperbaiki untuk clang Android 16 (`-Werror`): menghapus `primitiveDuration` yang tidak terpakai dan merapikan indentasi blok `if (Offload.mEnabled == 1)`.
> - `0005-EdgeEffect-scroll-haptic-once.patch` ditulis ulang tanpa dependensi `rr_scroll_haptics` (ResurrectedRemix).
> - `0007` & `0008` diadaptasi untuk AxionOS `lineage-23.2` tanpa dependensi `rr_volume_*`.
> - `launcher3/0001-overview-gesture-app-bubble.patch` dihapus karena bergantung pada fitur freeform overview gesture crDroid/RR (`res/values/cr_arrays.xml`, `mFreeformVibrateRunnable`) yang tidak ada di AxionOS `Launcher3QuickStep`.

### 4. Cek setelah flash

```bash
adb shell getprop init.svc.vendor.qti.vibrator
```

Hasilnya harus `running`. Di *Setelan > Suara & getaran > Getaran & haptik*, kekuatan getar tampil sebagai slider 3 level.

## Lisensi dan kredit
- HAL (`aidl/`, `effect/`, `excluded-input-devices.xml`): BSD-3-Clause / BSD-3-Clause-Clear (Linux Foundation / Qualcomm Innovation Center); perubahan LineageOS: Apache-2.0.
- `ingres/` dan `patches/`: Apache-2.0, oleh [kingD2N](https://github.com/kingD2N) (diadaptasi untuk AOSPA `calcite` oleh Gurinbone).
