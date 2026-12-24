# task_flow — Veri Modeli (DATA_MODEL)

> Drift (SQLite). Tablo/sütun adları İngilizce `snake_case` (Dart tarafında `camelCase`).
> Bu belge şemanın **tasarımıdır**; uygulayıcı uygularken sapma gerekirse önce burayı günceller, sonra kodu değiştirir ve DECISIONS §9'a not düşer.
> Her şema değişikliği = Drift `schemaVersion` artışı + migration + migration testi.

## 1. Genel kurallar

| Kural | Açıklama |
|---|---|
| Kimlik | `id TEXT PRIMARY KEY` — UUID **v7** (zaman sıralı). Otomatik artan sayı yok. |
| Zaman damgası | `INTEGER`, Unix epoch **milisaniye, UTC**. |
| Mantıksal tarih | `TEXT 'YYYY-MM-DD'` — gün başlangıç saatine (varsayılan 04:00, yerel saat) göre hesaplanmış gün (bkz. ENGINES §1). |
| Saat (gün içi) | `INTEGER` gece yarısından itibaren dakika (ör. 07:30 = 450). |
| Sıralama | `sort_key TEXT` — kesirli sıra anahtarı (fractional index, base62). Yeniden sıralamada sadece taşınan kaydın anahtarı değişir (istisna: ENGINES §12 / DNT-4). Sıralama her zaman `(sort_key, id)`. |
| Boolean | `INTEGER 0/1` (Drift `BoolColumn`). |
| Enum | `TEXT` (okunaklı, migration dostu). |
| JSON | `TEXT` (tekrar kuralı, ayar değerleri vb.); Dart tarafında freezed modele çevrilir. |
| Silme | Yumuşak silme: `deleted_at` dolu = çöp kutusunda. 30 gün sonra kalıcı silinir (açılışta çalışan temizlik işi). |

## 2. Ortak sütunlar (tüm kullanıcı verisi tablolarında — `SyncColumns` mixin)

| Sütun | Tip | Not |
|---|---|---|
| `id` | TEXT PK | UUID v7 |
| `created_at` | INT | |
| `updated_at` | INT | Her yazmada güncellenir (senkronda alan bazlı LWW için ayrıca §9) |
| `deleted_at` | INT? | Yumuşak silme |
| `device_id` | TEXT | Kaydı son değiştiren cihaz (`app_meta.device_id`) |
| `local_only` | BOOL = 0 | 1 ise senkron edilmez ("sadece bu cihaz") |
| `visible_on` | INT = 15 | Bit maskesi: 1 telefon · 2 tablet · 4 masaüstü · 8 web. Varsayılan hepsi (15). |

## 3. Projeler ve görevler

### `projects`
| Sütun | Tip | Not |
|---|---|---|
| `name` | TEXT | Tek zorunlu alan |
| `description` | TEXT? | Sınırsız |
| `category` | TEXT? | İsteğe bağlı gruplama |
| `color` | INT? | Proje paleti **dizini** (0–7; C14): renk tema ve açık/koyu ile uyumlu kalsın diye ARGB değil dizin saklanır. Oluşturmada boşsa en az kullanılan palet dizini atanır. |
| `emoji` | TEXT? | |
| `type` | TEXT = 'sequential' | `sequential` \| `parallel` \| `pool` (DNT-14) |
| `pool_pick` | TEXT? | `next` \| `random`; sadece `pool` tipinde |
| `status` | TEXT = 'active' | `active` \| `on_hold` \| `someday` \| `archived` |
| `deadline` | TEXT? | Mantıksal tarih |
| `target_unit` | TEXT? | Tempo birimi (sayfa, soru…) |
| `target_total` | REAL? | Tempo hedef miktarı |
| `sort_key` | TEXT | Projeler listesindeki sıra |
| `completed_at` | INT? | Tüm görevler bitince / elle |

