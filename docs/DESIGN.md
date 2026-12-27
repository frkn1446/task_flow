# task_flow — Ürün ve Teknik Tasarım (DESIGN)

> Kararlar: DECISIONS.md · Hesaplamalar: ENGINES.md · Şema: DATA_MODEL.md · Uygulama sırası: ROADMAP.md
> Bu belge "ne, nasıl görünür, nasıl davranır" sorusunu cevaplar.

---

## 1. Teknik mimari

### 1.1 Katmanlar (feature-first)
```
lib/
  main.dart                    # giriş; platform başlatma, ProviderScope
  app/                         # MaterialApp.router, tema bağlama, l10n
    router.dart                # go_router + StatefulShellRoute (5 sekme)
    shell/                     # alt sekme / NavigationRail / masaüstü yerleşimi
  core/
    engines/                   # SAF DART motorlar (ENGINES.md) — Flutter import YASAK
    clock/  ids/  format/  result/  logging/
    db/                        # Drift veritabanı, tablolar, DAO'lar, migration'lar
    settings/                  # ayar kayıt defteri + depo
    platform/                  # cihaz sınıfı, izinler, Android/Windows köprüleri
    notifications/             # bildirim katmanı (ENGINES §15 planını uygular)
    backup/                    # yedekleme/geri yükleme
    theme/                     # token sistemi, 12 ön ayar, font kayıtları
    widgets/                   # ortak UI bileşenleri
  features/
    today/  calendar/  projects/  tasks/  inbox/  routines/  workout/
    timer/  suggest/  stats/  gamification/  settings/  onboarding/
    search/  trash/  logbook/  backup/  import/  planning/  weekly_review/
    <feature>/
      data/          # repository (Drift DAO kullanır)
      domain/        # freezed modeller, kullanım senaryoları
      presentation/  # ekranlar, widget'lar, Riverpod notifier'ları
android/app/src/main/kotlin/...  # Live Update köprüsü, Quick Settings Tile'lar, widget sağlayıcıları, BOOT_COMPLETED alıcısı
windows/                         # (Faz 5)
test/  integration_test/  tool/
```

### 1.2 Kurallar
- `core/engines` içinde `package:flutter` ve `drift` import edilemez (lint/test ile denetlenir).
- UI → Notifier (Riverpod) → Repository → DAO. UI asla DAO'ya doğrudan erişmez.
- Veritabanı akışları (`watch`) Riverpod `StreamProvider`/`AsyncNotifier` ile ekrana bağlanır; ekran otomatik güncellenir.
- Tüm metinler ARB'de (`lib/l10n/app_tr.arb`; `app_en.arb` iskelet).
- Hata ve önemli olaylar yerel günlüğe (`logs/app_<tarih>.log`, 7 gün döner).

