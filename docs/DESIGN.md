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

### 2.1 Telefon (dikey)
Alt sekme çubuğu (5): **Bugün · Takvim · Projeler · İstatistik · Ayarlar**. Sağ altta yüzen **+** (hızlı ekleme) — Bugün, Takvim ve Projeler sekmelerinde görünür.
- Sekmeler kendi gezinme yığınlarını korur (StatefulShellRoute.indexedStack).
- Derin bağlantılar: `taskflow://timer`, `taskflow://suggest`, `taskflow://task/<id>` (bildirim, widget ve kutucuklar için).

### 2.2 Tablet (≥ 600 dp) ve masaüstü
- Alt çubuk yerine sol **NavigationRail**.
- ≥ 840 dp: iki panel — sol liste, sağ detay/zamanlayıcı. Takvim sekmesinde sol takvim, sağ seçili günün listesi.
- Yatay mod yalnızca tablet ve masaüstünde.

## 3. Ekranlar

### 3.1 Bugün
**Üst şerit:** mantıksal tarih · bütçe çubuğu (Kullanılabilir · Rutinler · İşler · Boşta; dokununca ayrıntı) · **"Şimdi ne yapsam?"** butonu · görünüm geçişi **Liste | Zaman çizelgesi**.
**Çalışan zamanlayıcı kartı** (varsa, yapışkan): görev, kalan/aşım süresi, Duraklat/Bitir/+5.
**Bölümler** (ENGINES §4 sırasıyla, boş bölüm görünmez):
1. Rutinler (gün dilimi başlıkları) — satır: emoji, ad, süre, ▶; zincir/spor rutininde dokununca **Rutin yürütücü** açılır.
2. Kontroller — satır: ad + iki küçük buton **✓ Yaptım / — Gerek yok**.
3. Projeler — proje başlığı (renk şeridi, emoji, ad, ilerleme mini çubuğu, kalan süre); **dokun = aç/kapa**, **basılı tut = düzenleme modu**; altında girintili işler (sıralı projede aktif iş net + sıradakiler soluk + "+N"); tempo hedefli projede başlık altında "Bugün: 3 sayfa (1/3)" satırı.
4. Inbox (bugüne planlananlar).
5. Bugün tamamlananlar (kapalı satır).
6. Vakit kalırsa — havuzlardan 1 öğe (ayarlanabilir), soluk tonda; 'başka göster' ve ▶. Plan bitince vurgulu, 'Bugünlük plan tamam — vaktin varsa:' başlığıyla (DNT-14, ENGINES §4.7).
**Görev satırı:** ✓ dairesi · başlık · (doluysa) süre çipi, öncelik işareti, son tarih rozeti (gecikmiş = kırmızı), ek simgesi · sağda **▶**.
- Dokun → görev detayı (alttan açılan sayfa, telefonda tam ekrana genişler). Ayarda "dokununca başlat" seçiliyse dokunma ▶ gibi davranır, detay uzun basmayla.
- Sağa kaydır → tamamla · sola kaydır → ertele menüsü (Yarın / Haftaya / Tarih seç / Inbox'a). Yönler ayarlanabilir.
**Tamamlama animasyonu (D3):** hafif titreşim → üstü çizili + bulanıklaşma (300 ms) → "Tamamlananlar" satırına kayma (400 ms) → sıradaki iş yukarı kayar ve 1 sn vurgulanır → 4 sn "Geri al" çubuğu. Proje bitince konfeti (ayar).
**Zaman çizelgesi görünümü:** dikey saat ekseni; kesin saatli rutinler sabit blok; diğer açık öğeler "şimdi"den başlayarak sırayla tahmini süreleriyle akar; en altta "Tüm işler ~19:40'ta biter". Tablette liste ile yan yana gösterilebilir.

### 3.2 Dünden kalanlar (gün ilk açılışında, varsa)
Kart listesi: her görev için Devret / Ertele / Bırak; üstte "Hepsini devret". Tamamlanınca `carryover_resolved_at`.

### 3.3 Günü planla (akşam/sabah bildiriminden veya Bugün menüsünden)
1. Yarının (sabahsa bugünün) kullanılabilir süresi — tek dokunuşla değiştir.
2. Otomatik gelenler: rutinler, projelerin sıradaki işleri, tempo kotaları.
3. "Bugün'e ekle" — Inbox ve projelerden seçim.
4. Bütçe önizlemesi + aşırı planlama uyarısı.
5. **Planı onayla** → `planned_at`.

### 3.4 Şimdi ne yapsam?
Alttan sayfa: **Ne kadar vaktin var?** (15 · 30 · 45 · 60 · 90 · özel; varsayılan "kalan boşta süre") → **Enerjin?** (atlanabilir) → tek **öneri kartı**: emoji + proje + başlık + süre + 1-2 "neden" etiketi · **▶ Başla** · **↻ Başka öner** · **✕ Bugün değil**. Sığmayan iş varsa "alt adımlara böl" önerisi.

### 3.5 Zamanlayıcı ekranı
Büyük halka sayaç (geri sayım → aşımda renk değişir ve ileri sayar), görev adı, alt adımlar (işaretlenebilir), Duraklat / Bitir / +5 / İptal; Pomodoro modunda tur göstergesi. Bitirince: görev tamamlansın mı → (tempo varsa) "Kaç [birim]?" → "Sıradaki: … Başlat?".

### 3.6 Rutin yürütücü (zincir ve spor)
Tam ekran adım adım: şu anki adım (görsel varsa büyük), süre sayacı, sıradaki adım önizlemesi; Tamam / Atla / Süre değiştir / Adım ekle. `advance_mode = auto` ise süre bitince otomatik geçer. **Spor:** adım = hareket; set satırları (hedef tekrar/ağırlık, yapılanı gir), set bitince dinlenme sayacı; o güne ait program (`weekday_mask`) uygulanır; geçen seferin değerleri gri yazılı gösterilir.

### 3.7 Takvim
Ay görünümü (varsayılan) + hafta görünümü. Gün hücresinde: proje bitiş noktaları (renkli), kilitli gün tarama deseni, hatırlatma işaretleri, bütçe doluluk mini çubuğu. Seçili gün alt panelde: o günün bitişleri ("Fizik — 4 gün kaldı · günde 3 sayfa"), planlanan görevler, rutin özeti. Uzun basma → **Günü kilitle** (tam/kısmi, aralık seç, not). Geriye dönük kilit en fazla 7 gün.

### 3.8 Projeler sekmesi
Üst geçiş: **Projeler | Rutinler | Inbox**. Arama çubuğu ve hızlı filtreler (durum, süre ≤ X, bağlam, öncelik).
- **Projeler:** durum grupları (Aktif / Beklemede / Bir gün / Arşiv katlı); kart: renk, emoji, ad, ilerleme, kalan süre, bitiş tarihi + kalan gün, tempo durumu. Basılı tut → proje düzenleme sayfası (tüm alanlar).
- **Proje detayı:** görev listesi (sıralı/serbest), "Beklemede" grubu, "✓ N tamamlandı" satırı, üst menü: düzenle, toplu ekle (yapıştır), şablon olarak kaydet, arşivle, sil. Düzenleme modunda ☰ ile sürükle, çoklu seçim, toplu süre.
- **Rutinler:** tür ve gün dilimine göre liste; seri rozeti; duraklat (ileri/geri ≤7 gün); şablondan ekle.
- **Inbox:** tarihsiz/tarihli tekil işler; projeye taşı.

### 3.9 Görev detayı / düzenleme
Başlık (her zaman) + **"Alan ekle"** çip satırı: Süre · Not · Alt adımlar · Öncelik · Son tarih · Planlanan gün · Etiket · Enerji · Bağlam · Renk/Emoji · Bağlantı · Ek · Tempo hedefi · Cihazlar. Sadece doldurulan alanlar kart olarak görünür (C3 "boşsa görünmez"). Ekler: kamera / galeri / dosya; küçük resim ızgarası; dokununca tam ekran / harici uygulamada aç. Oturum geçmişi ve süre düzenleme bu sayfanın altında.

### 3.10 Hızlı ekleme (+)
Tek satır metin + çip satırı (Süre · Proje · Tarih · Öncelik · Daha fazla). Hedef: Inbox (varsayılan) veya seçili proje. "Toplu" anahtarı → çok satırlı yapıştırma (ENGINES §13) + **"AI için istem kopyala"** + önizleme.

### 3.11 İstatistik
Üstte aralık (Gün · Hafta · Ay · Tümü) ve proje filtresi. Sekmeler:
- **Genel:** tamamlanan sayısı, odak süresi, bütçe kullanımı (planlanan vs kullanılan), seri özeti.
- **Projeler:** proje başına süre, tempo grafikleri (beklenen vs gerçek).
- **Zaman:** tahmin vs gerçek (doğruluk %), saat ısı haritası (Faz 3.4).
- **Rutinler:** tamamlanma oranı, seriler, kontrol maddesi sıklığı (Faz 3.4).
- **Haftalık özet** (Faz 3.4).
Oyunlaştırma açıksa: seviye/XP çubuğu, rozetler, (ağır modda) puan bakiyesi ve **Ödül dükkânı** (kendi ödüllerini tanımla, puanla "satın al").

### 3.12 Ayarlar
Gruplar ve arama (X9). Her satır: ad, kısa açıklama, değer, "varsayılana dön". Ayar kayıt defterindeki tüm ayarlar burada otomatik listelenir. Gruplar ve içerik → §5.

### 3.13 Diğer ekranlar
Çöp kutusu (30 gün, geri yükle/kalıcı sil) · Geçmiş/Logbook (tarih gruplu tamamlananlar) · Arama (tüm içerik) · Haftalık değerlendirme · Tema galerisi · Onboarding (3 ekran + örnek veri) · Yedekleme/geri yükleme · Hata günlüğü görüntüleyici · Samsung pil rehberi.

## 4. Bildirimler ve sistem yüzeyleri

| Yüzey | Ayrıntı |
|---|---|
| Zamanlayıcı bildirimi | Sürekli; başlık = görev, metin = proje; geri sayan chronometer (aşımda ileri); eylemler: Duraklat/Devam · Bitir · +5 dk. Eylemler uygulama kapalıyken de çalışır (arka plan işleyici → DB). |
| Android 16 Live Update | Aynı bildirim, ilerleme odaklı stil (ProgressStyle) ile kilit ekranı ve durum çubuğu çipinde; eski sürümlerde normal sürekli bildirim. Kotlin köprüsü. |
| Süre doldu | `timer_alert` kanalı, ses + titreşim, tam ekran değil. |
| Hatırlatma çanı | Varsayılan açık, 10 dk; kısa hafif ses. |
| Planlama | Akşam 21:00 "Yarını planla" → dokununca Günü planla. Planlanmadıysa sabah 08:00 "Günü planla". |
| Kalan süre özeti | 17:00 "Bugün 2 sa 10 dk boş zamanın, 3 sa 20 dk işin kaldı". |
| Hatırlatıcılar | Görev saati, son tarihten X gün önce, rutin başlangıcı. |
| Sessiz saatler | 23:00–07:00 (zamanlayıcı hariç). |
| Kesin zamanlama | Mağaza yok → `USE_EXACT_ALARM` izni (kurulumda verilir); yedek olarak `SCHEDULE_EXACT_ALARM` akışı. |
| İzinler | Bildirim izni tanıtımın son ekranında (atlanabilir) ve ilk zamanlayıcıda açıklamayla; izin yoksa Ayarlar → Bildirimler'de «İzin ver», plan bildirimleri açıkken Bugün'de kapatılabilir şerit; "Live Update" izni Android 16'da. |
| Yeniden başlatma | `BOOT_COMPLETED` alıcısı → açık zamanlayıcı ve tüm planlı bildirimler yeniden kurulur. |
| Hızlı ayarlar kutucukları | 1) Şimdi ne yapsam? (uygulamayı öneri sayfasıyla açar) 2) Zamanlayıcı (çalışıyorsa duraklat/devam, değilse son görevi başlatma önerisi). |
| Widget'lar (sırasıyla) | 1) Şimdi ne yapsam? butonu 2) Çalışan zamanlayıcı 3) Süre bütçesi 4) Bugün listesi (✓ ile tamamlama) 5) Tempo kartı 6) Rutin ilerlemesi. Ön ayar renklerine uyar. |
| Rahatsız Etme | Opsiyonel: zamanlayıcı başlayınca Rahatsız Etme'yi aç/kapat (izin gerekir). |

