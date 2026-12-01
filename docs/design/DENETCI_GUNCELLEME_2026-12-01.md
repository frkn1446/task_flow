# Denetçi güncellemesi — 2026-12-01 (0.2 raporu sonrası)

> Claude Code: Bu dosyadaki değişiklikleri belgelere **birleştirerek** uygula (mevcut içeriği silme; sadece belirtilen yerleri değiştir/ekle). Bittiğinde bu dosyayı silme; `docs/design/` altında arşiv olarak kalsın. Tek commit: `docs: auditor update 2026-12-01 (themes, design foundation, 0.2 decisions)`.

## 1. DECISIONS.md

### 1a. §4.8 tablosundaki K1/X8 satırını şununla değiştir
| K1/X8 | **5 özenli arayüz teması** (DNT-6): Sade, Belge, Gece, Akış, Pastel. Markalar kopyalanmaz, "hissi" verilir | F |

### 1b. §7 "Açık konular"daki ön ayar maddesini şununla değiştir
- 5 tema Furkan tarafından onaylandı (2026-12-01); koyu sürümler ve Gece'nin açık sürümü 0.4.1'de türetilip denetçiye sunulacak.

### 1c. §9 "Denetçi kararları" altına ekle
- **DNT-6** (2026-12-01, Furkan ile) — 12 ön ayar yerine **5 özenli tema**: **Sade** (Things hissi, varsayılan), **Belge** (Notion hissi), **Gece** (Linear/Akiflow hissi, koyu), **Akış** (Structured hissi, zaman çizelgesi odaklı), **Pastel** (modern pastel). Her temanın açık + koyu sürümü ve kendi paletinden 4 vurgu rengi. Kesin ayarlar: **tema, açık/koyu/sistem, metin boyutu**. Yüksek kontrast ayrı tema değil, her temada açılan erişilebilirlik ayarı. His birebir yakalanır; başka ürünün logo/ikon/ekranı kopyalanmaz. Görsel referans: `docs/design/ref/*.dc.html`, token'lar: `docs/design/TOKENS.md`. Furkan onayladı.
- **DNT-7** (2026-12-01) — Varsayılan Flutter Material görünümü **yasak**. Faz 1'den önce **0.4 Tasarım temeli** (token'lar, ikonlar, bileşen kiti, tema ayarları, galeri + golden). 1.2, 1.7, 1.8 sonlarında ekran görüntüleriyle görsel denetim.
- **DNT-8** (0.2 raporu) — **C3 onaylandı** (`android.builder.sdkDownload=false`): derleme araçları paylaşılan SDK'ya kendiliğinden bir şey indiremez; eksik bileşen olursa derleme açık hatayla durur ve "KURULUM GEREKİYOR" yazılır. 0.2.8'deki istem dışı indirmeyi fark edip geri alman doğru davranıştı.
- **DNT-9** (0.2 raporu) — `flutter_local_notifications` **22.3.x'e sabitlenir** (Android tarafı yeterli; Live Update kendi Kotlin köprümüzde). Android SDK Platform 37 ve VS "C++ ATL (v143)" kurulumları **Faz 5 öncesine toplu** bırakılır: denetçi kurulum betiğini günceller, Furkan tek seferde çalıştırır. Bir paket daha önce Platform 37 isterse "KURULUM GEREKİYOR" yaz.
- **DNT-10** (0.2 raporu) — `spikes/` klasörü `analysis_options.yaml`'da analiz dışına alınır (check.ps1 süresi); spike kodu 1.8'de gerçek koda taşınınca silinir. KGP uygulayan paketler (patrol, home_widget, flutter_image_compress_common) sürüm yükseltmelerinde izlenir (IDEAS.md değil, PROGRESS "İzlenecek riskler" listesine). fl_chart'ta renkler her zaman tema token'larından açıkça verilir.

## 2. DESIGN.md — §6'yı tamamen şununla değiştir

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
6. Metin kontrastı ≥ 4.5:1 (küçük gri etiketler dahil); dokunma alanı ≥ 44 dp.
7. Hareketler 150–400 ms, tutarlı eğri; 60 fps; "azaltılmış hareket" sistem ayarına uyum.
8. Boş durumlar sade metin + ince çizgi illüstrasyon; çizgi film/çocuksu görsel yok.
**Gömülü fontlar:** Inter, Manrope, Plus Jakarta Sans, JetBrains Mono (OFL). Önceden gömülen Nunito, Roboto, Source Serif, Caveat 0.4'te değerlendirilip kullanılmayanlar kaldırılır.