### 1.3 Varsayılan paket seti (Faz 0'da en güncel kararlı sürümler seçilir, DECISIONS §8'e yazılır)
| İhtiyaç | Paket |
|---|---|
| State | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` |
| DB | `drift`, `drift_flutter`, `sqlite3_flutter_libs` (gerekirse) |
| Router | `go_router` |
| Modeller | `freezed`, `freezed_annotation`, `json_serializable` |
| Kimlik | `uuid` (v7) |
| Bildirim | `flutter_local_notifications`, `timezone` |
| Widget | `home_widget` |
| Ek dosya | `image_picker`, `file_picker`, `flutter_image_compress` |
| Grafik | `fl_chart` |
| Konfeti | `confetti` |
| Yedek | `archive`, `path_provider` |
| Dinamik renk | `dynamic_color` |
| Paylaş ile al | `receive_sharing_intent` (Faz 4) |
| Windows | `window_manager`, `tray_manager`, `hotkey_manager`, `launch_at_startup` (Faz 5) |
| Test | `flutter_test`, `mocktail`, `patrol`, golden için `alchemist` veya yerleşik `matchesGoldenFile` |
| Lint | `very_good_analysis` |
**Yasak:** ağa bağlanan paketler (analitik, crash reporting, uzaktan config, `google_fonts`'un çalışma zamanı indirmesi). Fontlar `assets/fonts/` altında gömülü (OFL lisanslı).

### 1.4 Ağ yalıtımı
- Android **release** manifestinde `INTERNET` izni **olmaz** (Flutter yalnızca debug/profile manifestine ekler; bu korunur ve testle doğrulanır).
- Kodda `dart:io HttpClient`/`http` kullanımı yasak (Faz 6 senkron kararı hariç).

## 2. Navigasyon

### 2.1 Telefon (dikey) — DNT-34 F
Alt sekme çubuğu (4): **Bugün · Rutinler · Projeler · Diğer**. Yüzen **+** Bugün, Rutinler, Projeler ve Gelen kutusu'nda.
- Sekmeler kendi gezinme yığınlarını korur (StatefulShellRoute.indexedStack).
- **Projeler:** en üstte Gelen kutusu satırı. **Diğer:** Takvim · Günü planla · Haftalık değerlendirme · İstatistik · Ayarlar · Yedekleme · Çöp kutusu; bunlar sekmenin üstüne açılan sayfalardır, eski adresleri (`/calendar`, `/stats`, `/settings`…) aynen çalışır.
- Derin bağlantılar: `taskflow://timer`, `taskflow://suggest`, `taskflow://today`, `taskflow://task/<id>` (bildirim, widget ve kutucuklar için). Bağlantıyla açılan sayfada geri/kapat Bugün'e gider. Uygulama açılırken gelen bağlantı saklanır, ilk karede açılır (`EarlyLink`).

### 2.2 Tablet (≥ 600 dp) ve masaüstü
- Alt çubuk yerine sol **NavigationRail**.
- ≥ 840 dp: iki panel — sol liste, sağ detay/zamanlayıcı. Takvim sekmesinde sol takvim, sağ seçili günün listesi.
- Yatay mod yalnızca tablet ve masaüstünde.

## 3. Ekranlar

### 3.1 Bugün — DNT-34 F2/F3
Yukarıdan aşağı: tarih ve ⋯ menüsü (Ara, Zaman çizelgesi…) · **«Şimdi ne yapsam?»** · **tek süre satırı** · çalışan iş kartı · rutinler · bugünkü işler · projelerden sıradaki · kapananlar (kapalı). Boş bölüm görünmez.
- **Süre satırı:** «Kalan 1 sa 40 dk · 21:30'da biter»; altında küçük «Rutin 40 dk · İş 1 sa», gerekirse «2 işin süresi yok». Bitiş gün sonunu geçerse tek uyarı: «Bugüne 40 dk fazla» (ENGINES §5).
- **Çalışan iş kartı:** önce durum («Çalışıyor · proje», projesizse yalnız «Çalışıyor»), ad (en çok 3 satır), kalan süre, Duraklat/Devam; süre aşılınca sayı ve «süre aştı» yazısı uyarı rengindedir (DNT-36); dokununca sayaç ekranı (§3.5), adımlı rutinde rutin ekranı (§3.6) açılır.
- **Rutinler:** başlık menüsünde «Kalanları atla» (tek «Geri al» hepsini döndürür). Kontroller aynı satırı kullanır. Seri rozeti burada değil, Rutinler sekmesindedir.
- **Projelerden sıradaki:** aktif proje başına bir iş, ayrıca aktif projelerin ve Gelen kutusu'nun gecikenleri; süreye katılmaz; satırda «Bugüne al».
- **Kapananlar:** bitenler üstü çizili, atlananlar soluk; ikisi de ○'ye dokununca geri açılır.
**Satır (görev ve rutinde aynı):** ○ tamamla · ▶ başlat/duraklat · dokun = düzenle · uzun bas = Baştan, Atla ya da Ertele, Sil · sağa kaydır = tamamla · sola kaydır = görevde ertele, rutinde «Bugün atla». Tek görevin «Atla»sı yoktur (yerine ertelenir); proje görevinde sıradakine geçilir.
**Tamamlama animasyonu (D3):** hafif titreşim → üstü çizili + bulanıklaşma → kapananlara kayma → «Geri al» çubuğu.
**Zaman çizelgesi** (⋯ menüsünden): kesin saatli rutinler sabit blok, diğer işler kalan süreleriyle «şimdi»den akar; süresi olmayan iş sırada görünür, yer kaplamaz; tahmini dolmuş açık iş «süresi doldu» der.

