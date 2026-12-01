# task_flow

## English

**task_flow** is a personal planner that tracks projects step by step, brings your daily routines in front of you automatically, tells you "do this now" when you have a free moment, and measures time and progress.

> Status: early development (Phase 0 – foundation). Android (phone + tablet) first, then Windows, later sync and web. No iOS/macOS.

### Features (planned)
- Sequential and parallel projects with step-by-step tracking
- Daily routines (single, chain, workout) that appear on "Today" automatically
- "What should I do now?" suggestion engine based on available time, energy and context
- "If time allows" pools for backlog-style lists (needs, hobbies)
- Timer, time budget, pace and streak tracking
- 5 hand-tuned themes, each in light and dark

### Themes
| Sade | Belge | Akış | Pastel | Gece |
|---|---|---|---|---|
| ![Sade](docs/screenshots/kit/genel_sade.png) | ![Belge](docs/screenshots/kit/genel_belge.png) | ![Akış](docs/screenshots/kit/genel_akis.png) | ![Pastel](docs/screenshots/kit/genel_pastel.png) | ![Gece](docs/screenshots/kit/genel_gece.png) |

### Tech stack
Flutter · Riverpod 3 (+ generator) · Drift (SQLite) · freezed · go_router · fl_chart · Patrol for end-to-end tests · `very_good_analysis` lints.

### Architecture
Feature-first layers. All calculation engines (recurrence, project flow, today builder, budget, pace, streak, timer, suggestions…) live in `lib/core/engines/` as **pure Dart** with an injected `Clock` and 100% line coverage. Persistent dates are UTC epoch ms; day logic uses a logical date with a configurable day boundary. UI strings live in ARB files.

### Offline-first
The app never talks to the network: no analytics, no crash reporting, no remote fonts. The Android release manifest has no `INTERNET` permission, and a check in the test suite enforces it. Fonts are bundled.

### How it is built
Development is a loop between **Claude Code** (implements one sub-phase at a time, with tests) and a human **auditor** who reviews each sub-phase report and approves the next. Decisions are recorded in `docs/DECISIONS.md`; the work list is `docs/ROADMAP.md`.

### License
MIT — see [LICENSE](LICENSE).

---

## Türkçe

**task_flow**, projeleri adım adım takip eden, rutinleri her gün otomatik önüne getiren, boş anında "şimdi şunu yap" diyen ve zamanı ile ilerlemeyi ölçen kişisel bir planlayıcıdır.

> Durum: erken geliştirme (Faz 0 – temel). Önce Android (telefon + tablet), sonra Windows, ardından senkron ve web. iOS/macOS yok.

### Özellikler (planlanan)
- Sıralı ve paralel projeler, adım adım takip
- Günlük rutinler (tekli, zincir, spor); "Bugün"de otomatik görünür
- Boş zaman, enerji ve bağlama göre "Şimdi ne yapsam?" önerisi
- "Vakit kalırsa" havuzları (gereklilikler, hobiler)
- Zamanlayıcı, süre bütçesi, tempo ve seri takibi
- Her biri açık ve koyu olan 5 özenli tema

### Teknoloji
Flutter · Riverpod 3 · Drift (SQLite) · freezed · go_router · fl_chart · Patrol · `very_good_analysis`.

### Mimari
Özellik odaklı katmanlar. Tüm hesaplama motorları `lib/core/engines/` altında **saf Dart**'tır; saat enjekte edilir, satır kapsamı %100'dür. Kalıcı tarihler UTC epoch ms'dir; gün hesapları mantıksal tarihle yapılır. Arayüz metinleri ARB dosyalarındadır.

### Çevrimdışı ilke
Uygulama çalışırken ağa hiç bağlanmaz: analitik, crash reporting, uzak font yok. Android release manifestinde `INTERNET` izni yoktur; testler bunu doğrular. Fontlar pakete gömülüdür.

### Geliştirme süreci
Geliştirme, her seferinde bir alt fazı testleriyle uygulayan **Claude Code** ile her alt faz raporunu inceleyip sonrakini onaylayan bir **denetçi** arasındaki döngüyle yürür. Kararlar `docs/DECISIONS.md`'de, iş listesi `docs/ROADMAP.md`'dedir.

### Lisans
MIT — bkz. [LICENSE](LICENSE).