## 3. ROADMAP.md

### 3a. "**→ Faz 0 sonu:**" satırının hemen öncesine ekle
### 0.4 Tasarım temeli (DNT-6, DNT-7)
Ref: D §6, "task_flow — 5 tema taslağı" tuvali
- [ ] 0.4.1 Token sistemi (renk, tipografi, boşluk, köşe, gölge, kenarlık, hareket) + 5 temanın açık/koyu token setleri; fontlar (Inter, Manrope, Plus Jakarta Sans, JetBrains Mono) gömülü, kullanılmayanlar çıkarılır
- [ ] 0.4.2 İkon seti (tek çizgi ikon ailesi, gömülü, ağsız) + ikon bileşeni
- [ ] 0.4.3 Bileşen kiti: görev satırı (tüm durumlar), proje başlığı, bölüm başlığı, çip, düğme türleri, kontrol maddesi satırı, zamanlayıcı kartı/halkası, bütçe göstergesi, alt sayfa, sekme çubuğu (tema bazlı varyant), yüzen ekleme düğmesi, boş durum
- [ ] 0.4.4 Tema seçici + açık/koyu/sistem + metin boyutu + vurgu rengi + yüksek kontrast ayarları (ayar kayıt defterine)
- [ ] 0.4.5 Bileşen galerisi ekranı (geliştirici menüsü) + her bileşen × 5 tema × açık/koyu golden testleri; `docs/screenshots/kit/` PNG dışa aktarımı
- [ ] 0.4.6 Görsel kalite kurallarının (D §6) otomatik denetlenebilen kısımları için test: kontrast oranı, dokunma alanı, varsayılan Material bileşeni kullanımının taranması
**Kabul:** Bileşen galerisi 5 temada açık/koyu doğru görünüyor; ekran görüntüleri denetçiye sunuldu ve onaylandı.

ve "→ Faz 0 sonu" satırının parantez içini "(emülatörde açılış, sekme gezinme, tema değiştirme)" yap.

### 3b. Görsel denetim adımları ekle
- 1.2.10'dan sonra:
  - [ ] 1.2.11 Görsel denetim: proje detay ve görev detay ekranlarının 5 tema × açık/koyu ekran görüntüleri `docs/screenshots/1.2/` (RAPOR'da yol)
- 1.7.8'den sonra:
  - [ ] 1.7.9 Görsel denetim: Bugün ekranının 5 tema × açık/koyu ekran görüntüleri `docs/screenshots/1.7/`; `docs/design/ref` taslaklarıyla karşılaştırma notu
- 1.8.13'ten sonra:
  - [ ] 1.8.14 Görsel denetim: zamanlayıcı ekranı + bildirim (emülatör ekran görüntüsü) `docs/screenshots/1.8/`

### 3c. "### 4.1 …" alt fazını tamamen şununla değiştir
### 4.1 Tema cilası — 5 tema
Ref: D §6, K 4.8
- [ ] 4.1.1 Tüm ekranların 5 temada tutarlılık taraması ve düzeltmeleri (Faz 1–3'te eklenen ekranlar)
- [ ] 4.1.2 Tema özel yerleşimler: Akış temasında Bugün varsayılanı zaman çizelgesi, Belge temasında açılır başlıklar, Gece temasında görev kimlikleri
- [ ] 4.1.3 AMOLED siyah (Gece) ve dinamik renk seçeneği
- [ ] 4.1.4 Mikro etkileşimler ve geçiş animasyonlarının cilası (azaltılmış hareket uyumlu)
- [ ] 4.1.5 Testler (her tema için golden)

### 3d. 4.2.2'deki yol: docs/screenshots/themes/<tema>_<ekran>_<açık|koyu>.png

## 4. PROGRESS.md
- "İzlenecek riskler" başlığı (yoksa oluştur): KGP uygulayan paketler; material_ui ↔ üçüncü taraf temaları; UiAutomator'ün kronometre sırasında dokunamaması (PendingIntent + adb betiğiyle doğrulanıyor).
- "Faz 5 öncesi toplu kurulum" başlığı: Android SDK Platform 37 (isteğe bağlı, FLN 23 için) · VS Build Tools "C++ ATL for latest v143 build tools (x86 & x64)".

## 5. Kod
- `analysis_options.yaml`: `analyzer: exclude: [spikes/**]` (DNT-10).