### 3.2 Dünden kalanlar (gün ilk açılışında, varsa)
Kart listesi: her görev için Devret / Ertele / Bırak; üstte "Hepsini devret". Tamamlanınca `carryover_resolved_at`.

### 3.3 Günü planla (bildirimden veya Diğer'den)
1. Otomatik gelenler: rutinler ve o güne planlı işler.
2. «Bugün'e ekle» — Gelen kutusu ve projelerden seçim.
3. Toplam süre ve bitiş, Bugün'deki satırın aynısı; fazlaysa uyarı.
4. **Planı onayla** → `planned_at`.

### 3.4 Şimdi ne yapsam?
Alttan sayfa: **Ne kadar vaktin var?** (15 · 30 · 45 · 60 · 90 · özel; varsayılan 30 dk) → **Enerjin?** (atlanabilir) → tek **öneri kartı**: emoji + proje + başlık + süre + 1-2 "neden" etiketi · **▶ Başla** · **↻ Başka öner** · **✕ Bugün değil**. Sığmayan iş varsa "alt adımlara böl" önerisi.

### 3.5 Zamanlayıcı ekranı — DNT-34 B
Büyük halka sayaç (geri sayım, altında yalnız «kaldı» → aşımda ileri sayar, halka ve «süre aştı» yazısı 5 temada da uyarı rengine döner), iş adı, alt adımlar (işaretlenebilir), Duraklat/Devam · Bitir · Bırak · Baştan · +5 dk; Pomodoro modunda tur göstergesi. **Bitir** oturumu kapatır ve işi tamamlar, soru sormaz; yalnız miktar hedefi olan işte «Kaç [birim]?» gelir. Bitir, Bırak ve Baştan için «Geri al» vardır.

### 3.6 Rutin yürütücü (adımlı rutin ve spor)
Tam ekran adım adım: şu anki adım (görsel varsa büyük), süre sayacı, sıradaki adım. **Görünen düğmeler yalnız üç** (DNT-36): büyük **Tamam** (adımı bitirir), **Duraklat/Devam** (başlamadıysa Başlat), **Atla**. Üstteki **⋯** menüsü: Rutini bitir (bütün rutin) · Rutini bırak · Baştan başla · +5 dk · Süre değiştir · Adım ekle; sporda ayrıca Set ekle · Geçmiş. Bitir, Bırak ve Baştan için «Geri al» vardır; sayaç açık değilken Bırak ve +5 dk görünmez. Adımın süresi aşılınca sayaçtaki gibi «+0:16 · süre aştı», halka uyarı renginde. +5 dk görünen adımı da uzatır. Süre kalıcı zaman damgasından gelir: ekrandan çıkmak, uygulamanın ölmesi ve yeniden başlatma bozmaz. `advance_mode = auto` ise süre bitince kendiliğinden geçer. Biten rutin aynı ekrandan **Geri aç** ya da **Baştan** ile sürer. **Spor:** adım = hareket; set satırları, dinlenme sayacı; o güne ait program (`weekday_mask`); geçen seferin değerleri gri.

### 3.7 Takvim
Ay görünümü (varsayılan) + hafta görünümü. Gün hücresinde: proje bitiş noktaları (renkli), kilitli gün tarama deseni, hatırlatma işaretleri. Günün toplam süresi seçili gün panelinde yazıyla. Seçili gün alt panelde: o günün bitişleri ("Fizik — 4 gün kaldı · günde 3 sayfa"), planlanan görevler, rutin özeti. Uzun basma → **Günü kilitle** (tam/kısmi, aralık seç, not). Geriye dönük kilit en fazla 7 gün.

