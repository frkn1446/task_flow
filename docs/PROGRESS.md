# task_flow — İlerleme (PROGRESS)

> Claude Code her alt faz sonunda günceller. En yeni rapor en üstte.

## Şu an
- **Faz:** 0 — Temel
- **Alt faz:** 0.1 — Proje iskeleti
- **Sıradaki adım:** 0.1.3
- **Genel ilerleme:** —
- **Son güncelleme:** 2026-11-30 (0.1 sürüyor)

## Ortam (2026-11-30 ölçüldü)
| Bileşen | Sürüm |
|---|---|
| Flutter | 3.50.1 stable (framework ae9b586f34, 2026-11-18; engine 4d35714800) — kullanıcı dizinindeki mevcut kurulum |
| Dart | 3.14.0 stable |
| Java | OpenJDK 21.0.8 (Android Studio JBR) |
| Android SDK (compile/target/min) | 36 / 36 / 31 — SDK 36.1.0, build-tools 36.1.0, emülatör 37.3.10.0; lisanslar kabul edilmiş |
| Emülatör | Android 16 (API 36) — `task_flow_telefon` (çalışıyor, `emulator-5554`), `task_flow_tablet`; imaj `system-images;android-36;google_apis;x86_64`; WHPX hızlandırma |
| adb | 1.0.41 |
| Patrol CLI | 4.10.0 |
| Windows / Visual Studio | Windows 11 Pro 26H2 (10.0.26300) / VS Build Tools 2022 17.14.35, Windows 10 SDK 10.0.26100.0 |
| Git | 2.55.0.windows.1 |
| `flutter doctor -v` | Sorun yok (No issues found) |

## Paket gerekçeleri
> Sürümler `pubspec.lock`'taki çözülmüş sürümlerdir (2026-11-30). DECISIONS C1: özellik paketleri ilk kullanıldıkları adımda eklenir.

| Paket | Sürüm | Neden | Ağ kullanıyor mu | Eklendiği adım |
|---|---|---|---|---|
| material_ui | 1.11.1 | Flutter 3.50'de Material bileşenleri ayrı pakette (`flutter create` varsayılanı) | Hayır | 0.1.1 |
| flutter_riverpod | 3.5.0 | Durum yönetimi (K R4) | Hayır | 0.1.2 |
| riverpod_annotation / riverpod_generator | 4.0.8 / 4.0.10 | Riverpod 3 kod üretimi (K R4) | Hayır | 0.1.2 |
| drift / drift_dev | 2.35.4 / 2.35.3 | SQLite ORM, migration, şema dökümü (K R5) | Hayır | 0.1.2 |
| drift_flutter | 0.3.1 | Drift'in Flutter'da veritabanı açma/izolat paylaşımı yardımcıları | Hayır (çalışma zamanı) | 0.1.2 |
| sqlite3 (geçişli) | 3.9.2 | Drift'in SQLite bağlayıcısı. **Not:** derleme sırasında (build hook) GitHub'dan önceden derlenmiş SQLite ikilisini indirir; ikililer pakette sabitlenmiş sha256 ile doğrulanır. Uygulama çalışırken ağ kullanılmaz. İnternetsiz derleme gerekirse hook ayarıyla kaynaktan derlemeye geçilebilir. | Yalnızca derleme anında | 0.1.2 |
| go_router | 18.1.4 | Yönlendirme, StatefulShellRoute, derin bağlantı (K R6) | Hayır | 0.1.2 |
| freezed / freezed_annotation | 4.0.3 / 3.1.0 | Değişmez modeller (K R7) | Hayır | 0.1.2 |
| json_serializable / json_annotation | 6.15.2 / 4.12.0 | JSON alanları (tekrar kuralı, ayarlar, yedek) | Hayır | 0.1.2 |
| uuid | 4.6.0 | UUID v7 kimlikler (M §1) | Hayır | 0.1.2 |
| intl / flutter_localizations | 0.20.3 / SDK | Türkçe tarih/sayı biçimi, ARB (K R10) | Hayır | 0.1.2 |
| path_provider / path | 2.1.6 / 1.9.1 | DB, ekler, günlük ve yedek klasörleri | Hayır | 0.1.2 |
| build_runner | 2.17.1 | Kod üretimi | Hayır (yalnız geliştirme) | 0.1.2 |
| mocktail | 1.0.5 | Testlerde sahte nesneler | Hayır (yalnız test) | 0.1.2 |
| very_good_analysis | 11.0.0 | Lint (K S6). `public_member_api_docs` kapalı: uygulama, yayımlanan paket değil | Hayır (yalnız geliştirme) | 0.1.2 |

**Kaldırılan:** `flutter_lints` (yerine very_good_analysis), `cupertino_icons` (kullanılmıyor).

## Rapor geçmişi
_(henüz rapor yok)_