### `tasks`
| Sütun | Tip | Not |
|---|---|---|
| `project_id` | TEXT? FK | **NULL = Inbox** |
| `title` | TEXT | Tek zorunlu alan |
| `notes` | TEXT? | Sınırsız; URL'ler otomatik bağlantı olur |
| `url` | TEXT? | |
| `estimate_min` | INT? | Boşsa süre hesabına girmez (ENGINES §5); yalnız sayaç varsayılan süreyle açılır |
| `priority` | INT? | Kanonik 1–4 (1 en yüksek). Gösterim ENGINES §9'a göre |
| `deadline` | TEXT? | |
| `planned_date` | TEXT? | "Bu gün yapacağım" (Bugün'e elle ekleme) |
| `energy` | TEXT? | `low` \| `medium` \| `high` |
| `context_mask` | INT? | Bit maskesi: 1 telefon · 2 bilgisayar · 4 ev · 8 dışarı |
| `color` / `emoji` | INT? / TEXT? | |
| `status` | TEXT = 'open' | `open` \| `waiting` \| `done` |
| `done_at` | INT? | |
| `sort_key` | TEXT | Proje (veya Inbox) içi sıra |
| `target_unit` / `target_total` | TEXT? / REAL? | Görev düzeyi tempo |
| `target_start` | TEXT? | Hedefin girildiği mantıksal gün = tempo başlangıcı (şema v11, DNT-29) |
| `postpone_count` | INT = 0 | Erteleme istatistiği |
| `repeatable` | BOOL = 0 | Sadece havuz öğeleri: yapılınca havuzun sonuna gider, açık kalır (DNT-14). Depo, havuz olmayan projede/Inbox'ta değeri 0'a çeker. |

`project_id` düz sütundur (FK yok): proje yalnız yumuşak silinir. **Proje silme:** proje çöpe giderken o anda canlı olan görevleri **aynı `deleted_at` değeriyle** çöpe gider; geri alınca yalnız `deleted_at` projeninkine eşit olan görevler döner (proje silinmeden önce tek tek silinmiş görevler çöpte kalır). Alt adımlar görevin görünürlüğünü izler, ayrıca silinmez. Dizinler: `tasks_project_order (project_id, deleted_at, status, sort_key)`, `checklist_items_task (task_id, sort_key)`.

### `checklist_items` (alt adımlar)
`task_id` FK · `title` · `done` BOOL · `done_at` INT? · `sort_key`

### `tags`, `task_tags`
`tags`: `name` (benzersiz), `color` · `task_tags`: `task_id`, `tag_id` (bileşik PK; SyncColumns'un yalnızca zaman/silme alanları)

### `attachments`
| Sütun | Not |
|---|---|
| `owner_type` | `task` \| `project` \| `routine` \| `routine_step` |
| `owner_id` | |
| `kind` | `image` \| `file` |
| `file_name`, `mime`, `size_bytes`, `sha256` | |
| `rel_path` | Uygulama belgeler klasörüne göre göreli yol (`attachments/<id>.<ext>`) |
| `sort_key` | Sahip içindeki sıra |

Ek satırı SyncColumns taşır; `deleted_at` yalnız kullanıcı eki **kendisi** sildiğinde dolar (dosya çöp süresi boyunca diskte kalır, geri yüklenebilir; kalıcı silme dosyayı da siler). Sahip (görev/proje/rutin/adım) çöpe gidince ek satırlarına dokunulmaz: ekler sahibin görünürlüğünü izler, sahip geri gelince ekler de gelir (alt adımlarla aynı kural). Dizin: `attachments_owner (owner_type, owner_id, sort_key)`. Sürüm 4 (1.3.1).

## 4. Rutinler

### `routines`
| Sütun | Tip | Not |
|---|---|---|
| `title` | TEXT | |
| `kind` | TEXT | `single` (tekil tekrarlı iş) \| `chain` (adım zinciri) \| `check` (kontrol maddesi) \| `workout` (spor) |
| `notes`, `emoji`, `color` | | |
| `project_id` | TEXT? | Tekrarlı proje işi (ör. "her ayın 1'i kira") için bağ |
| `estimate_min` | INT? | `single`/`check` için; `chain`/`workout` için adımlardan hesaplanır |
| `priority` | INT? | |
| `rule` | TEXT (JSON) | Tekrar kuralı — ENGINES §2 |
| `start_date` | TEXT | Kuralın başladığı gün |
| `end_date` | TEXT? | |
| `time_mode` | TEXT = 'none' | `none` \| `day_part` \| `exact` |
| `day_part` | TEXT? | `morning` \| `noon` \| `evening` \| `night` |
| `exact_time` | INT? | Dakika |
| `advance_mode` | TEXT = 'manual' | Zincir geçişi: `manual` \| `auto` |
| `carry_over` | BOOL = 0 | Yapılmazsa ertesi güne devret |
| `continue_on_locked` | BOOL = 0 | Kilitli günlerde de görünsün |
| `remind` | BOOL = 0 | Başlangıçta bildirim |
| `active` | BOOL = 1 | |
| `sort_key` | TEXT | |

### `routine_steps`
| Sütun | Not |
|---|---|
| `routine_id` FK | |
| `title` | |
| `duration_sec` | INT? |
| `weekday_mask` | INT = 127 — spor programı için hangi günlerde geçerli (Pzt=1 … Paz=64) |
| `sets`, `reps`, `weight`, `rest_sec` | INT?/INT?/REAL?/INT? — sadece `workout` için hedef değerler |
| `sort_key` | |

### `routine_logs` (rutin sonuçları — sadece açık sonuçlar saklanır)
| Sütun | Not |
|---|---|
| `routine_id` FK, `date` | `(routine_id, date)` benzersiz (silinmemişler arasında) |
| `outcome` | `done` \| `not_needed` (kontrol) \| `skipped` \| `missed` (gün kapanışında yazılır) |
| `completed_at` | INT? |
| `step_progress` | TEXT (JSON)? — zincirde hangi adımlar bitti |

### `workout_set_logs`
`routine_id` · `step_id` · `date` (mantıksal gün) · `set_index` (1'den) · `reps` · `weight`? · `done_at`
(Sürüm 6, 1.6.4: set, rutinin günlük sonucundan bağımsız; koşu sürerken `routine_logs` satırı henüz yoktur, bu yüzden `routine_log_id` yerine `routine_id` + `date` kullanılır.)

### `routine_pauses`
`routine_id` FK? (NULL = tüm rutinler) · `start_date` · `end_date` · `note`
(Kural: `start_date` en fazla bugün − 7 gün olabilir.)

### `templates`
`name` · `kind` (`routine` \| `project`) · `payload` TEXT (JSON, tam yapı) · `builtin` BOOL

**Uygulama notları (sürüm 5, 1.5.2, 2026-12-02):**
- `routine_logs`: `(routine_id, date)` benzersiz dizini **silinmişler dahil** tüm satırlarda geçerlidir (kısmi dizin yok). Sonucu geri almak satırı yumuşak siler; aynı güne sonradan sonuç yazılırsa aynı satır dirilir (`deleted_at` temizlenir). Sürmekte olan (bitmemiş) zincir ilerlemesi bu tabloya yazılmaz: `outcome` zorunludur; ilerleme cihaz durumunda (`ui_state`) tutulur, bitince `step_progress` olarak yazılır.
- `step_progress` JSON: `{"done":[adım id], "skipped":[adım id], "extras":[{"id","title","duration"}], "durations":{adım id: sn}, "mark": ms}` (o seferlik ekstra adımlar ve değişen süreler).
- `routines.project_id`, `routine_steps.routine_id`, `routine_logs.routine_id`, `routine_pauses.routine_id`: düz sütun, yabancı anahtar yok (yumuşak silme; sahibi çöpteyken alt kayıtlara dokunulmaz, sahibi geri gelince onlar da gelir).
- `templates`: yalnız kullanıcının kendi şablonları satırdır (`builtin` = 0); hazır şablonlar kodda durur. `payload` yapısı: rutin için `{"title","kind","emoji","rule","timeMode","dayPart","exactTime","estimateMin","advanceMode","steps":[{"title","durationSec","weekdayMask","sets","reps","weight","restSec"}]}`; proje için `{"name","type",...,"tasks":[...]}`.
- `workout_set_logs` sürüm 6'da (1.6.4) gelir. Satır `SyncColumns` taşır; `(step_id, date, set_index)` canlı satırlar arasında tektir (kayıt eden kod aynı seti günceller, silme yumuşaktır). Düz sütunlar, yabancı anahtar yok (hareket çöpteyken kayıtlara dokunulmaz). İndeks: `(step_id, date)`.

## 5. Zaman ve ilerleme

### `timer_sessions`
| Sütun | Not |
|---|---|
| `target_type` | `task` \| `routine` \| `routine_step` \| `free` |
| `target_id` | TEXT? |
| `state` | `running` \| `paused` \| `finished` \| `cancelled` — **aynı anda en fazla 1 running** (uygulama kuralı + test; duraklatılmışlar açık kalır, C21) |
| `started_at` | INT |
| `pause_started_at` | INT? |
| `paused_total_ms` | INT = 0 |
| `planned_ms` | INT | Geri sayım hedefi (+5 dk ile artar) |
| `ended_at` | INT? |
| `mode` | `normal` \| `pomodoro` |
| `pomodoro_round` | INT? |
| `manual` | BOOL = 0 — elle girilmiş/düzenlenmiş |
| `date` | TEXT — mantıksal gün (başlangıca göre) |

Sürüm 8'de (1.8.2) gelir; satır `SyncColumns` taşır, silme yumuşaktır (elle eklenen oturum çöpe gider). Düz sütunlar, yabancı anahtar yok. `(state)` indeksi tek açık oturum sorgusu içindir; `(target_type, target_id)` ve `(date)` indeksleri geçmiş/toplam süre içindir. Tek çalışan oturum kuralı depoda zorlanır: yeni oturum başlarken (ya da duraklatılmış biri sürdürülürken) çalışan oturum duraklatılır (H2); iki satır `running` olamaz, duraklatılmış oturumlar açık kalır ve sürdürülebilir (C21).

### `progress_logs` (tempo ilerlemesi)
Sürüm 10'da (2.3.2) gelir; satır `SyncColumns` taşır, silme yumuşaktır.
`owner_type` (`project` \| `task`) · `owner_id` · `date` · `amount` REAL · `session_id` TEXT? · `note`

### `reminders` (hatırlatmalar)
Sürüm 12'de (2.4.4) gelir; satır `SyncColumns` taşır, silme yumuşaktır. Takvimden eklenir; Faz 2.6'da bildirim planlayıcısı bunları zamanlar.
`date` (mantıksal gün) · `time_min` INT? (gün başından dakika; boşsa gün boyu) · `title` · `task_id` TEXT? (doluysa satır o **görevin saatidir**, DNT-34 E: görev başına planlanan günde en çok bir satır; görev açıkken ve planlanan günü `date` iken sayılır, gün değişince satır birlikte taşınır; takvimde ayrı hatırlatma olarak görünmez)

### `locked_days`
Sürüm 9'da (2.2.1) gelir; satır `SyncColumns` taşır, silme yumuşaktır. Yalnız `full` aralıklar rutinleri durdurur; `partial` yalnız o günlerin kullanılabilir süresini azaltır.
`start_date` · `end_date` · `kind` (`full` \| `partial`) · `available_min` INT? (kısmi gün için o günlerin kullanılabilir süresi) · `note`

### `day_plans` (gün bazlı durum)
| Sütun | Not |
|---|---|
| `date` | TEXT, benzersiz |
| `available_min_override` | INT? — "bugün sadece 3 saatim var" |
| `planned_at` | INT? — planlama ekranı onaylandı (akşam/sabah bildirimi mantığı) |
| `carryover_resolved_at` | INT? — dünden kalanlar ekranı tamamlandı |
| `closed_at` | INT? — gün kapanış işi çalıştı (missed yazıldı) |

**Uygulama notu (sürüm 7, 1.7.5, 2026-12-02):** `day_plans` bu sürümde gelir; `SyncColumns` taşır, `date` benzersiz (silinmişler dahil tek indeks `day_plans_date`). Kapanış işi (`closed_at`) ve «dünden kalanlar» ekranı (`carryover_resolved_at`) kullanır; `available_min_override` ve `planned_at` Faz 2'de dolar. Kapanış işi en çok 14 gün geriye bakar.

### `suggestion_snoozes`
Sürüm 13'te (3.1.2) gelir; `SyncColumns` taşır, silme yumuşaktır. `target_type` = `task` \| `routine`; yalnız o günün önerilerinden çıkarır.
`target_type` · `target_id` · `date` — "Bugün değil" (o gün öneri dışı)

### `weekly_reviews`
Sürüm 13'te gelir (2.7 haftalık not burada tutulur); `SyncColumns` taşır, hafta başına tek canlı satır.
`week_start` (pazartesi tarihi) · `notes` · `completed_at`

## 6. Oyunlaştırma

Sürüm 14'te (3.5) gelir; üç tablo da `SyncColumns` taşır, silme yumuşaktır. `points_ledger(reason, ref_type, ref_id)` indekslidir; geri alınan işlemin satırı yumuşak silinir.
- `points_ledger`: `date` · `points` INT (±) · `reason` (`task_done`, `routine_done`, `streak`, `reward_redeem`…) · `ref_type` · `ref_id`
- `rewards`: `title` · `emoji` · `cost` INT · `active`
- `badges`: `code` · `earned_at`
- Seviye/XP: `points_ledger` toplamından hesaplanır (saklanmaz).

## 7. Ayarlar ve uygulama durumu

### `settings`
`key TEXT PK` · `value TEXT (JSON)` · `updated_at` · `scope` (`synced` \| `device`)
- Her ayarın anahtarı, tipi, varsayılanı, kapsamı, grubu ve açıklaması kod içindeki **ayar kayıt defterinde** (settings registry) tanımlıdır; tabloda yalnızca varsayılandan farklı değerler tutulur.

### `ui_state` (her zaman cihaza özel, senkron edilmez, yedeğe girer)
`key TEXT PK` · `value TEXT` — ör. `project_collapsed:<id>` (`'1'` = proje katlı; kayıt yoksa açık), `routine_run:<rutin>:<gün>` biçimindeki yarım adımlı rutin (biten adımlar + adımın başladığı andaki çalışma toplamı), `pending_amount_session` (uygulama dışından bitirilen, miktarı sorulacak oturum).

### `app_meta`
`key TEXT PK` · `value TEXT` — `device_id`, `device_class`, `last_backup_at`, `last_purge_at`, `onboarding_done`, `sample_data_ids`.

## 8. İndeksler (en az)
- `projects(deleted_at, status, sort_key)`
- `tasks(project_id, status, sort_key)`, `tasks(planned_date)`, `tasks(deadline)`, `tasks(deleted_at)`
- `routines(active, deleted_at)`, `routine_logs(routine_id, date)` UNIQUE, `routine_logs(date)`
- `timer_sessions(state)`, `timer_sessions(date)`, `timer_sessions(target_type, target_id)`
- `progress_logs(owner_type, owner_id, date)`
- `locked_days(start_date, end_date)`, `day_plans(date)` UNIQUE
- `reminders(date)`

## 9. Senkrona hazırlık notları (Faz 6'da kullanılacak)
- Alan bazlı "son yazan kazanır" için Faz 6'da `field_clock` (kayıt × alan × updated_at) eklenebilir; şimdilik kayıt bazlı `updated_at` yeterli.
- `local_only = 1` kayıtlar ve `ui_state`, `settings(scope=device)` senkron dışıdır.
- Ekler (`attachments`) dosya hash'iyle eşitlenecek.
- UUID v7 + yumuşak silme sayesinde birleştirme yalnızca upsert'tir.

## 10. Yedek dosyası biçimi
- `task_flow_backup_<YYYYMMDD_HHmm>.zip`
  - `manifest.json` — `format_version`, `schema_version`, `app_version`, `device_id`, `created_at`, tablo başına kayıt sayısı, ek dosyaların sha256 listesi
  - `data/<table>.json` — her tablo için kayıt dizisi (silinmişler dahil)
  - `attachments/…` — ek dosyaları
- İçe aktarma: önce manifest doğrulanır → eski şemaysa dönüştürülür → **tam değiştirme** veya **birleştirme (upsert, `updated_at` büyük olan kazanır)** seçeneği.