### 3.8 Projeler, Gelen kutusu, Rutinler
- **Projeler sekmesi:** en üstte Gelen kutusu (sayısıyla), sonra durum grupları (Aktif / Beklemede / Bir gün / Arşiv katlı); kart: renk, emoji, ad, ilerleme, bitiş tarihi. Arama ve filtreler. Basılı tut → proje düzenleme. Durumu Beklemede, Bir gün ya da Arşiv yapılınca bugünkü işleri Bugün'den gizlenir, açık sayacı kapanır (süresi kalır): «Bugünkü N iş gizlendi · Geri al» (DNT-36). Yeniden Aktif olunca işler geri görünür.
- **Proje detayı:** görev listesi (sıralı/serbest), «Beklemede» grubu, «✓ N tamamlandı» satırı, üst menü: düzenle, toplu ekle (yapıştır), şablon olarak kaydet, arşivle, sil. Düzenleme modunda ☰ ile sürükle, çoklu seçim, toplu süre.
- **Gelen kutusu:** projesiz açık işler; günü olanlar da burada durur (kaybolmasın).
- **Rutinler sekmesi:** gün dilimine göre liste; seri; duraklat; menüde «Şablondan ekle» (spor yalnız buradan).

### 3.9 Ekleme ve düzenleme — DNT-34 E
Tek sayfa; görev mi rutin mi diye sorulmaz (tekrar varsa rutin, adımı da varsa adımlı rutin).
- **Görünen alanlar:** Ad · Ne zaman (Bugün | Sonra | Tekrarla; Tekrarla'da Pzt–Paz) · Süre (Yok, 10, 25, 45, 60, Özel; tekrarlı işte adımların süresi varsa «Yok» yerine **«Adımlardan (N dk)»**, elle seçilen süre önceliklidir). **Kaydet** ekler ve kapatır.
- **Ayrıntılar** (kapalı): saat, proje, adımlar (her satır bir adım), not. Sonra = Gelen kutusu ya da seçilen proje. Seçilen proje aktif değilse altında «Proje beklemede: Bugün'de görünmez» (bir gün ve arşiv için de duruma göre) yazar; rutinde yazmaz (DNT-36).
- **Düzenleme** aynı sayfanın dolu hâlidir. Kalan alanlar **Gelişmiş** altında (kapalı): başka gün, son tarih, öncelik, etiket, enerji, bağlam, renk/emoji, bağlantı, ek, miktar hedefi, cihazlar, süre kayıtları; rutinde özel tekrar, seri, duraklatma. Dolu gelişmiş alan varsa kısa özet satırı bunu söyler.
- «Ne zaman» Tekrarla'ya (ya da tersine) çevrilirse iş türü değişir: eski kayıt çöpe gider, «Geri al» döndürür, ekler taşınır.

### 3.10 Toplu ekleme
Proje menüsünden: çok satırlı yapıştırma (ENGINES §13) + «AI için istem kopyala» + önizleme.

### 3.11 İstatistik
Üstte aralık (Gün · Hafta · Ay · Tümü) ve proje filtresi. Sekmeler:
- **Genel:** tamamlanan sayısı, odak süresi, seri özeti.
- **Projeler:** proje başına süre, tempo grafikleri (beklenen vs gerçek).
- **Zaman:** tahmin vs gerçek (doğruluk %), saat ısı haritası (Faz 3.4).
- **Rutinler:** tamamlanma oranı, seriler, kontrol maddesi sıklığı (Faz 3.4).
- **Haftalık özet** (Faz 3.4).
Oyunlaştırma açıksa: seviye/XP çubuğu, rozetler, (ağır modda) puan bakiyesi ve **Ödül dükkânı** (kendi ödüllerini tanımla, puanla "satın al").

### 3.12 Ayarlar — DNT-34 F4
Ana sayfada 10 satır: tema, açık/koyu, metin boyutu, gün sonu, hatırlatmalar, sabah ve akşam planlama bildirimi, süre dolunca ses ve titreşim, **Gelişmiş**. Gelişmiş: kayıt defterindeki diğer bütün ayarlar gruplu, arama (hepsinde arar) ve araçlar. Her satır: ad, kısa açıklama, değer, «varsayılana dön».

### 3.13 Diğer ekranlar
Çöp kutusu (30 gün, geri yükle/kalıcı sil) · Geçmiş/Logbook (tarih gruplu tamamlananlar) · Arama (tüm içerik) · Haftalık değerlendirme · Tema galerisi · Onboarding (3 ekran + örnek veri) · Yedekleme/geri yükleme · Hata günlüğü görüntüleyici · Samsung pil rehberi.

## 4. Bildirimler ve sistem yüzeyleri

| Yüzey | Ayrıntı |
|---|---|
| Zamanlayıcı bildirimi | Sürekli; başlık = görev, metin = proje; geri sayan chronometer (aşımda ileri); eylemler: Duraklat/Devam · Bitir · +5 dk. Bitir işi de tamamlar. Düğmeye basınca bildirim hemen değişir, veritabanını aynı servis yazar (uygulama kapalıyken de, §4.1). |
| Android 16 Live Update | Aynı bildirim, ilerleme odaklı stil (ProgressStyle) ile kilit ekranı ve durum çubuğu çipinde; eski sürümlerde normal sürekli bildirim. Kotlin köprüsü. |
| Süre doldu | `timer_alert` kanalı, ses + titreşim, tam ekran değil. |
| Hatırlatma çanı | Varsayılan açık, 10 dk; kısa hafif ses. |
| Planlama | Akşam 21:00 "Yarını planla" → dokununca Günü planla. Planlanmadıysa sabah 08:00 "Günü planla". |
| Kalan süre özeti | 17:00, Bugün'deki süre satırının aynısı; sığmıyorsa fazlası. |
| Hatırlatıcılar | Görev saati, son tarihten X gün önce, rutin başlangıcı. |
| Sessiz saatler | 23:00–07:00 (zamanlayıcı hariç). |
| Kesin zamanlama | Mağaza yok → `USE_EXACT_ALARM` izni (kurulumda verilir); yedek olarak `SCHEDULE_EXACT_ALARM` akışı. |
| İzinler | Bildirim izni tanıtımın son ekranında (atlanabilir) ve ilk zamanlayıcıda açıklamayla; izin yoksa Ayarlar → Bildirimler'de «İzin ver», plan bildirimleri açıkken Bugün'de kapatılabilir şerit; "Live Update" izni Android 16'da. |
| Yeniden başlatma | `BOOT_COMPLETED` alıcısı → açık zamanlayıcı ve tüm planlı bildirimler yeniden kurulur. |
| Hızlı ayarlar kutucukları | 1) Şimdi ne yapsam? (uygulamayı öneri sayfasıyla açar) 2) Zamanlayıcı (çalışıyorsa duraklat/devam, değilse son görevi başlatma önerisi). |
| Widget'lar (3) | **Bugün** (boyutlanabilir; üstte çalışan sayaç, altında rutin + iş listesi, ✓ ve ▶) · **Şimdi** (küçük; çalışan sayaç ya da sıradaki iş + ▶) · **Durum simgesi** (1×1). Ayrıntı §4.1. |
| Rahatsız Etme | Opsiyonel: zamanlayıcı başlayınca Rahatsız Etme'yi aç/kapat (izin gerekir). |

