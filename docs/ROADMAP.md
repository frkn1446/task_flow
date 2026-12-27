# task_flow — Yol Haritası (ROADMAP)

> **Yürütme sırası (DNT-27):** Faz 1 → 2 → 3 → 4 (tek cihazda tam uygulama; Faz 4 sonunda nihai release APK + `nihai.md`, DUR) → Faz 6 (senkron) → Faz 5 (Windows) → Faz 7 (web). Numaralar değişmez. **Sıradaki alt faz: 6.0** (Faz 5 belgede önce yazılı olsa da Faz 6'dan sonra yapılır).
> **İş listesi budur.** uygulayıcı adımları sırayla yapar, bitince `- [ ]` → `- [x]` işaretler.
> İlerleme % = işaretli adım / toplam adım (`dart run tool/progress.dart`).
> Her **alt faz** sonunda RAPOR + DUR (çalışma yönergesi §4, §6). Her **faz** sonunda `docs/manual_checks/faz-N.md`.
> Bir adım "bitti" = kod + testleri + `tool/check.ps1` yeşil + commit.
> Referanslar: D = DESIGN, E = ENGINES, M = DATA_MODEL, K = DECISIONS.

---

## Faz 0 — Temel

### 0.1 Proje iskeleti
Ref: D §1, K §2
- [x] 0.1.1 `flutter create --org com.furkan --project-name task_flow --platforms android,windows,web .` (mevcut çalışma yönergesi ve `docs/` korunur); `git init`, `.gitignore`, ilk commit
- [x] 0.1.2 `pubspec.yaml`: D §1.3 paket seti (en güncel kararlı sürümler; sürümleri K §8'e yaz); `very_good_analysis`; `analysis_options.yaml`
- [x] 0.1.3 Klasör yapısı (D §1.1) + her klasörde boş `README` yerine iskelet dosyaları
- [x] 0.1.4 l10n kurulumu (`l10n.yaml`, `app_tr.arb`, `app_en.arb` iskelet), `intl` `tr_TR`
- [x] 0.1.5 Gömülü fontlar (`assets/fonts/`: Inter, Nunito, Roboto, Source Serif, JetBrains Mono, Caveat + OFL lisans dosyaları)
- [x] 0.1.6 `tool/check.ps1`: `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test` (birim+widget+golden), motor kapsam kontrolü (`lib/core/engines` %100), ağ yalıtım kontrolü (release manifestinde `INTERNET` yok + `lib/` içinde `http`/`HttpClient` araması), motorlarda yasaklı import kontrolü
- [x] 0.1.7 `tool/progress.dart`: ROADMAP'teki `- [x]` / toplam adım sayısını ve faz bazlı yüzdeleri yazdırır (+ birim testi)
- [x] 0.1.8 Android: `minSdk 31`, `targetSdk`/`compileSdk` en güncel (≥ 36), uygulama adı "task_flow", ikon yer tutucu
**Kabul:** `tool/check.ps1` yeşil · `flutter build apk --debug` ve `flutter build windows` başarılı · progress betiği doğru sayıyor.

### 0.2 Teknik doğrulama (spike) — riskli konuları önce kanıtla
Ref: K §8. Her madde için `spikes/` altında küçük kanıt kodu + K §8 tablosuna sonuç. Spike kodu sonra silinir ya da gerçek koda taşınır.
- [x] 0.2.1 Projeye `patrol` paketinin eklenmesi ve yapılandırması (emülatör `task_flow_telefon` ve Patrol CLI kurulum betiğiyle hazır); örnek Patrol testi (izin penceresi onaylama + bildirim paneline bakma) emülatörde geçiyor
- [x] 0.2.2 `flutter_local_notifications`: geri sayan chronometer'lı sürekli bildirim + 3 eylem butonu; eylem uygulama **kapalıyken** arka plan işleyicisinde çalışıyor
- [x] 0.2.3 Arka plan işleyiciden Drift veritabanına güvenli yazma (izolatlar arası paylaşım; `drift_flutter` paylaşım seçeneği veya eşdeğeri) — ana uygulama açıkken ve kapalıyken
- [x] 0.2.4 Android 16 ilerleme odaklı bildirim (Live Update) için Kotlin MethodChannel köprüsü; `POST_PROMOTED_NOTIFICATIONS`; desteklenmeyen sürümde normal bildirime düşme; doğrulama `task_flow_telefon_36_1` AVD'sinde (DNT-3)
- [x] 0.2.5 `USE_EXACT_ALARM` ile kesin zamanlı bildirim + `BOOT_COMPLETED` sonrası yeniden kurma
- [x] 0.2.6 Golden test altyapısı gömülü fontlarla, Windows'ta deterministik
- [x] 0.2.7 Release APK manifestinde `INTERNET` izninin olmadığının otomatik doğrulanması
- [x] 0.2.8 Flutter 3.50 `material_ui` uyumluluk taraması: DESIGN §1.3'teki üçüncü taraf paketler (`flutter_local_notifications`, `home_widget`, `image_picker`, `file_picker`, `flutter_image_compress`, `fl_chart`, `confetti`, `dynamic_color`, `archive`, `patrol`) ayrı bir dalda eklenip debug APK + Windows derlemesi geçiyor mu doğrula; sorunlu paket için çözüm (köprü / alternatif) DECISIONS §8'e; sonra dalı at (C1: asıl ekleme ilk kullanıldığı adımda)
**Kabul:** K §8 tablosu dolu; her maddenin sonucu "çalışıyor" ya da "alternatif seçildi: …". Engel varsa RAPOR'da çözüm seçenekleri.

### 0.3 Çekirdek altyapı
Ref: D §1, M §1–2, §7, E §0–1, §12
- [x] 0.3.1 `Clock`, `FixedClock`, `LogicalDate`, süre formatlayıcı (`1 sa 40 dk`) + testler
- [x] 0.3.2 Mantıksal gün motoru (E §1) + testler
- [x] 0.3.3 UUID v7 üretici, kesirli sıra anahtarı (E §12) + testler
- [x] 0.3.4 Drift veritabanı: `SyncColumns` mixin, `app_meta`, `settings`, `ui_state` tabloları; cihaz kimliği ve cihaz sınıfı tespiti (telefon/tablet: en kısa kenar ≥ 600 dp → tablet)
- [x] 0.3.5 Migration altyapısı + şema dışa aktarma (`drift_dev schema dump`) + migration test iskeleti
- [x] 0.3.6 Ayar kayıt defteri (anahtar, tip, varsayılan, kapsam, grup, ARB anahtarı) + ayar deposu (varsayılandan farklıysa yaz) + Riverpod sağlayıcıları + testler
- [x] 0.3.7 Yerel günlük (dosyaya, 7 gün döner) + global hata yakalama
- [x] 0.3.8 go_router + StatefulShellRoute: 5 sekme (Bugün, Takvim, Projeler, İstatistik, Ayarlar) boş ekranlarla; yüzen "+"; tablet/masaüstünde NavigationRail; derin bağlantı şeması (`taskflow://`)
- [x] 0.3.9 Tema motoru iskeleti: 5 temalı token sistemine uygun token sınıfı (`docs/design/TOKENS.md`), Sade açık/koyu dolu, diğer 4 tema kayıtlı ama boş; sistem/elle tema seçimi
- [x] 0.3.10 Ayarlar ekranı iskeleti: kayıt defterinden otomatik gruplu liste + arama + "varsayılana dön" (ilk ayarlar: tema, gün başlangıcı, varsayılan süre)
- [x] 0.3.11 Ortak bileşenler: boş durum, onay diyaloğu, "Geri al" snackbar servisi, alttan sayfa iskeleti
- [x] 0.3.12 Kabuk golden testleri (telefon dikey, tablet yatay; açık/koyu)
**Kabul:** Uygulama açılıyor, 5 sekme gezilebiliyor, tema değişiyor ve kalıcı, ayar araması çalışıyor, testler yeşil.

### 0.4 Tasarım temeli (DNT-6, DNT-7)
Ref: D §6, "task_flow — 5 tema taslağı" tuvali
- [x] 0.4.1 Token sistemi (renk, tipografi, boşluk, köşe, gölge, kenarlık, hareket) + 5 temanın açık/koyu token setleri; fontlar (Inter, Manrope, Plus Jakarta Sans, JetBrains Mono) gömülü, kullanılmayanlar çıkarılır
- [x] 0.4.2 İkon seti (tek çizgi ikon ailesi, gömülü, ağsız) + ikon bileşeni
- [x] 0.4.3 Bileşen kiti: görev satırı (tüm durumlar), proje başlığı, bölüm başlığı, çip, düğme türleri, kontrol maddesi satırı, zamanlayıcı kartı/halkası, bütçe göstergesi, alt sayfa, sekme çubuğu (tema bazlı varyant), yüzen ekleme düğmesi, boş durum
- [x] 0.4.4 Tema seçici + açık/koyu/sistem + metin boyutu + vurgu rengi + yüksek kontrast ayarları (ayar kayıt defterine)
- [x] 0.4.5 Bileşen galerisi ekranı (geliştirici menüsü) + her bileşen × 5 tema × açık/koyu golden testleri; `docs/screenshots/kit/` PNG dışa aktarımı
- [x] 0.4.6 Görsel kalite kurallarının (D §6) otomatik denetlenebilen kısımları için test: kontrast oranı, dokunma alanı, varsayılan Material bileşeni kullanımının taranması
- [x] 0.4.7 Görsel denetim düzeltmeleri (DNT-16) + genel bakış görsellerinin yeniden üretimi
**Kabul:** Bileşen galerisi 5 temada açık/koyu doğru görünüyor; ekran görüntüleri denetçiye sunuldu ve onaylandı.

### 0.5 GitHub yayını (DNT-15)
- [x] 0.5.1 Gizlilik taraması: belgelerden ve koddan mutlak yerel yollar (C:\Users\...), kullanıcı adı, makineye özel bilgiler temizlenir; logs/, tmp/, build/, .dart_tool/ git dışında; sır/anahtar yok (taramayla doğrula; geçmiş commit'lerde de kontrol et, varsa RAPOR'a yaz)
- [x] 0.5.2 git user.name / user.email: e-posta olarak Furkan'ın GitHub noreply adresi (Furkan'a sor)
- [x] 0.5.3 README.md (önce İngilizce, sonra Türkçe bölüm): ne olduğu, özellikler, 5 temanın ekran görüntüleri (docs/screenshots/kit/genel_*.png), teknoloji yığını, mimari özet, çevrimdışı ilkesi, geliştirme süreci (uygulayıcı + denetçi döngüsü), lisans
- [x] 0.5.4 LICENSE (MIT, telif sahibi: Furkan)
- [x] 0.5.5 origin = https://github.com/frkn1446/task_flow.git, ilk push (main); kimlik doğrulama Git Credential Manager ile tarayıcıdan (Furkan'a "tarayıcıda açılan GitHub penceresinde onayla" de)
- [x] 0.5.6 Push kuralının çalışma yönergesine işlendiğini doğrula
- [x] 0.5.7 Depo adı temizliği (DNT-18)
**Kabul:** Depo GitHub'da, README ekran görüntüleriyle düzgün, gizlilik taraması temiz.

**→ Faz 0 sonu:** `docs/manual_checks/faz-0.md` (emülatörde açılış, sekme gezinme, tema değiştirme).

---

## Faz 1 — Çekirdek

### 1.1 Projeler
Ref: M §3, E §3, D §3.8, K 4.1–4.2
- [x] 1.1.1 `projects` tablosu + DAO + repository + freezed model
- [x] 1.1.2 Proje oluşturma (sadece ad zorunlu; boş alanlara varsayılan: paletten renk, tip sıralı, durum aktif)
- [x] 1.1.3 Proje düzenleme sayfası (tüm alanlar: ad, açıklama, kategori, renk, emoji, tip, durum, son tarih, tempo hedefi alanları — tempo hesabı Faz 2'de)
- [x] 1.1.4 Projeler sekmesi: durum grupları, kart (ilerleme, kalan süre, son tarih + kalan gün), sıralama (☰, düzenleme modu)
- [x] 1.1.5 Proje durumları ve arşiv; arşivden geri alma
- [x] 1.1.6 Proje silme → çöp kutusu (yumuşak silme; görevleriyle birlikte — görevler 1.2.1'de gelince onlar da çöpe gider)
- [x] 1.1.7 Testler: CRUD, varsayılanlar, durum geçişleri, sıralama kalıcılığı, widget + golden
- [x] 1.1.8 "Vakit kalırsa" havuzları (DNT-14): proje tipi pool; havuz oluşturma (ör. Gereklilik, Hobi); öğe başına tekrarlanabilir (alan `tasks.repeatable` ile 1.2.1'de); havuz başına seçim modu; Projeler sekmesinde ayrı grup
**Kabul:** Proje oluşturma/düzenleme/sıralama/arşiv/silme çalışıyor; sadece ad girilerek proje oluşturulabiliyor.

### 1.2 Görevler, alt adımlar, sıralı akış
Ref: M §3, E §3, D §3.1, §3.9, K 4.1–4.2
- [x] 1.2.1 `tasks`, `checklist_items`, `tags`, `task_tags` tabloları + DAO + repository (+ `tasks.repeatable` DNT-14; proje silinince/geri alınınca görevleri de çöpe/geri: 1.1.6'dan devir) · 1.1'den devir (DNT-19): havuz öğelerinde repeatable; proje yumuşak silinince görevleri de çöpe gider, Geri al ile birlikte döner (testli)
- [x] 1.2.2 Sıralı proje motoru (E §3): aktif/soluk/+N/beklemede/atla + %100 test
- [x] 1.2.3 Proje detay ekranı: görev listesi, sıralı/serbest görünüm, D2 görünüm modları (ayar), "Beklemede" grubu, "✓ N tamamlandı" satırı
- [x] 1.2.4 Görev detay/düzenleme: başlık + "Alan ekle" çipleri; yalnız dolu alanlar görünür; not (URL otomatik bağlantı), alt adımlar (ekle/işaretle/sırala), öncelik (3/4/Eisenhower gösterimi, E §9), son tarih, planlanan gün, etiket, enerji, bağlam, renk/emoji, URL, cihaz görünürlüğü + "sadece bu cihaz"
- [x] 1.2.5 Tamamlama animasyonu (D3) + "Geri al" (4 sn) + titreşim (ayar)
- [x] 1.2.6 Kaydırma hareketleri (sağ = tamamla, sol = ertele menüsü; yönler ayarlanabilir); `postpone_count`
- [x] 1.2.7 Atla / Beklemede eylemleri
- [x] 1.2.8 Proje başlığı etkileşimleri: dokun = aç/kapa (ui_state'te kalıcı), basılı tut = düzenleme modu (☰ sürükle, çoklu seçim, toplu süre, toplu sil)
- [x] 1.2.9 Satıra dokunma davranışı ayarı (detay / doğrudan başlat) — ▶ butonu yer tutucu (zamanlayıcı 1.8'de bağlanır)
- [x] 1.2.10 Testler: motor %100, ekran widget testleri (animasyon sonu, geri al, kaydırma, düzenleme modu), golden
- [x] 1.2.11 Görsel denetim: proje detay ve görev detay ekranlarının 5 tema × açık/koyu ekran görüntüleri `docs/screenshots/1.2/` (RAPOR'da yol) — 1.1'in Projeler sekmesi ve proje düzenleme ekranı da dahil
**Kabul:** Sıralı projede bir iş bitince bulanıklaşıp aşağı iniyor, sıradaki yukarı çıkıyor; geri al sırayı aynen geri getiriyor; atla/beklemede doğru çalışıyor.

### 1.3 Ekler (dosya/fotoğraf)
Ref: M §3 `attachments`, K X7
- [x] 1.3.1 `attachments` tablosu + dosya deposu (`attachments/<id>.<ext>`), sha256
- [x] 1.3.2 Kamera, galeri, dosya seçici; fotoğraf otomatik küçültme (ayar); boyut sınırı yok
- [x] 1.3.3 Küçük resim ızgarası, tam ekran görüntüleme, harici uygulamada açma, silme (çöp kutusuyla tutarlı)
- [x] 1.3.4 Görev, proje, rutin ve rutin adımına ek bağlama (rutin arayüzü → 1.5.3, DNT-21)
- [x] 1.3.5 Testler (depo, küçültme, silme/geri yükleme bütünlüğü)
**Kabul:** Bir göreve kameradan ve dosyadan ek eklenip görüntülenebiliyor; görev silinip geri yüklenince ek de geri geliyor.

### 1.4 Inbox, hızlı ekleme, toplu içe aktarma
Ref: D §3.10, E §13, K M1–M2, T1
- [x] 1.4.1 Inbox listesi (Projeler sekmesinde üçüncü geçiş) + projeye taşıma
- [x] 1.4.2 Hızlı ekleme sayfası: tek satır + çipler (süre çipleri, proje, tarih, öncelik, daha fazla); hedef Inbox/proje
- [x] 1.4.3 Plan içe aktarma ayrıştırıcısı (E §13) + %100 test
- [x] 1.4.4 Toplu yapıştırma ekranı + önizleme + onay; proje içinde "toplu ekle" girişi
- [x] 1.4.5 "AI için istem kopyala" butonu (biçimi anlatan Türkçe istem şablonu, ARB'de)
- [x] 1.4.6 Testler (widget + golden)
- [x] 1.4.7 Havuza toplu ekleme: madde madde liste yapıştır → seçilen havuza öğeler (`# Hobi [havuz]` başlığı da tanınır)
**Kabul:** Bir AI'dan alınmış girintili liste yapıştırılınca proje + görevler + alt adımlar + süreler doğru oluşuyor.

### 1.5 Tekrar motoru ve rutinler
Ref: E §2, §7, M §4, D §3.6, §3.8, K 4.3
- [x] 1.5.1 Tekrar motoru (E §2) + %100 test
- [x] 1.5.2 `routines`, `routine_steps`, `routine_logs`, `routine_pauses`, `templates` tabloları + repository
- [x] 1.5.3 Rutin oluşturma/düzenleme: tür (tekil / zincir / kontrol / spor), kural seçici (tüm tipler), gün dilimi veya kesin saat, süre, proje bağı, devretme, kilitli günde devam, hatırlatma, görsel/ek — 1.3'ten devir: rutin ve rutin adımında Ek bölümü
- [x] 1.5.4 Rutinler listesi (tür ve gün dilimine göre), etkin/pasif
- [x] 1.5.5 Rutin yürütücü (zincir): adım adım ekran, elle/otomatik geçiş, atla, süre değiştir, adım ekle (o seferlik)
- [x] 1.5.6 Kontrol maddesi davranışı (K X5): ✓ Yaptım / — Gerek yok, ikisi de kapatır, sonuç loglanır
- [x] 1.5.7 Duraklatma: ileriye ve geriye dönük (≤ 7 gün sınırı), tek rutin veya tümü
- [x] 1.5.8 Seri motoru (E §7) + %100 test; rutin kartında seri rozeti
- [x] 1.5.9 Şablonlar: 5 hazır Türkçe şablon (Sabah rutini, Akşam rutini, Haftalık temizlik, Çalışma bloğu, Spor — tam vücut) + "şablon olarak kaydet" (rutin ve proje için)
- [x] 1.5.10 Tekrarlı proje işleri (rutin `single` + `project_id`; ör. "her ayın 1'i kira") proje detayında da görünür
- [x] 1.5.11 Testler (widget + golden + yürütücü akışı)
**Kabul:** Tüm tekrar tipleri doğru günlerde görünüyor; zincir yürütücü çalışıyor; geriye dönük duraklatma seriyi bozmuyor.

### 1.6 Spor şablonu
Ref: K X6, M §4, D §3.6
- [x] 1.6.1 Spor rutini türü: adım = hareket; hedef set/tekrar/ağırlık/dinlenme; hareket görseli
- [x] 1.6.2 Günlere göre program (`weekday_mask`): "Pazartesi göğüs, Salı sırt…" düzenleyici
- [x] 1.6.3 Yürütücüde set girişi + set arası dinlenme sayacı + geçen seferin değerleri
- [x] 1.6.4 `workout_set_logs` + hareket başına ilerleme geçmişi (basit liste; grafik Faz 3'te)
- [x] 1.6.5 Testler
**Kabul:** Bugünün programındaki hareketler sırayla setleriyle yürütülüyor ve kaydediliyor.

### 1.7 Bugün ekranı (liste görünümü)
Ref: E §4, §11, D §3.1–3.2, K 4.4
- [x] 1.7.1 Bugün derleyici (E §4) + %100 test
- [x] 1.7.2 Bugün ekranı bölümleri (rutinler gün dilimine göre, kontroller, projeler katlanır başlık + girintili işler, Inbox, bugün tamamlananlar); boş bölüm gizli
- [x] 1.7.3 Projelerin sıradaki işi otomatik + "Bugün'e ekle" (planned_date) akışı
- [x] 1.7.4 Cihaz görünürlüğü filtresi (`visible_on`)
- [x] 1.7.5 Gün kapanışı + dünden kalanlar motoru (E §11) + %100 test
- [x] 1.7.6 Dünden kalanlar ekranı (Devret / Ertele / Bırak / Hepsini devret)
- [x] 1.7.7 Üst şerit iskeleti (tarih, basit "planlanan toplam süre"; tam bütçe Faz 2.1'de; "Şimdi ne yapsam?" butonu yer tutucu → Faz 3.1)
- [x] 1.7.8 Testler (widget + golden; 03:59/04:00 gün sınırı senaryoları)
- [x] 1.7.10 "Vakit kalırsa" bölümü (DNT-14, ENGINES §4.7): Bugün'ün en altında; plan bitince vurgulu; ayarlar; motor testleri %100
- [x] 1.7.9 Görsel denetim: Bugün ekranının 5 tema × açık/koyu ekran görüntüleri `docs/screenshots/1.7/`; `docs/design/ref` taslaklarıyla karşılaştırma notu
**Kabul:** Ana ekranda rutinler, kontroller ve her projenin sıradaki işi görünüyor; gün değişince kalanlar ekranı çıkıyor.

### 1.8 Zamanlayıcı ve bildirimi
Ref: E §8, §15, D §3.5, §4, K 4.6
- [x] 1.8.1 Zamanlayıcı motoru (E §8) + %100 test
- [x] 1.8.2 `timer_sessions` + tek aktif oturum kuralı (yeni başlatınca öncekini duraklat)
- [x] 1.8.3 Zamanlayıcı ekranı + Bugün'deki yapışkan kart + ▶ butonlarının bağlanması (görev, rutin, rutin adımı)
- [x] 1.8.4 Sürekli bildirim: geri sayan chronometer, aşımda ileri; Duraklat/Devam · Bitir · +5 dk eylemleri (arka plan işleyici → DB)
- [x] 1.8.5 Android 16 Live Update köprüsünün gerçek bildirime bağlanması (0.2.4); eski sürümde düşme
- [x] 1.8.6 Süre doldu bildirimi (ses + titreşim, tam ekran değil); hatırlatma çanı (varsayılan açık, 10 dk; ayar)
- [x] 1.8.7 Bitir akışı: görevi tamamla? → sıradaki öneri ("Sıradaki: … Başlat?") ; tempo sorusu kancası (Faz 2.3'te etkinleşir)
- [x] 1.8.8 Pomodoro modu (ayar; 25/5; tur sayısı)
- [x] 1.8.9 Oturum geçmişi ve elle süre ekleme/düzenleme (görev detayında)
- [x] 1.8.10 Dayanıklılık: uygulama açılışında ve `BOOT_COMPLETED`'da açık oturumun bildirim/zamanlanmış uyarılarının yeniden kurulması
- [x] 1.8.11 Rahatsız Etme seçeneği (varsayılan kapalı; izin akışı)
- [x] 1.8.12 Bildirim izin akışı (ilk zamanlayıcıda, açıklamalı ekran); izin reddinde uygulama içi uyarı şeridi
- [x] 1.8.13 Patrol testleri: başlat → uygulamayı kapat → bildirimden duraklat → aç → süre doğru; aşım; +5; yeniden başlatma simülasyonu
- [x] 1.8.14 Görsel denetim: zamanlayıcı ekranı + bildirim (emülatör ekran görüntüsü) `docs/screenshots/1.8/`
**Kabul:** Zamanlayıcı bildirimde canlı akıyor, eylemler uygulama kapalıyken çalışıyor, uygulama/telefon yeniden açılınca süre doğru.

### 1.9 Çöp kutusu, arama, geçmiş
Ref: D §3.13, K J4–J5, C10
- [x] 1.9.1 Çöp kutusu ekranı (geri yükle / kalıcı sil / boşalt) + 30 gün otomatik temizlik işi
- [x] 1.9.2 Global "Geri al" kapsamı: silme, tamamlama, taşıma, erteleme
- [x] 1.9.3 Arama: tüm görev/proje/rutin/not metinleri (Türkçe büyük-küçük harf ve İ/ı duyarlı eşleme)
- [x] 1.9.4 Hızlı filtreler (durum, süre ≤ X, bağlam, öncelik, son tarih)
- [x] 1.9.5 Geçmiş (Logbook): tarih gruplu tamamlananlar
- [x] 1.9.6 Testler
**Kabul:** "istanbul" araması "İstanbul"u buluyor; silinen her şey 30 gün geri yüklenebiliyor.

### 1.10 İlk açılış, örnek veri, Samsung rehberi
Ref: D §3.13, K J3, §3
- [x] 1.10.1 3 ekranlık tanıtım
- [x] 1.10.2 Örnek veri (2 proje — biri sıralı biri serbest, 3 rutin — biri kontrol biri spor, Inbox işleri) + "örnek verileri sil" (tek tuş, `app_meta.sample_data_ids`)
- [x] 1.10.3 Samsung pil optimizasyonu rehberi ekranı (adım adım, ayarları açan kısayollarla)
- [x] 1.10.4 Testler
**Kabul:** Temiz kurulumda tanıtım → örnek verilerle dolu Bugün ekranı; örnekler tek tuşla siliniyor.

### 1.11 Yedekleme ve dışa aktarma
Ref: M §10, K P2–P5
- [x] 1.11.1 Tam yedek zip (manifest + tablolar + ekler) dışa aktarma
- [x] 1.11.2 İçe aktarma: doğrulama, eski şema dönüştürme, "tam değiştir" / "birleştir" seçenekleri
- [x] 1.11.3 Otomatik günlük yedek (son 14), yedek klasörü seçimi
- [x] 1.11.4 CSV dışa aktarma (görevler, oturumlar, rutin logları)
- [x] 1.11.5 Hata günlüğü görüntüleyici ve dışa aktarma
- [x] 1.11.6 Migration öncesi otomatik yedek
- [x] 1.11.7 Testler: yedek → sil → geri yükle → tüm tablolar ve ekler birebir aynı (gidiş-dönüş testi)
**Kabul:** Gidiş-dönüş testi geçiyor; telefondan alınan yedek tablete aktarılabiliyor.

**→ Faz 1 sonu:** `flutter build apk --release` doğrulanır (teslim yok, DNT-26); maddeler `docs/manual_checks/nihai.md`.

---

## Faz 2 — Planlama

### 2.1 Günlük süre bütçesi
Ref: E §5, D §3.1, K X2
- [x] 2.1.1 Bütçe motoru (E §5) + %100 test
- [x] 2.1.2 Ayarlar: haftanın her günü kullanılabilir süre; uyanık aralığı modu (isteğe bağlı)
- [x] 2.1.3 `day_plans` + "bugün sadece X saatim var" tek seferlik değiştirme
- [x] 2.1.4 Bugün üst şeridi: Kullanılabilir · Rutinler · İşler · Boşta; Kalan zaman · Kalan iş; aşırı planlama uyarısı; ayrıntı sayfası
- [x] 2.1.5 Testler (kontrol maddesinin iki butonunun eşit etkisi dahil)
**Kabul:** Rutin ve iş süreleri toplanıyor, bitirdikçe kalan düşüyor, aşımda kırmızı uyarı.

### 2.2 Kilitli günler
Ref: K X4, E §2, §6, M §5
- [x] 2.2.1 `locked_days` + motor entegrasyonları (tekrar, tempo, bütçe, seri, bildirim)
- [x] 2.2.2 Kilitleme arayüzü (takvimden uzun basma ve ayarlardan): tam/kısmi gün, aralık, not, geriye dönük ≤ 7 gün
- [x] 2.2.3 Rutin başına "kilitli günde de devam"
- [x] 2.2.4 Proje bitiş tarihi kilitli güne denk gelirse uyarı
- [x] 2.2.5 Testler
**Kabul:** 3 günlük tatil kilitlenince o günlerde rutinler yok, seri bozulmuyor, tempo kalan günlere dağılıyor.

### 2.3 Tempo hedefleri
Ref: E §6, K X3
- [x] 2.3.1 Tempo motoru (E §6) + %100 test
- [x] 2.3.2 `progress_logs`; proje ve görevde hedef girişi (birim: hazır liste — sayfa, soru, bölüm, video, ünite, km, adet — + serbest)
- [x] 2.3.3 İlerleme girişi: zamanlayıcı bitince "Kaç [birim]?" + elle giriş
- [x] 2.3.4 Bugün'de proje başlığı altında "Bugün: 3 sayfa (1/3)"; durum rozetleri (önde/yolunda/geride/gecikmiş)
- [x] 2.3.5 Birim başına süre öğrenme → bütçe ve öneri motoruna süre tahmini
- [x] 2.3.6 Testler
**Kabul:** "30 sayfa, 10 gün" → günde 3 sayfa; 2 gün kilitlenince günde 4; ilerleme girince kota güncelleniyor.

### 2.4 Takvim sekmesi
Ref: D §3.7
- [x] 2.4.1 Ay görünümü: bitiş noktaları, kilitli gün deseni, hatırlatma işaretleri, bütçe doluluk mini çubuğu
- [x] 2.4.2 Hafta görünümü
- [x] 2.4.3 Seçili gün paneli (bitişler + kalan gün + günlük kota, planlanan görevler, rutin özeti)
- [x] 2.4.4 Takvimden görev planlama (göreve gün atama) ve hatırlatma ekleme
- [x] 2.4.5 Tablet bölünmüş görünüm
- [x] 2.4.6 Testler (widget + golden)
**Kabul:** Takvimde her projenin bitişi ve kalan günü görünüyor; günler kilitlenebiliyor.

### 2.5 Zaman çizelgesi görünümü
Ref: D §3.1
- [x] 2.5.1 Zaman çizelgesi yerleşim hesaplayıcısı (saf Dart: sabit saatli bloklar + "şimdi"den akan diğerleri + bitiş saati tahmini) + %100 test
- [x] 2.5.2 Bugün'de Liste | Zaman çizelgesi geçişi (seçim hatırlanır); tablette yan yana
- [x] 2.5.3 Testler (golden)
**Kabul:** Zaman çizelgesi kesin saatli rutinleri doğru saatte, diğer işleri sırayla gösteriyor ve "tüm işler ~HH:MM'de biter" yazıyor.

### 2.6 Planlama akışı ve bildirimler
Ref: E §15, D §3.3, §4, K F7, G5, I1–I3
- [x] 2.6.1 Bildirim planlayıcı motoru (E §15) + %100 test
- [x] 2.6.2 Bildirim katmanı: planı mevcut zamanlanmışlarla karşılaştırıp fark kadar kurma/silme; kanallar
- [x] 2.6.3 Günü planla ekranı (D §3.3) + `planned_at`
- [x] 2.6.4 Akşam planlama (21:00) ve koşullu sabah planlama (08:00) bildirimleri
- [x] 2.6.5 Kalan süre özeti bildirimi (17:00)
- [x] 2.6.6 Hatırlatıcılar: görev saati, son tarihten X önce, rutin başlangıcı
- [x] 2.6.7 Sessiz saatler
- [x] 2.6.8 Bildirim ayarları grubu (saatler, aç/kapa)
- [x] 2.6.9 Patrol: planlama bildirimine dokununca planlama ekranı açılıyor; akşam planlanınca sabah bildirimi gelmiyor
**Kabul:** Günde varsayılan 2 bildirim (planlama + kalan süre), saatler ayarlanabilir, sessiz saatlere uyuluyor.

### 2.7 Haftalık değerlendirme
Ref: K L4
- [x] 2.7.1 Haftalık değerlendirme ekranı (geçen hafta özeti + gelecek hafta bitişleri + not)
- [x] 2.7.2 Pazar 20:00 bildirimi (ayar)
- [x] 2.7.3 Testler

**→ Faz 2 sonu:** maddeler `docs/manual_checks/nihai.md` (DNT-26).

---

## Faz 3 — Akıl ve ölçüm

### 3.1 "Şimdi ne yapsam?"
Ref: E §10, D §3.4, K 4.5
- [x] 3.1.1 Öneri motoru (E §10) + %100 test
- [x] 3.1.2 `suggestion_snoozes`
- [x] 3.1.3 Öneri sayfası akışı (süre → enerji → kart; Başla / Başka öner / Bugün değil; "neden" etiketleri)
- [x] 3.1.4 Sığmayan iş için "alt adımlara böl" yönlendirmesi
- [x] 3.1.5 Bugün üst şeridindeki butonun bağlanması; derin bağlantı `taskflow://suggest`
- [x] 3.1.6 Testler
- [x] 3.1.7 Öneri motorunda havuz öğeleri (ENGINES §10)
**Kabul:** 15 dk seçilince 15 dk'yı aşan iş hiç önerilmiyor; tempo gerisindeki proje öne çıkıyor; "neden" etiketleri doğru.

### 3.2 Boşta dürtmesi
- [x] 3.2.1 Opsiyonel dürtme bildirimi (varsayılan kapalı; eşik 2 sa; sessiz saat ve kilitli gün uyumlu) + test

### 3.3 İstatistik — ilk paket
Ref: D §3.11, K L1, L5
- [x] 3.3.1 İstatistik toplama katmanı (saf Dart sorgu sonuçları üzerinde hesap) + %100 test
- [x] 3.3.2 Genel: tamamlanan sayısı, odak süresi, bütçe kullanımı (planlanan vs kullanılan)
- [x] 3.3.3 Projeler: proje başına süre, tempo grafiği (beklenen vs gerçek)
- [x] 3.3.4 Zaman: tahmin vs gerçek (doğruluk %)
- [x] 3.3.5 Rutinler: tamamlanma oranı, seriler
- [x] 3.3.6 Aralık (gün/hafta/ay/tümü) ve proje filtresi
- [x] 3.3.7 Spor: hareket başına ilerleme grafiği
- [x] 3.3.8 Testler (golden)

### 3.4 İstatistik — ek paket
- [x] 3.4.1 Saat ısı haritası
- [x] 3.4.2 Haftalık özet raporu
- [x] 3.4.3 Erteleme sayısı
- [x] 3.4.4 Kontrol maddesi sıklığı ("3 günde bir")
- [x] 3.4.5 CSV'ye istatistik dışa aktarma
- [x] 3.4.6 Testler

### 3.5 Oyunlaştırma ve kutlamalar
Ref: E §14, K L3, K4
- [x] 3.5.1 Oyunlaştırma motoru (E §14) + %100 test; geri alınan işlemin puanı geri alma
- [x] 3.5.2 Seviye ayarı (Kapalı / Hafif / Orta / Ağır; varsayılan Hafif)
- [x] 3.5.3 Hafif: seri rozetleri, rozet ekranı
- [x] 3.5.4 Orta: XP çubuğu, seviye
- [x] 3.5.5 Ağır: puan bakiyesi, ödül dükkânı (kendi ödüllerini tanımla/satın al), karakter seviyesi göstergesi
- [x] 3.5.6 Konfeti (proje bitince) ve küçük kutlama animasyonları (ayar)
- [x] 3.5.7 Testler

### 3.6 Hızlı ayarlar kutucukları
Ref: D §4, K O2
- [x] 3.6.1 Kotlin `TileService`: "Şimdi ne yapsam?" kutucuğu (derin bağlantı)
- [x] 3.6.2 Zamanlayıcı kutucuğu (durum gösterir, duraklat/devam; çalışmıyorsa son görevi öner)
- [x] 3.6.3 Patrol testleri

**→ Faz 3 sonu:** maddeler `docs/manual_checks/nihai.md` (DNT-26).

---

## Faz 4 — Görünüm, widget, tablet

### 4.1 Tema cilası — 5 tema
Ref: D §6, K 4.8
- [x] 4.1.1 Tüm ekranların 5 temada tutarlılık taraması ve düzeltmeleri (Faz 1–3'te eklenen ekranlar)
- [x] 4.1.2 Tema özel yerleşimler: Akış temasında Bugün varsayılanı zaman çizelgesi, Belge temasında açılır başlıklar, Gece temasında görev kimlikleri
- [x] 4.1.3 AMOLED siyah (Gece) ve dinamik renk seçeneği
- [x] 4.1.4 Mikro etkileşimler ve geçiş animasyonlarının cilası (azaltılmış hareket uyumlu)
- [x] 4.1.5 Testler (her tema için golden)

### 4.2 Tema galerisi ve ekran görüntüleri
- [x] 4.2.1 Tema galerisi ekranı (örnek verilerle canlı önizleme, dokun → uygula)
- [x] 4.2.2 Golden'lardan `docs/screenshots/themes/<tema>_<ekran>_<açık|koyu>.png` üretimi (`tool/export_screenshots.ps1`)
- [x] 4.2.3 RAPOR'da: ekran görüntülerinin yolu + Furkan'ın seçimi için not (denetçi seçimi K §7'ye işler)

### 4.3 Ayarlar ekranının tamamlanması
Ref: D §5, K X9
- [x] 4.3.1 Tüm ayar gruplarının kayıt defterinde eksiksiz olduğunun testi (D §5 tablosuyla karşılaştırma)
- [x] 4.3.2 Açıklamalar, arama iyileştirme (eş anlamlılar), "tüm ayarları varsayılana dön"
- [x] 4.3.3 Ayarları ayrıca dışa/içe aktarma (yedekten bağımsız)

### 4.4 Ana ekran widget'ları
Ref: D §4, K O1
- [x] 4.4.1 `home_widget` altyapısı + Kotlin sağlayıcılar + tema renk uyumu
- [x] 4.4.2 Şimdi ne yapsam? widget'ı
- [x] 4.4.3 Çalışan zamanlayıcı widget'ı (canlı süre; duraklat/bitir)
- [x] 4.4.4 Süre bütçesi widget'ı
- [x] 4.4.5 Bugün listesi widget'ı (kaydırılabilir; ✓ ile tamamlama arka planda)
- [x] 4.4.6 Tempo kartı widget'ı
- [x] 4.4.7 Rutin ilerlemesi widget'ı
- [x] 4.4.8 Veri değişince widget güncelleme; Patrol testleri (derin bağlantılar)

### 4.5 Tablet düzeni
Ref: D §2.2
- [x] 4.5.1 Kırılım noktaları (600/840 dp), NavigationRail, iki panel liste/detay
- [x] 4.5.2 Yatay mod; Bugün liste + zaman çizelgesi yan yana; takvim bölünmüş
- [x] 4.5.3 Golden testleri (tablet dikey/yatay)

### 4.6 Paylaş ile Inbox'a ekleme
- [x] 4.6.1 Android paylaşım hedefi (metin, URL, görsel → Inbox görevi + ek)
- [x] 4.6.2 Testler

### 4.7 Erişilebilirlik
Ref: D §9
- [x] 4.7.1 Semantik etiket denetimi (otomatik test: tüm dokunulabilirlerde etiket)
- [x] 4.7.2 Metin ölçeği 1.0/1.5/2.0 golden'ları; taşma olmaması
- [x] 4.7.3 Dokunma alanı ≥ 48 dp testi

### 4.8 DNT-34 — Sadeleştirme ve dinamik onarımı
Ref: `docs/DINAMIK_DENETIM.md`, K DNT-34
- [x] 4.8.A Denetim: eylem × yüzey tablosu, ek hatalar, başarısız teşhis testleri
- [x] 4.8.B Zamanlayıcı ve durum: tek servis, Bitir/Bırak/Baştan, adımlı rutinde tek oturum, gün kapanışı ve açılış temizliği
- [x] 4.8.C Süre hesabı: yeni bütçe motoru, tek süre satırı, tüm tüketiciler aynı motorda
- [x] 4.8.D Rutin atlama: «Bugün atla», «Kalanları atla», kapananlardan geri açma
- [x] 4.8.E Ekleme ve düzenleme: tek sayfa, tür sorulmaz, «Gelişmiş»
- [x] 4.8.F Sadeleştirme ve widget: dört sekme, sade Bugün ve Ayarlar, 3 widget
- [x] 4.8.G Baştan sona kontrol: tablo testleri, Patrol tam gün, güncelleme/yedek, görüntüler, sürüm

**→ Faz 4 sonu:** maddeler `docs/manual_checks/nihai.md` (DNT-26) (tema seçimi dahil).

---

## Faz 5 — Windows
> Faz 6'dan **sonra** (DNT-27).

### 5.1 Masaüstü temel
- [ ] 5.1.1 Windows derlemesi; pencere boyutu/konumu hatırlama; minimum boyut
- [ ] 5.1.2 Masaüstü yerleşimi (geniş iki/üç panel), fare üzerine gelme durumları, sağ tık menüleri
- [ ] 5.1.3 Cihaz sınıfı = masaüstü; `visible_on` filtresi (spor gizli)
- [ ] 5.1.4 Windows'ta veritabanı ve ek klasörü konumları; yedekten içe aktarma ile telefondan veri taşıma
- [ ] 5.1.5 Golden testleri (masaüstü)

### 5.2 Klavye
- [ ] 5.2.1 Kısayollar (D §7) + kısayol yardım penceresi
- [ ] 5.2.2 Komut çubuğu (Ctrl+K): ara, git, başlat, ekle
- [ ] 5.2.3 Testler

### 5.3 Sistem entegrasyonu
- [ ] 5.3.1 Sistem tepsisi (zamanlayıcı süresi, menü)
- [ ] 5.3.2 Global kısayol ile hızlı ekleme penceresi
- [ ] 5.3.3 Windows bildirimleri (hatırlatıcılar, süre doldu, planlama, kalan süre)
- [ ] 5.3.4 Başlangıçta açılma (ayar)
- [ ] 5.3.5 Testler

**→ Faz 5 sonu:** Windows kurulum paketi/çalıştırılabilir + `docs/manual_checks/faz-5.md`.

---

## Faz 6 — Senkron
> Ön koşul: K §7'deki açık konu. Kısıt: bulut istenmiyor → yerel ağ / kendi cihazlar öncelikli.

### 6.0 Karar
- [ ] 6.0.1 Seçenek analizi belgesi (`docs/SYNC_OPTIONS.md`): ör. (a) ev ağında PC'nin merkez olduğu senkron, (b) cihazlar arası doğrudan yerel ağ eşleşmesi, (c) Syncthing ile dosya tabanlı senkron, (d) kendi sunucunda barındırılan bir sync motoru — her biri için güvenlik, çevrimdışı davranış, karmaşıklık
- [ ] 6.0.2 RAPOR → denetçi + Furkan kararı → K'ye işlenir; 6.1+ adımları karara göre bu belgeye yazılır

### 6.1+ Uygulama (karar sonrası detaylandırılır)
- [ ] 6.1.1 Senkron protokolü + alan bazlı LWW (M §9) + `local_only`/`ui_state`/cihaz ayarlarının dışlanması
- [ ] 6.1.2 Ek dosyaların hash ile eşitlenmesi
- [ ] 6.1.3 Cihazlar arası çalışan zamanlayıcı
- [ ] 6.1.4 Eşleştirme/güvenlik (yalnız kendi cihazların)
- [ ] 6.1.5 Çakışma ve kesinti testleri (iki cihaz simülasyonu)

---

## Faz 7 — Genişleme
- [ ] 7.1 Web: kullanım senaryosunu sor (K §7) → çevrimdışı PWA (Drift WASM, service worker), yedekten veri alma
- [ ] 7.2 Türkçe doğal dil girişi ("yarın 15:00 tez literatür 30dk") — ayrıştırıcı %100 testli
- [ ] 7.3 Sesle ekleme — yalnız cihaz içi tanıma; çevrimdışı kullanılamıyorsa özellik kapalı kalır
- [ ] 7.4 Uygulama kilidi (PIN / biyometrik)
- [ ] 7.5 Akıllı saat (Wear OS) değerlendirmesi ve uygulaması
- [ ] 7.6 IDEAS.md'den Furkan'ın seçtikleri (Kanban, Gantt, doküman editörü, OKR, ortam sesleri, yerel AI)
