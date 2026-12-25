# Kalkulator LIDAP iOS v1.0 (buat ESign)

SwiftUI native, bundle id `com.lidap.kalkulator`, iOS 15+.

## Cara dapat IPA
IPA dibuild di macOS + Xcode (GitHub Actions):
1. Upload isi folder ini ke repo GitHub (termasuk `.github`), branch `kalkulator` atau main.
2. Tab Actions -> workflow "Build IPA Kalkulator" -> Run workflow.
3. Download artifact `KALKULATOR-ipa-unsigned` -> isinya `KALKULATOR.ipa` (unsigned).
4. Sign pakai ESign (sertifikat sendiri), lalu install.

Catatan: IPA unsigned tidak bisa langsung install tanpa disign di ESign.