### 4.1 Widget'lar ve dokunuş (DNT-34 F5–F8)
- **Veri:** Dart yalnız gerçekleri yollar (`WidgetSnapshot`: işler, kalan süreler, sayacın bitiş anı, sığmamanın başladığı an, gün sınırı, metinler). Yarım yüklenmiş veri yollanmaz. Her veri değişikliğinden sonra tek yenileme üç widget'ı da çizer.
- **Dokunuş:** Kotlin görünümü hemen değiştirir (saklı gerçek + yoldaki dokunuşlar), işi sıraya koyar; tek başsız motor (`surfaceActionMain`) `WorkService` ile veritabanını yazar ve yeni gerçeği yollar. Hata ya da 9 sn sessizlikte görünüm geri döner. Aynı işe 500 ms içinde ikinci dokunuş sayılmaz.
- **Zaman:** bitiş saati, kırmızı durum ve gün değişimi uygulama kapalıyken de doğru kalır (`WidgetClock`: sıradaki ana tek alarm + `TextClock`/`Chronometer`; saat ve saat dilimi değişince yeniden hesaplanır).
- **Görünüm:** sistemin açık/koyu modu ve köşe yarıçapı; dokunma alanı ≥ 48 dp; duraklatılınca gerçek kalan süre. «Şimdi» 230 dp'den genişse Bitir de görünür.
- **Süre satırı** yalnız açık iş güne sığmayınca kırmızıdır; geciken iş kendi satırında kırmızıdır (DNT-36).
- **Durum simgesi:** sarı çember = açık iş var; yalnız tik = bitti; kırmızı = son tarihi geçmiş iş var ya da tahmini bitiş gün sonunu aşıyor.
- **Kutucuklar ve bildirim** aynı sıradan geçer.