## 5. Ayarlar kayıt defteri (gruplar ve varsayılanlar)

| Grup | Ayar → varsayılan |
|---|---|
| **Görünüm** | Arayüz ön ayarı → Material · Tema → Sistem · AMOLED siyah → kapalı · Dinamik renk → kapalı · Vurgu rengi → ön ayarın · Yazı tipi → ön ayarın · Yoğunluk → normal · Köşe yuvarlaklığı → ön ayarın · Liste stili (liste/kart) → ön ayarın · Animasyonlar → açık · Konfeti → açık · Titreşim → açık |
| **Bugün ekranı** | Varsayılan görünüm → Liste · Sıradakilerin görünümü (D2) → "aktif + 3 soluk + N" · Soluk sayısı → 3 · Serbest projelerden ilk işi göster → açık · Bölüm sırası → F1 · Satıra dokunma → detay · Sağa kaydır → tamamla · Sola kaydır → ertele |
| **Görevler** | Varsayılan süre → 25 dk · Süre çipleri → 5/10/15/25/45/60/90 · Öncelik sistemi → 3 seviye · Fotoğrafları küçült → açık · Çöp kutusu süresi → 30 gün |
| **Zaman ve bütçe** | Gün başlangıcı → 04:00 · Haftanın günlerine kullanılabilir süre → hafta içi 6 sa, cumartesi 8 sa, pazar 6 sa · Uyanık aralığı modu → kapalı (08:00–23:00) · Hafta başlangıcı → Pazartesi · Saat biçimi → 24 sa |
| **Zamanlayıcı** | Hatırlatma çanı → açık · Çan aralığı → 10 dk · Süre dolunca ses → açık · Titreşim → açık · Pomodoro → kapalı (25/5) · Bitince sıradakini öner → açık · Rahatsız Etme → kapalı · Live Update → açık (Android 16) |
| **Bildirimler** | Akşam planlama → açık, 21:00 · Sabah planlama (akşam yapılmadıysa) → açık, 08:00 · Kalan süre özeti → açık, 17:00 · Haftalık değerlendirme → açık, Pazar 20:00 · Boşta dürtmesi → kapalı (2 sa) · Sessiz saatler → açık, 23:00–07:00 · Son tarih hatırlatması → 1 gün önce |
| **Rutinler** | Seri affediciliği → haftada 1 · Varsayılan zincir geçişi → elle · Tempo toleransı → %10 |
| **Oyunlaştırma** | Seviye → Hafif |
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
