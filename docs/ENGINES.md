# task_flow — Hesaplama Motorları (ENGINES)

> Uygulamanın "beyni". Her motor **saf Dart** (Flutter'a, veritabanına, saate doğrudan bağımlı değil), girdi → çıktı fonksiyonları olarak yazılır ve **%100 birim test** kapsamına alınır.
> Konum: `lib/core/engines/<motor>/`. Testler: `test/core/engines/<motor>/`.
> Zaman her zaman enjekte edilen `Clock` arayüzünden alınır (testlerde sabit saat).
> Her bölümün sonundaki "Zorunlu test senaryoları" asgari listedir; uygulayıcı sınır durumlarını ekler.

---

## 0. Ortak tipler
- `Clock { DateTime now(); }` — üretimde sistem saati, testte `FixedClock`.
- `LogicalDate` — yıl/ay/gün değer nesnesi, `'YYYY-MM-DD'` ile çift yönlü, karşılaştırılabilir, `addDays`, `weekday` (Pzt=1).
- `Minutes` — int sarmalayıcı; gösterim `1 sa 40 dk` biçimi ayrı bir formatter'da.
- Tüm "gün" hesapları **yerel saat** ile yapılır; saklama UTC epoch ms.

## 1. Mantıksal gün (`day_boundary`)
- `logicalDate(now, dayStart)`: `dayStart` dakika (varsayılan 240 = 04:00). `now` yerel saatinin gece yarısından itibaren dakikası `< dayStart` ise **önceki gün**, değilse aynı gün.
- `dayRange(date, dayStart)`: o mantıksal günün başlangıç ve bitiş anları.
- `logicalDateOfInstant(an, dayStart)`: saklanan UTC an **önce yerel saate** çevrilir, sonra `logicalDate`. Bir anın gününü takvim alanlarından okumak yasak (DNT-31).
- `minuteOfLogicalDay(now)` / `timeOnLogicalDay(date, dk)`: gün başlangıcından önceki saatler o mantıksal günün gecesidir (01:00 = dakika 1500 = ertesi takvim günü 01:00). Zaman çizelgesi, bütçe ("uyanık aralığı" kalanı) ve bildirim planı (rutin, hatırlatma, planlama saatleri) bunu kullanır (C37). Sessiz saatler düz yerel saattir.
- Uygulama öne gelince ve gün sınırı açıkken geçince "bugün" yenilenir.
- **Testler:** 03:59 → dün; 04:00 → bugün; 23:59 → bugün; `dayStart = 0` → takvim günü; yaz saati geçişi (Türkiye'de yok ama fonksiyon DST'li bölgede de doğru çalışmalı); ay/yıl sonu sınırları.

## 2. Tekrar motoru (`recurrence`)
**Kural JSON şeması** (`routines.rule`):
```json
{ "type": "daily" }
{ "type": "weekdays" }                       // Pzt–Cum
{ "type": "weekends" }
{ "type": "weekly", "days": [1,3,5] }        // Pzt, Çar, Cum
{ "type": "every_n_days", "n": 3 }           // start_date'ten itibaren
{ "type": "monthly_day", "day": 1 }          // 31 → ayın son günü
{ "type": "times_per_week", "count": 3 }     // gün serbest
```
**Fonksiyonlar:**
- `isScheduled(rule, startDate, endDate, date)` → o gün kural gereği vadesi var mı (duraklatma/kilit hariç).
- `isDue(routine, date, logs, pauses, lockedDays)`:
  1. `date < start_date` veya `date > end_date` → hayır
  2. Duraklatma aralığında → hayır
  3. Kilitli günde ve `continue_on_locked = false` → hayır
  4. `times_per_week`: o ISO haftasında (pazartesi başlangıç) `done` sayısı `< count` ise ve bugün henüz yapılmadıysa → evet
  5. Diğerleri: `isScheduled`
  6. `carry_over = true` ise: önceki vadeli gün yapılmadıysa (missed değil, açık kaldıysa) bugün de görünür, "dünden" etiketiyle
- `nextOccurrences(rule, from, count)` → takvim ve bildirim planlaması için.
- **Testler:** her kural tipi × ay sonu (31/30/28/29 Şubat) × hafta sınırı; `every_n_days` başlangıçtan önceki günler; `times_per_week` haftanın son günlerinde kalan hak; duraklatma ve kilit kesişimleri; geriye dönük duraklatmanın `missed` kayıtlarını nötrlemesi.

## 3. Sıralı proje motoru (`project_flow`)
Girdi: projenin görevleri (sort_key sırasıyla), proje tipi, görünüm modu (D2).
- **Sıralı proje:** `active` = sırada ilk `open` görev (`waiting` olanlar atlanır). `waiting` görevler ayrı "Beklemede" grubunda gösterilir; beklemeden çıkınca sıradaki yerine döner.
- **Atla:** aktif görevin `sort_key`'i, kendinden sonraki ilk `open` görevin hemen arkasına taşınır (fractional index ile).
- **Serbest proje:** tüm `open` görevler aktiftir.
- **Görünüm çıktısı** (D2): `visibleActive`, `dimmedNext` (varsayılan 3), `hiddenCount` (+N), `completedCount`.
- **İlerleme:** `done / (done + open + waiting)`; kalan süre = açık görevlerin tahmin toplamı (boşlara varsayılan süre).
- **Bugün'e katkı:** sıralı projede yalnızca `active`; serbest projede `planned_date = bugün` olanlar + (ayar: "serbest projelerden de ilk işi göster", varsayılan açık) ilk açık görev.
- **Testler:** boş proje; hepsi bitti; hepsi beklemede; ardışık atla; tamamla → geri al sırasını koruma; sıralı ↔ serbest tip değişimi.
- **Uygulama notu (1.2.2):** `lib/core/engines/project_flow/`. D2'nin 3 modu `UpcomingMode.faded | activeOnly | all` (ayar değerleri `faded | compact | all`). Havuz ve serbest proje aynı (`FlowMode.free`). Atla: araya giren beklemede/biten görevler yerinde kalır; sonraki açık görevle onu izleyen görev arasında anahtar eşitse (`lower >= upper`) anahtar sona konur. **Bugün'e katkı** burada değil, Bugün derleyicisinde (§4, Faz 2) uygulanır.

## 4. Bugün derleyici (`today_builder`)
Girdi: logical date, projeler, görevler, rutinler, loglar, kilitler, cihaz sınıfı, ayarlar. Çıktı: bölümlenmiş `TodayView`:
1. `routines` (gün dilimine göre gruplu: sabah/öğle/akşam/gece/saatsiz; kesin saatliler saate göre sıralı) — `single`, `chain`, `workout`
2. `checks` — kontrol maddeleri
3. `projects` — her aktif proje (durum `active`) için §3 katkısı; proje başlığı + girintili işler
4. `inbox` — `project_id = NULL` ve `planned_date ≤ bugün` olan açık görevler
5. `overdue` bilgisi — `deadline < bugün` olan açık görevler işaretlenir
6. `completedToday` — bugün `done` olan görevler + `done/not_needed` rutin logları
7. `ifTimeAllows` (DNT-14) — `pool` projelerinden toplam N öğe (ayar, varsayılan 1). `next` = havuzun en üstteki açık öğesi; `random` = hash(tarih, havuz id) tohumlu seçim. "Başka göster" o güne yazılan ofsetle sıradaki adayı seçer. `planComplete` bayrağı: 1–5'teki tüm öğeler kapalıysa true. Görünürlük "sadece plan bitince" ise `planComplete=false` iken bölüm boş. Havuz öğeleri bütçede planlanan sayılmaz; `repeatable` öğe yapılınca havuzun sonuna gider.
- **Filtreler:** `deleted_at` dolu olanlar, `visible_on` cihaz sınıfını içermeyenler, `on_hold/someday/archived` projeler çıkarılır.
- **Testler:** her bölüm için dahil/hariç kuralları; cihaz görünürlüğü (masaüstünde spor gizli); kilitli gün; gün sınırında (03:59) doğru gün.

## 5. Süre bütçesi (`budget`)
Tanımlar (bir mantıksal gün için):
- `A` (kullanılabilir) = `day_plans.available_min_override` ?? kısmi kilit `available_min` ?? haftanın günü ayarı. Tam kilitli gün → 0. "Uyanık aralığı" modu açıksa: aralık uzunluğu − (o ana kadar geçmiş kısım; yalnızca "kalan" hesabında).
- `P` (planlanan) = Bugün'deki tüm öğelerin tahmin toplamı (rutin + kontrol + proje işleri + Inbox; açık + kapanmış). Tahmini olmayana varsayılan süre; tempo hedefli öğeye tempo motorunun süre tahmini (§6).
- `W` (kalan iş) = açık öğelerin tahmin toplamı. Kontrol maddesi "Yaptım" veya "Gerek yok" ile kapanınca W'dan düşer (X5).
- `U` (kullanılan) = bugünün `timer_sessions` gerçek süreleri + oturumsuz kapanan öğelerin tahminleri + çalışan zamanlayıcının o anki süresi.
- Gösterge: **Kullanılabilir A · Rutinler R · İşler J · Boşta (A − P)**; altında **Kalan zaman (A − U) · Kalan iş W**.
- Uyarılar: `P > A` → "aşırı planlama" (kırmızı); `W > A − U` → "bugün yetişmeyebilir".
- **Testler:** override öncelik sırası; kısmi kilit; kontrol maddesinin iki butonunun eşit etkisi; çalışan zamanlayıcı; negatif boşta; tahminsiz öğeler.

## 6. Tempo (`pace`)
Girdi: hedef (`unit`, `total`), `progress_logs`, son tarih `T`, bugün `t`, kilitli günler.
- `done = Σ amount`; `remaining = total − done` (≥ 0).
- `availableDays(t, T)` = `[t, T]` içindeki **kilitli olmayan** gün sayısı (tam kilit; kısmi kilit 0.5 sayılır).
- `todayQuota = ceil((total − doneBeforeToday) / availableDays(t, T))` — gün içinde sabit kalır, ertesi gün yeniden hesaplanır.
- `todayDone` = bugünkü loglar; kota dolunca öğe "bugünlük tamam" olur.
- **Durum:** `expected(t)` = başlangıçtan bugüne lineer beklenen ilerleme → `ahead` / `on_track` / `behind` (±%10 tolerans, ayarlanabilir).
- **Birim başına süre öğrenme:** ilgili zamanlayıcı oturumlarının toplam dakikası ÷ o oturumlara bağlı ilerleme miktarı; en az 3 örnek yoksa `null` (o zaman görev/proje tahmini kullanılır). `todayEstimateMin = quota × minPerUnit`.
- `T` geçti ve `remaining > 0` → `overdue` durumu.
- `T` kilitli güne denk geliyorsa uyarı bayrağı (X4).
- **Testler:** 30 sayfa/10 gün → 3; araya 2 kilitli gün → 30/8 → 4; kota bugün dolmuş; hedef aşılmış; son gün; T geçmiş; birim süresi öğrenme eşiği.

## 7. Seri (`streak`)
- Gün sonuçları: `done` (+), `not_needed` (nötr), `skipped`/`missed` (−), vadesiz/duraklatılmış/kilitli (nötr).
- **Affedici kural:** her ISO haftasında en fazla `allowedMisses` (varsayılan 1) eksi gün seriyi bozmaz.
- Çıktı: `current`, `best`, `completionRate(range)`.
- **Testler:** haftada 1 kaçırma; aynı haftada 2 kaçırma; hafta sınırı; geriye dönük duraklatma sonrası yeniden hesap; `times_per_week` rutinlerde seri = hafta bazlı.

## 8. Zamanlayıcı (`timer`)
**Durum makinesi:** `idle → running ⇄ paused → finished | cancelled`. Aynı anda tek oturum; yeni başlatma önceki çalışanı **duraklatır** (H2).
- `elapsed(now) = (ended_at ?? (state == paused ? pause_started_at : now)) − started_at − paused_total_ms`
- `remaining = planned_ms − elapsed`; `< 0` ise **aşım** (overtime) → gösterim ileri sayıma geçer (H1).
- `+5 dk` → `planned_ms += 300000`.
- `pause` → `pause_started_at = now`; `resume` → `paused_total_ms += now − pause_started_at`.
- **Dayanıklılık (H9):** ekranda gösterilen süre her zaman bu formülden hesaplanır; sayaç değişkeni yoktur. Uygulama açılışında ve `BOOT_COMPLETED`'da açık oturum varsa bildirim ve zamanlanmış uyarılar yeniden kurulur.
- **Zamanlanmış olaylar** (motor sadece listeyi üretir, bildirim katmanı kurar): `endAt = started_at + paused_total + planned_ms` → "süre doldu" (ses + titreşim); hatırlatma çanı (H5) varsa her `chimeInterval` (varsayılan 10 dk) için sonraki 12 çan; duraklatmada hepsi iptal, devamda yeniden.
- **Pomodoro (H7):** 25/5 (ayarlanabilir) turlar; tur sayısı oturuma yazılır.
- **Eylemlerin anlamı (DNT-34, her yüzeyde aynı; `WorkService`):**
  - **Bitir** = `finished` + iş tamamlanır (görev `done`, rutin o oturumun **başladığı günde** `done`). Yalnız miktar hedefi olan işte «Kaç [birim]?» sorulur (görevin kendi hedefi, yoksa projesininki); uygulama dışından bitirilirse uygulama açılınca sorulur.
  - **Bırak** = `finished`, iş açık kalır. Çalışılan < 1 dk ise `cancelled` (kayıt sayılmaz).
  - **Baştan** = `cancelled` + aynı işe yeni oturum; kapalı iş önce açılır, adımlı rutinin ilerlemesi sıfırlanır.
  - Üçünde de **Geri al** her satırı (iş, oturum, ilerleme, miktar kaydı) eski hâline getirir; bu arada başka oturum çalışıyorsa dönen oturum duraklatılmış gelir.
- **Kapanan işin oturumu:** görev tamamlanınca, atlanınca, ertelenince, beklemeye/plandan alınınca, silinince; rutin kapanınca, kapatılınca, silinince açık oturumu **aynı işlemde** biter ve süresi kaydedilir (`SessionCloser`, depoların içinde). `missed` yazmak oturumu kapatmaz.
- **Bir işin tek açık oturumu olur:** ▶ açık oturumu sürdürür, yoksa başlatır. Planlanan süre = tahminden **kalan** (görev: tüm günler, rutin: bugün); kalan yoksa varsayılan süre.
- **Adımlı rutin** tek oturumla (`target_type = routine`) çalışır. Adım süresi = o günkü rutin oturumlarının toplamı − adımın başladığı andaki toplam (`step_progress.mark`). Otomatik geçişte `advanceRun`, geçen süreye göre biten bütün adımları sırayla kapatır; son adım bitince oturum o anda bitmiş sayılır.
- **Temizlik:** gün kapanışında önceki günlerin duraklatılmış oturumları biter. Açılışta hedefi kapalı/silinmiş oturumlar ve eski `routine_step` oturumları, işin kapandığı anda bitmiş sayılarak kapatılır.
- **Elle düzenleme (H8):** başlangıç/bitiş/süre düzenlenebilir, `manual = 1`.
- **Testler:** duraklat/devam zinciri; aşım; +5; yeni başlatınca öncekinin duraklaması; saat ileri/geri alınırsa (sistem saati değişimi) davranış; çan listesinin doğru üretimi; gün sınırını geçen oturumun hangi güne yazıldığı (başlangıç günü).

## 9. Öncelik eşleme (`priority`)
Kanonik değer 1–4 saklanır. Gösterim:
| Kanonik | 3 seviye (varsayılan) | 4 seviye | Eisenhower |
|---|---|---|---|
| 1 | Yüksek | P1 | Acil + Önemli |
| 2 | Orta | P2 | Önemli, acil değil |
| 3 | Düşük | P3 | Acil, önemli değil |
| 4 | Düşük | P4 | İkisi de değil |
3 seviyede seçim 1/2/3 yazar. Eisenhower görünümü 2×2 matris ekranı olarak da sunulur.

## 10. Öneri motoru (`suggest`)
Girdi: `availableMin`, `energy?`, cihaz bağlamı (telefon → 📱, masaüstü → 💻), bugünkü aday öğeler, snooze listesi, geçmiş.
**Adaylar:** Bugün derleyicinin açık öğeleri + aktif projelerin `active` görevleri + tempo `behind` olan projelerin bugünkü kotası + Inbox açık görevleri + plan içi aday yoksa veya plan bittiyse havuz öğeleri (neden: Vakit kalırsa listenden).
**Kesin filtreler:** tahmin (yoksa varsayılan) `≤ availableMin`; görünürlük; `waiting` değil; bugün snooze edilmemiş; kontrol maddeleri hariç (onlar zaten hızlı kapanır).
**Puan** (0–100, ağırlıklar sabit ve testli; ileride ayara açılabilir):
- son tarih yakınlığı 30 · öncelik 20 · rutin vadesi 15 · tempo gerisi 15 · proje dengesi (en son dokunulan > 3 gün) 10 · enerji uyumu 5 · bağlam uyumu 5
- + deterministik tohumlu küçük rastgelelik (±3) — testte tohum sabit
**Çıktı:** sıralı liste + her öğe için en fazla 2 "neden" etiketi ("Son tarihe 2 gün", "Fizik temposunun gerisindesin").
**Sığmama (G3):** hiç aday yoksa ve süreyi aşan bir yüksek puanlı görev varsa → "Bu iş X dk; alt adımlara bölelim mi?" önerisi.
**Akış:** "Başka öner" listede sıradakine geçer (döngü yok, liste bitince "başka öneri yok"); "Bugün değil" snooze yazar.
**Testler:** filtrelerin her biri; ağırlık sıralaması; nedenlerin doğru üretimi; boş aday; sabit tohumla tekrarlanabilirlik.

## 11. Gün kapanışı ve devreden işler (`day_close`)
- Uygulama açılışında / gün ilk kez değiştiğinde: önceki günler için kapanış yapılmamışsa (`day_plans.closed_at` boş) → vadesi olup logu olmayan rutinlere `missed` yazılır (`carry_over` olanlar hariç; kilitli/duraklatılmış günler hariç).
- **Dünden kalanlar (F6):** `planned_date < bugün` ve açık görevler → ekran: her biri için Devret (planned_date = bugün) / Ertele (tarih seç, `postpone_count++`) / Bırak (planned_date = NULL); "Hepsini devret".
- **Testler:** birden fazla gün açılmadan geçmesi; geriye dönük duraklatma ile çakışma; idempotentlik (iki kez çalışınca aynı sonuç).

## 12. Kesirli sıra anahtarı (`fractional_index`)
- Base62 alfabe; `between(a, b)` ikisi arasında anahtar üretir; `a = null` baş, `b = null` son.
- Toplu yeniden dengeleme gerekmez; anahtar uzunluğu 50'yi aşarsa **yalnız o liste** yeniden anahtarlanır (nadir; kabul edilen tek istisna — DNT-4).
- **Sıralama her zaman `(sort_key, id)`** (DNT-4): eşit anahtar (ör. iki cihazda aynı aralığa ekleme, içe aktarma) oluşursa `id` ikincil anahtar olarak kararlı ve deterministik sıra verir. Karşılaştırıcı motorda tek yerde tanımlanır; sorgular `ORDER BY sort_key, id` kullanır.
- **Testler:** 10.000 rastgele ekleme sonrası sıranın korunması; uç durumlar; **eşit `sort_key`'li kayıtların `id`'ye göre sıralanması ve girdi sırasından bağımsız aynı sonucu vermesi**.

## 13. İçe aktarma ayrıştırıcısı (`plan_import`) — M2 + T1
**Biçim** (girinti = 2 boşluk veya tab; her satır bir öğe):
```
# Proje adı                      ← (isteğe bağlı) yeni proje
- Görev başlığı [25dk] [!yüksek] [10 sayfa] [son:2026-12-20]
  - Alt adım
  > Not satırı (önceki öğeye eklenir)
- Başka görev [1sa30dk] [enerji:düşük] [bağlam:bilgisayar]
```
- `# Ad [havuz]` başlığı → `pool` tipinde proje; `[tekrar]` → `repeatable` (DNT-14).
- Tanınmayan köşeli parantez etiketi metinde kalır (veri kaybı yok).
- "AI için istem kopyala" butonu, bu biçimi açıklayan hazır bir Türkçe istemi panoya kopyalar (Furkan bunu dilediği AI'a verir, çıktıyı yapıştırır).
- Önizleme ekranı: ayrıştırılan yapı gösterilir, onaydan sonra kaydedilir.
- **Testler:** her etiket; Türkçe karakterler; karışık girinti; boş satırlar; sadece düz liste (etiketsiz); hatalı tarih.

## 14. Oyunlaştırma (`gamification`)
- Seviye ayarı: `off` · `light` (seri + rozetler) · `medium` (+ XP ve seviye) · `heavy` (+ puan bakiyesi, ödül dükkânı, karakter seviyesi).
- Puan: görev tamamlama = 10 + tahmin dakikası/5 (üst sınır 30); rutin = 5; kontrol "Yaptım" = 2; seri kilometre taşları (7/30/100 gün) = 50/200/1000; tempo kotası = 10.
- Seviye: `level = floor(sqrt(totalXp / 50))`.
- Rozetler: ilk proje bitişi, 7 gün seri, 100 görev, ilk 10 saat odak, vb. (liste kodda sabit, testli).
- **Testler:** puan kuralları; geri alınan tamamlamanın puanı geri alması; seviye eşikleri.

## 15. Bildirim planlayıcı (`notification_plan`)
Saf fonksiyon: (ayarlar, bugün/yarın verisi, açık zamanlayıcı, sessiz saatler) → **kurulması gereken bildirimlerin listesi** (id, zaman, kanal, içerik). Bildirim katmanı bu listeyi mevcut zamanlanmış bildirimlerle karşılaştırıp fark kadar ekler/siler.
- Kanallar: `timer` (sürekli), `timer_alert` (süre doldu, ses+titreşim), `chime` (hafif ses), `reminders` (görev saati, son tarihten X önce, rutin başlangıcı), `planning` (akşam planla / sabah planla), `daily_summary` (kalan süre), `nudge` (boşta dürtmesi, varsayılan kapalı).
- Varsayılan saatler: akşam planlama 21:00 · sabah planlama 08:00 (sadece akşam planlanmadıysa) · kalan süre özeti 17:00 · pazar haftalık değerlendirme 20:00.
- Sessiz saatler (varsayılan 23:00–07:00): `timer` ve `timer_alert` hariç tüm kanallar sessiz saat bitimine kaydırılır veya atlanır (ayar).
- Hiçbir bildirim tam ekran/alarm türünde değildir (I1).
- **Testler:** sessiz saat kaydırması; akşam planlandıysa sabah bildiriminin üretilmemesi; kilitli günde planlama/özet bildirimi üretilmemesi; zamanlayıcı yokken çan üretilmemesi.