## 5. Ayarlar kayıt defteri (gruplar ve varsayılanlar)

> DNT-34: arayüzden kalkan ayarların saklı değerleri veritabanında durur, artık okunmaz. Varsayılana eşit seçim saklanmaz.

| Grup | Ayar → varsayılan |
|---|---|
| **Görünüm** | Tema → Sade · Açık/koyu → Sistem · Yazı tipi → temanın · Metin boyutu → %100 · Vurgu rengi → temanın · Yoğunluk → rahat · Köşe yuvarlaklığı → temanın · Liste stili (çizgili/kartlı) → temanın · Hafta başlangıcı → Pazartesi (yalnız görünüm, C36) · Saat biçimi → 24 sa · Yüksek kontrast → kapalı · AMOLED siyah → kapalı · Titreşim → açık |
| **Bugün ekranı** | Sağa kaydır → tamamla · Sola kaydır → ertele (rutinde her zaman «Bugün atla») |
| **Görevler** | Zamanlayıcının varsayılan süresi (tahmini olmayan iş) → 25 dk · Öncelik sistemi → 3 seviye · Fotoğrafları küçült → açık · Çöp kutusu süresi → 30 gün |
| **Zaman** | Gün başlangıcı → 04:00 · Gün sonu → 23:00 |
| **Zamanlayıcı** | Hatırlatma çanı → açık · Çan aralığı → 10 dk · Süre dolunca ses → açık · Titreşim → açık · Pomodoro → kapalı (25/5) · Rahatsız Etme → kapalı · Live Update → açık (Android 16) |
| **Bildirimler** | Akşam planlama → açık, 21:00 · Sabah planlama (akşam yapılmadıysa) → açık, 08:00 · Kalan süre özeti → açık, 17:00 · Haftalık değerlendirme → açık, Pazar 20:00 · Boşta dürtmesi → kapalı (2 sa) · Sessiz saatler → açık, 23:00–07:00 · Son tarih hatırlatması → 1 gün önce |
| **Rutinler** | Seri affediciliği → haftada 1 · Adım geçişi → elle · Tempo toleransı → %10 |
| **Oyunlaştırma** | Seviye → Kapalı · Konfeti → kapalı |
| **Cihaz** | Bu cihazın sınıfı → otomatik (telefon/tablet/masaüstü) · Pil optimizasyonu rehberi |
| **Veri** | Otomatik yedek → açık, günlük, 14 adet · Yedek klasörü → uygulama klasörü (değiştirilebilir) · Dışa aktar (zip/CSV) · İçe aktar · Örnek verileri sil · Hata günlüğü |
| **Masaüstü** (Faz 5) | Sistem tepsisi → açık · Global kısayol → Ctrl+Alt+Boşluk · Başlangıçta aç → kapalı · Windows bildirimleri → açık |

