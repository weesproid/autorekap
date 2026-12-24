# Cara dapat IPA AUTO REKAP v1.0 (buat ESign)

IPA final WAJIB dibuild di macOS + Xcode, tidak bisa di Linux/Windows. Project ini sudah siap:

1. Buat repo GitHub baru, upload semua isi folder ini (termasuk folder `.github`).
2. Buka tab **Actions** -> workflow **Build IPA** -> **Run workflow** (atau push ke branch main).
3. Tunggu selesai, download artifact **AUTO-REKAP-ipa-unsigned** -> isinya `AUTO-REKAP.ipa` (unsigned).
4. Sign IPA itu pakai **ESign** (sertifikat kamu sendiri), lalu install.

Bundle ID: `com.lidap.autorekap` | Versi: 1.0 (1)
Catatan: IPA unsigned TIDAK bisa langsung install tanpa disign. Buat App Store perlu Apple Developer account + signing resmi.