## 6. Tema sistemi — 5 tema (DNT-6) ve görsel kalite kuralları
**Token'lar:** renk şeması (açık/koyu), vurgu (temanın paletinden), yüzey tonları, font ailesi + ölçek, köşe yarıçapı, boşluk/yoğunluk, kenarlık, gölge, liste stili, ikon çizgi kalınlığı, proje renk paleti, animasyon eğrisi.
**Temalar** (referans: "task_flow — 5 tema taslağı" tuvali; her biri açık + koyu):
| Tema | His | Font | Karakter |
|---|---|---|---|
| **Sade** (varsayılan) | Things | Inter | Beyaz zemin, ince çizgiler, tek vurgu, koyu zamanlayıcı kartı, bol boşluk |
| **Belge** | Notion | Inter | Sıcak nötr griler, belge başlığı + özellik satırları, açılır başlıklar, kare onay kutuları, yumuşak renkli etiketler |
| **Gece** | Linear / Akiflow | Inter + JetBrains Mono (kimlikler) | Koyu, yoğun, ince kenarlıklar, öncelik çubukları, görev kimlikleri (TEZ-12), masaüstü dostu |
| **Akış** | Structured | Manrope | Hafta şeridi, dikey zaman çizelgesi, süreye göre uzayan renkli kapsüller, "şimdi" çizgisi, yüzen sekme çubuğu |
| **Pastel** | modern pastel | Plus Jakarta Sans | Lavanta zemin, yuvarlak beyaz kartlar, pastel rutin kartları, günlük halka göstergesi |
**Kesin ayarlar:** tema · açık/koyu/sistem (Gece'de AMOLED) · metin boyutu (sistem + uygulama içi çarpan) · vurgu rengi (temanın 4 seçeneği) · yüksek kontrast (erişilebilirlik) · dinamik renk (isteğe bağlı).
**Görsel kalite kuralları (her ekran için zorunlu):**
1. Varsayılan Material bileşen görünümü kullanılmaz; tüm bileşenler tasarım kitinden gelir.
2. 4/8 px boşluk ızgarası; tutarlı köşe yarıçapları; ekranda en fazla **bir** vurgu rengi (proje renkleri hariç).
3. Tipografi hiyerarşisi: en fazla 3 boyut + 2 ağırlık bir ekranda; sayılar tabular.
4. Emoji arayüz ikonu olarak kullanılmaz (kullanıcının görev/proje emojisi hariç); ikonlar tek bir çizgi ikon setinden, gömülü.
5. Koyu tema, açık temanın basit tersi değil; ayrı ayarlanmış yüzey tonları.
6. Metin kontrastı ≥ 4.5:1 (küçük gri etiketler dahil); dokunma alanı ≥ 48 dp (C34).
7. Hareketler 150–400 ms, tutarlı eğri; 60 fps; "azaltılmış hareket" sistem ayarına uyum.
8. Boş durumlar sade metin + ince çizgi illüstrasyon; çizgi film/çocuksu görsel yok.
**Gömülü fontlar:** Inter, Manrope, Plus Jakarta Sans, JetBrains Mono (OFL). Önceden gömülen Nunito, Roboto, Source Serif, Caveat 0.4'te değerlendirilip kullanılmayanlar kaldırılır.

### 6.1 Görsel cila ve şema karşılaştırması (DNT-31, 2026-12-08)
`docs/design/ref` şemalarıyla ekran ekran karşılaştırıldı. Ortak kurallar: sekme başlığı her sekmede aynı (`PageHeader`); bilgi grupları kartta (`AppCard`: temanın gölgesi, gölgesiz temada ince çerçeve); bölüm başlığının üstünde `sectionGap`; satırlarda dikey `rowPaddingV − 4`; sayfa içi görünümler altı çizili sekme (`AppTabStrip`), süzgeçler çip; satır bilgisi "…" ile kesilmez, sarılır.

| Ekran | Şemadan fark / düzeltme (neden) |
|---|---|
| **Güvenli alan** | Bugün ve İstatistik durum çubuğunun altından başlıyordu; her rota, dört yerleşimde (telefon/tablet, dikey/yatay) `test/accessibility/safe_area_test.dart` ile denetlenir. Alt sayfalar sistem gezinme çubuğunun üstünde biter. |
| **Bugün başlığı** | Şemadaki gibi tarih + büyük «Bugün» + ana düğme; Gece'de tek satır, Pastel'de selamlama ve tam genişlik düğme. «Planlanan: X» satırı kaldırıldı: bütçe özetindeki rakamdan farklıydı (C20 (8) geçiciydi). Pastel selamlamasında ad yok (ad ayarı yok). Belge'nin yol çubuğu/sayfa ikonu ve Akış'ın hafta şeridi yapılmadı (üstte yer kaplar; hafta Takvim'de). |
| **Bugün gövdesi** | Sayfa tek parça kayar, yalnız çalışan zamanlayıcı kartı yapışkan (§3.1). Bütçe çubuğunun dolgusu hiç çizilmiyordu (yükseklik 0) — düzeltildi; «Kalan zaman/iş» özetin içinde. Rutin satırı iki satır: bölümün söylediği («Bugün», gün dilimi) tekrarlanmaz. Belge ve Gece'de «Projeler» etiketi yok, her proje kendi bölümüdür. İzin şeridi tam genişlik, tek satır. Pastel'in 2 sütunlu rutin kartları yapılmadı (seri rozeti, ▶ ve 1.5× yazı sığmıyor). |
| **Projeler** | Satır yerine kart: sol renk şeridi, ilerleme çubuğu, görev/kalan süre ve son tarih ayrı satırlarda (gecikmiş kırmızı); görevsiz projede «Henüz görev yok». |
| **Takvim** | Ay adı sekme başlığı, oklar sağda; seçili gün paneli kartta; hücre yuvarlatılmış kare (tam daire doluluk çubuğunu kesiyordu); boş günde çubuk izi yok. |
| **İstatistik** | Sekmeler üstte (altı çizili), dönem ve proje süzgeci altında; sayı kutuları eşit genişlikte. |
| **Ayarlar** | Her grup bir kartta. |
| **Proje sayfası** | Büyük ad + renk noktası, tam genişlik ilerleme çubuğu, sarılan bilgi satırı. |
| **Diğer** | Haftalık değerlendirme, süre bütçesi ve yedekleme blokları kartta; bütçedeki «✓» yazısı yerine ikon (bazı temaların yazı tipinde glif yok); büyüyen liste satırı artık yalnız büyürken kırpar (kart gölgesi kesiliyordu). Görev sayfası ve tanıtım şema ilkelerine zaten uyuyordu. |

## 7. Masaüstü (Windows) özel davranışlar (Faz 5)
- Pencere boyutu/konumu hatırlanır; minimum 800×600.
- Klavye: `Ctrl+N` hızlı ekle · `Ctrl+K` komut çubuğu (ara, git, başlat) · `Space` seçili görevi başlat/duraklat · `Ctrl+Enter` tamamla · `1–5` sekmeler · `Ctrl+F` ara.
- Sistem tepsisi: çalışan zamanlayıcı süresi ipucunda; menü: Duraklat/Bitir, Şimdi ne yapsam, Hızlı ekle, Çık.
- Global kısayol: hızlı ekleme penceresi (uygulama arka plandayken).
- Windows bildirimleri: hatırlatıcılar ve süre doldu.
- Cihaz kapsamı: `visible_on` masaüstü bitini içermeyen öğeler (ör. spor) gizli.

## 8. Web (Faz 7)
Çevrimdışı PWA; Drift'in web (WASM) sürücüsü; service worker ile tam çevrimdışı; ilk sürümde yedek dosyasıyla veri alır. Bildirim/widget yok.

## 9. Erişilebilirlik ve yerelleştirme
Sistem yazı ölçeğine uyum (1.0–2.0 golden testleri) · tüm dokunulabilir öğelerde semantik etiket · en az 48 dp dokunma alanı · renk tek başına anlam taşımaz (simge + metin) · Türkçe tarih/sayı biçimleri (`intl`, `tr_TR`) · 24 saat · hafta pazartesi.

## 10. Hata durumları ve sağlamlık
- DB migration hatası → uygulama açılmadan önce otomatik yedek alınır, hata ekranı + günlük.
- Bildirim izni reddedildi → zamanlayıcı uygulama içinde çalışır, kalıcı uyarı şeridi.
- Ek dosyası kayıp → yer tutucu + "yeniden ekle".
- Saat dilimi/sistem saati değişimi → planlı bildirimler yeniden hesaplanır.
