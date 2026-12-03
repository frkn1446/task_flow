# task_flow — Karar Günlüğü (DECISIONS)

> Bu belge projenin **tek doğruluk kaynağıdır**. Tasarım (DESIGN.md), motorlar (ENGINES.md), veri modeli (DATA_MODEL.md) ve yol haritası (ROADMAP.md) bu kararlardan türetilmiştir. Çelişki olursa bu belge geçerlidir; değişiklik ancak denetçi + Furkan onayıyla ve §9'a kayıt düşülerek yapılır.
> Kaynak: Planlama soru listeleri v1 (A–K) ve v2 (X, L–U) — 30 Kasım 2026.
> Kaynak kısaltmaları: **F** = Furkan'ın cevabı · **Ö** = boş bırakıldı, öneri uygulandı · **C** = denetçi kararı (öneri yoktu / cevap yoruma açıktı / başka bir kararla çelişiyordu)

---

## 1. Vizyon ve temel ilkeler

**Amaç:** Projelerimi adım adım takip eden, rutinlerimi her gün otomatik önüme getiren, boş anımda tek dokunuşla "şimdi şunu yap" diyen, zamanımı ve projelerimin ilerleyişini ölçen kişisel planlayıcı.

**Kullanıcı:** Sadece Furkan. Mağaza yayını yok.

**Temel ilkeler (her kararda uygulanır):**
1. **Çevrimdışı ve yerel öncelikli.** Uygulama internete ihtiyaç duymaz; bulut servisi, analitik, uzak API, uzaktan font/görsel indirme **yok**. Git deposu yerel. ("Mümkün mertebe internet istemiyorum, zorunda kalmadıkça globale açılmak istemiyorum" — S1, S2, T1.)
2. **Her şey isteğe bağlı.** Zorunlu alan minimum (proje: ad; görev: başlık). Boş alanlar arayüzde görünmez. Metin/karakter sınırı yok.
3. **Her şey ayarlanabilir, varsayılan akıllı.** Furkan'ın birden fazla seçeneği beğendiği her konuda hepsi yapılır, ayarlardan seçilir, makul varsayılan atanır; seçim yapmak hiçbir zaman zorunlu değildir.
4. **Elle test yok.** Her davranış otomatik testle doğrulanır. Furkan'dan sadece büyük faz sonlarında adım adım verilen kısa kullanım kontrolleri istenir.
5. **Kesintisiz ilerleme.** MVP'de durulmaz; yol haritasının tamamı fazlar hâlinde, emin adımlarla bitirilir.

## 2. Süreç

| Konu | Karar | Kaynak |
|---|---|---|
| Roller | Uygulayıcı = kodu yazan. Denetçi = üst akıl. Furkan = köprü ve son karar. | F (A7) |
| Akış | Uygulayıcı alt faz biter → standart rapor → Furkan denetçiye yapıştırır → denetçi kontrol eder → hazır "devam" veya "düzelt" komutu verir. | F + Ö (X11) |
| Rapor sıklığı | Her **alt faz** sonunda (alt faz içindeki adımlar testlerle doğrulanarak ilerler). | Ö (X11) |
| Devamlılık | ROADMAP onay kutulu; uygulayıcı biten adımı işaretler, oturum kapanıp açılınca kaldığı yerden devam eder; ilerleme % raporlanır. | F (A7) |
| Bilgi tabanı | Depoda `docs/` (DECISIONS, DESIGN, ENGINES, DATA_MODEL, ROADMAP, PROGRESS, IDEAS). Denetçi, güncel kopyaları denetçi projesinde tutar ve takibi kendisi yapar. | F + Ö (S3) |
| Furkan'ın takip yükü | Yok. "Bu vardı, bu yapılacaktı" takibi tamamen denetçide. | F (faz yorumu) |
| Test | Birim + widget + golden + Patrol uçtan uca, **emülatörde**. Gerçek cihaz bağlama zorunlu değil. Furkan'a gereken elle adımlar adım adım verilir; Furkan yorum yazar. | F (X10) |
| Git | Yerel git + GitHub'da uzak depo (DNT-15, S1'in yerine). Push: denetçi onaylı her alt faz sonunda. | F |
| CI | **Bulut CI yok.** Yerine yerel kontrol betiği (`tool/check.ps1`). | F (S2) |
| Kod dili | Kod/yorum/commit İngilizce; dokümanlar ve arayüz Türkçe. | Ö (S5) |
| Linter | `very_good_analysis` | Ö (S6) |
| Uygulayıcı kuralları | S4 listesi aynen (çalışma yönergesine işlendi). | Ö (S4) |

## 3. Platformlar

| Konu | Karar | Kaynak |
|---|---|---|
| Telefon | Samsung, Android 16+ | F (B1, S8) |
| Tablet | Samsung, Android 16, One UI 8.5 | F (B2) |
| iOS / macOS | Yok, planlanmıyor | F (B3) |
| Masaüstü | Windows | F (B4) |
| Web | Son faz; çevrimdışı PWA. Kullanım senaryosu belirtilmedi → düşük öncelik. | F + Ö (B4, X12) |
| Sıra | Android telefon → tablet → Windows → senkron → web | F (B5) |
| Yön | Telefon sadece dikey; tablet dikey + yatay | F (B7) |
| Saat | Sonraki faz (Mi Band var; saat alınabilir). Mi Band telefon bildirimlerini zaten yansıtır. | F (B8) |
| minSdk | 31 (Android 12); Android 16'ya özel özellikler koşullu | Ö (R11) |
| Geliştirme ortamı | Flutter **Windows'a** kurulur; uygulayıcı **Windows PowerShell**'de çalışır. | Ö (R2) + F (R3) |
| Pil optimizasyonu | Samsung'a özel "pil optimizasyonunu kapat / uyutulmayan uygulamalar" rehberi ayarlarda | C (S8) |

## 4. Ürün kararları

### 4.1 Veri ve hiyerarşi (C)
| Kod | Karar | Kaynak |
|---|---|---|
| C1 | Proje → Görev → Alt adım + notlar. Alan katmanı yok; projede isteğe bağlı "kategori". Esnek şema, sınırsız metin. | F + C |
| C2 | Inbox | F |
| C3 | Görev alanlarının tamamı isteğe bağlı: başlık*, süre, not, alt adımlar, öncelik, son tarih, planlanan tarih, etiket, enerji, bağlam, renk/emoji, URL, dosya/foto eki | F |
| C4 | Süre boşsa varsayılan (25 dk, ayarlanabilir) | F |
| C5 | Süre çipleri + özel giriş | F |
| C6/X13 | Öncelik sistemi ayarlardan: 3 seviye (**varsayılan**) / 4 seviye / Eisenhower; geçişte otomatik dönüşüm | F + Ö |
| C7 | Proje alanları hepsi; sadece ad zorunlu; boşlar varsayılanla dolar; basılı tutunca hepsi düzenlenir | F |
| C8 | Tekrarlı görevler; spor gibi adımlı rutinler, madde ekle/sil/sırala, görsel | F |
| C9 | Tamamlananlar projede bulanık/en altta + Geçmiş | F |
| C10 | Çöp kutusu 30 gün + Geri al | Ö |
| X7 | Ekler: kamera + galeri + dosya seçici; boyut sınırı yok; fotoğraflar otomatik küçültülür (ayardan kapatılır); ekler cihazda kalır, yedek zip'ine dahil | Ö |
| X8-ek | **Cihaz kapsamı:** her öğede "hangi cihazlarda görünsün" (telefon/tablet/masaüstü/web; varsayılan hepsi) ve "sadece bu cihaz (senkron edilmez)" seçeneği. Ör. spor PC'de görünmez. | F |

### 4.2 Sıralı akış (D)
| Kod | Karar | Kaynak |
|---|---|---|
| D1 | Proje tipi: Sıralı / Serbest | F |
| D2 | Sıradakilerin görünümü ayarlardan (3 mod); varsayılan: aktif net, sonraki 2-3 soluk, gerisi "+N" | F |
| D3 | Animasyon: ✓ → titreşim → üstü çizili + bulanık (300 ms) → Tamamlananlar'a kayma (400 ms) → sıradaki yukarı + vurgu → 4 sn Geri al | F→C |
| D4 | Tamamlananlar varsayılan kapalı satır | F |
| D5 | Atla + Beklemede | F |
| D6 | Başlık: dokun = aç/kapa, basılı tut = düzenleme modu; sürükleme sadece düzenleme modunda ☰ ile | C |
| D7 | Aç/kapa durumu hatırlanır | Ö |
| D8 | Sağa kaydır = tamamla, sola = ertele (ayarlanabilir) | Ö |
| D9 | Satıra dokun = detay, ▶ = zamanlayıcı; ayarda "dokununca başlat" modu | Ö + C |

### 4.3 Rutinler (E) ve kontrol maddeleri (X5)
| Kod | Karar | Kaynak |
|---|---|---|
| E1 | Rutin türleri: tekil tekrarlı iş + adım zinciri + **kontrol maddesi** | Ö + F |
| E2 | Tüm tekrar kuralları (her gün, hafta içi/sonu, belirli günler, N günde bir, ayın günü, haftada X kez) | Ö |
| E3 | Gün dilimi veya kesin saat | F |
| E4 | Yapılmayan rutin gün sonunda "kaçırıldı"; rutin başına "devretsin" | Ö |
| E5 | Affedici seri (haftada 1 kaçırma serbest, ayarlanabilir) | Ö |
| E6 | Zincir geçişi rutin başına; varsayılan "ben tamam deyince" | Ö |
| E7 | 3-5 Türkçe şablon + kendi şablonunu kaydet | Ö |
| E8 | Duraklatma ileri ve geriye dönük (≤ 7 gün); seri bozulmaz; kilitli günlerle birleşik | F + C |
| X5 | Kontrol maddesi: Bugün'de satır; **✓ Yaptım / — Gerek yok**. Zamanlayıcı yok. Tahmini süresi günlük bütçede planlanan sayılır; iki butondan biri seçilince kalan işten düşer. İki buton arasında işlem farkı yok; sonuç yine de kaydedilir (ileride "ne sıklıkla gerekiyor" istatistiği için). | F |
| X6 | Genel adımlar: ad + görsel + süre. **Spor şablonu**: set/tekrar/ağırlık, setler arası dinlenme zamanlayıcısı, günlere göre program, ilerleme kaydı | Ö |

### 4.4 Bugün ekranı ve planlama (F, X2, X3, X4)
| Kod | Karar | Kaynak |
|---|---|---|
| F1 | Üst şerit (tarih, bütçe özeti, "Şimdi ne yapsam?") → çalışan zamanlayıcı → rutinler/kontroller → projeler → Inbox → bugün tamamlananlar | Ö |
| F2/J1 | Her aktif projenin sıradaki işi otomatik + elle "bugün" işaretlenenler | Ö + F |
| F3 | Proje durumu: Aktif / Beklemede / Bir gün / Arşiv | Ö |
| F4 | Liste + zaman çizelgesi baştan; haftalık takvim de yapılacak; telefonda ayrı sayfa, tablette bölünmüş | F |
| F5/X2 | Günlük süre bütçesi: haftanın her günü için kullanılabilir süre + o güne özel değiştirme; isteğe bağlı "uyanık saat aralığı" modu; aşımda kırmızı uyarı | Ö |
| F6 | Sabah "dünden kalanlar" ekranı (devret / ertele / bırak / hepsini devret) | Ö |
| F7 | Akşam "yarını planla" bildirimi; planlanmadıysa sabah "günü planla" tekrar | F |
| F8 | Gün başlangıcı ayarlanabilir, varsayılan 04:00 | Ö |
| X3 | Tempo hedefi projede ve görevde; birim hazır liste + serbest; ilerleme girişi zamanlayıcı sonrası soru + elle; geride kalınca uyarı + öneri motorunda öne çıkma (bildirim yok); birim başına süre geçmişten öğrenilir | Ö |
| X4 | Kilitli gün: tam gün + kısmi gün (o güne özel süre azaltma); rutinler durur, rutin başına "kilitli günde de devam"; bitiş tarihi kilitli güne denk gelirse uyarı; geriye dönük ≤ 7 gün | Ö |

### 4.5 "Şimdi ne yapsam?" (G)
| Kod | Karar | Kaynak |
|---|---|---|
| G1 | Süre → (ops.) enerji → bağlam otomatik → tek öneri: Başla / Başka öner / Bugün değil | Ö |
| G2 | Kural tabanlı puanlama + "neden bu?" satırı; tempo gerisindeki projeler öne çıkar | Ö + C |
| G3 | Sığmayanı önerme; "alt adımlara böl" öner | Ö |
| G4 | Ana ekran butonu + widget + bildirim + hızlı ayarlar kutucuğu. İkon kısayolu yok. | F |
| G5 | Sabit günlük bildirimler: planlama + "kalan süre" özeti (saatleri ayarlanabilir, varsayılanlı). Boşta dürtmesi opsiyonel, varsayılan kapalı. | F |

### 4.6 Zamanlayıcı ve bildirim (H, I, O3)
| Kod | Karar | Kaynak |
|---|---|---|
| H1 | Geri sayım → aşım ileri sayımı | Ö |
| H2 | Tek aktif zamanlayıcı | Ö |
| H3/O3 | Silinemeyen bildirim: görev + proje + canlı süre + Duraklat/Bitir/+5 dk; Android 16'da Live Update (kilit ekranı + durum çubuğu çipi) | Ö |
| H4 | Süre dolunca ses + titreşim. TTS yok, tam ekran alarm yok. | F |
| H5 | Hatırlatma çanı varsayılan **açık** (10 dk), kapatılabilir | F |
| H6 | İş bitince "Sıradaki: … Başlat?" | Ö |
| H7 | Opsiyonel Pomodoro (25/5) | Ö |
| H8 | Oturum kaydı + elle süre düzenleme | Ö |
| H9 | Başlangıç zamanı tabanlı, kapanma/yeniden başlatmaya dayanıklı | Ö |
| H10 | Rahatsız Etme varsayılan kapalı, opsiyonel | F |
| H11 | Ortam sesleri: belki sonra | Ö |
| I1 | Tüm hatırlatıcı türleri; hiçbiri alarm tarzı değil | F |
| I2 | Sessiz saatler (zamanlayıcı hariç) | F |
| I3 | İzinler ilk ihtiyaçta, açıklamalı | Ö |

### 4.7 Navigasyon ve ekranlar (J, X1, X9)
| Kod | Karar | Kaynak |
|---|---|---|
| X1 | 5 sekme: **Bugün · Takvim · Projeler · İstatistik · Ayarlar** + sağ altta yüzen "+" | Ö |
| J2 | Projeler ekranında üst geçiş: Projeler \| Rutinler \| Inbox | Ö + C |
| J3 | Tanıtım + örnek veri (tek tuşla silinir) | Ö |
| J4 | Tüm içerikte arama | Ö |
| J5 | Metin araması + hızlı filtreler; etiket alanı var ama öne çıkarılmaz | F + C |
| X9 | Ayarlar gruplu + ayar araması + açıklamalar + "varsayılana dön" | Ö |

### 4.8 Tasarım (K, X8)
| Kod | Karar | Kaynak |
|---|---|---|
| K1/X8 | **5 özenli arayüz teması** (DNT-6): Sade, Belge, Gece, Akış, Pastel. Markalar kopyalanmaz, "hissi" verilir | F |
| K2 | Açık / koyu / sistem / AMOLED | F |
| K3 | Dinamik renk seçilebilir | F |
| K4 | Titreşim + küçük animasyon + proje bitince konfeti; kapatılabilir | Ö |
| K5/X8c | Tema galerisi ekranı + her ön ayarın otomatik ekran görüntüleri (golden) | F + Ö |
| K6 | Yazı tipi seçilebilir; **fontlar uygulamaya gömülü** (internetten indirilmez) | F + C |

### 4.9 İstatistik ve oyunlaştırma (L)
| Kod | Karar | Kaynak |
|---|---|---|
| L1 | İlk paket: tamamlanan sayısı, proje süresi, tahmin vs gerçek, rutin serileri, tempo, bütçe kullanımı. Sonra: ısı haritası, haftalık rapor, erteleme sayısı, kontrol sıklığı. | Ö |
| L2 | Otomatik tahmin düzeltme önerisi **yok** | F |
| L3 | Oyunlaştırma seviyesi ayarlardan: Kapalı / Hafif (seri, rozet) / Orta (XP, seviye) / Ağır (puan + kendi tanımladığın gerçek ödüller + karakter seviyesi). Varsayılan: Hafif. | F + C |
| L4 | Haftalık değerlendirme (pazar akşamı "haftayı planla"), opsiyonel | Ö |
| L5 | Gün/hafta/ay/tümü + proje filtresi | Ö |

### 4.10 Giriş, takvim, widget (M, N, O)
| Kod | Karar | Kaynak |
|---|---|---|
| M1 | Tek satır + çipler; Türkçe doğal dil sonraki faz | Ö |
| M2 | Toplu yapıştırma (satır = adım, girinti = alt adım) | Ö |
| M3 | Sesle ekleme sonraki faz (yalnızca cihaz içi tanıma) | Ö + C |
| M4 | Paylaş ile Inbox'a ekleme | Ö |
| T1 | Bulut AI yok. Furkan dilediği AI'a planı yazdırıp uygulamaya yapıştırır → **içe aktarma formatı + "AI için istem kopyala" butonu**. Yerel AI belki sonra. | F + C |
| N1 | Google Takvim entegrasyonu **yok** | F |
| O1 | Widget'lar: Şimdi ne yapsam, çalışan zamanlayıcı, süre bütçesi, Bugün listesi, tempo kartı, rutin ilerlemesi (bu sırayla) | Ö |
| O2 | İki hızlı ayarlar kutucuğu: "Şimdi ne yapsam?" ve zamanlayıcı | Ö |

### 4.11 Veri, yedek, senkron (P, Q)
| Kod | Karar | Kaynak |
|---|---|---|
| P1 | Veriler cihazda (SQLite), hesap yok | Ö |
| P2 | Elle dışa/içe aktarma + otomatik günlük yedek (son 14). **Google Drive yedeği iptal** (çevrimdışı ilkesi). Yedek konumu Furkan'ın seçtiği klasör olabilir. | Ö + C |
| P3 | JSON/zip + CSV | Ö |
| P4 | Uygulama kilidi sonraki faz | Ö |
| P5 | Yerel hata günlüğü (dış servis yok) | Ö |
| Q1 | Veri modeli baştan senkrona hazır | Ö |
| Q2 | Senkron yöntemi **Faz 6 başında** kararlaştırılacak; kısıt: bulut istenmiyor → **yerel ağ / kendi cihazlar** öncelikli | F + C |
| Q3 | Alan bazında son yazan kazanır | Ö |
| Q4 | Çalışan zamanlayıcı cihazlar arası | Ö |

### 4.12 Teknik yığın (R)
| Kod | Karar | Kaynak |
|---|---|---|
| R4 | Riverpod 3 + riverpod_generator | Ö |
| R5 | Drift (SQLite) | Ö |
| R6 | go_router (StatefulShellRoute) | Ö |
| R7 | freezed | Ö |
| R8 | flutter_local_notifications + Android 16 Live Update için Kotlin köprüsü + home_widget; ön plan servisi sadece gerekirse | Ö |
| R9 | Feature-first; hesaplama motorları saf Dart, %100 birim testli | Ö |
| R10 | Türkçe arayüz, ARB altyapısı | Ö |
| R12 | Windows: tepsi, global kısayol, bildirim, başlangıçta açılma — ayarlanabilir | Ö |

### 4.13 Diğer (T, U)
| Kod | Karar | Kaynak |
|---|---|---|
| T2 | **İptal:** ekip/paylaşım, konum hatırlatması, e-posta/Slack, uygulama engelleme. **Belki sonra:** Kanban, Gantt, doküman editörü, OKR. | F |
| U1 | Sistem yazı boyutu + ekran okuyucu etiketleri | Ö |
| U2 | Hafta pazartesi başlar | Ö |
| U3 | 24 saat | Ö |
| U4 | Titreşim geri bildirimleri (kapatılabilir) | Ö |

## 5. Kapsam dışı (kesin)
iOS, macOS, mağaza yayını, bulut servisleri (Firebase/Supabase Cloud/Google Drive/Sentry), GitHub ve bulut CI, Google Takvim, TTS, tam ekran alarm, ikon kısayolu, otomatik tahmin düzeltme önerisi, ekip/paylaşım, konum hatırlatması, e-posta/Slack entegrasyonu, uygulama engelleme.

## 6. Gelecek / belki (IDEAS.md'de takip edilir)
Akıllı saat (Wear OS), web PWA, Türkçe doğal dil girişi, sesle ekleme, uygulama kilidi, yerel AI, Kanban, Gantt, doküman editörü, OKR, ortam sesleri.

## 7. Açık konular
- Senkron yöntemi (Faz 6.0'da).
- Web sürümünün kullanım senaryosu (Faz 7'den önce sorulacak).
- 5 tema Furkan tarafından onaylandı (2026-12-01); koyu sürümler ve Gece'nin açık sürümü 0.4.1'de türetilip denetçiye sunulacak.

## 8. Teknik doğrulama sonuçları (Faz 0.2'de doldurulur)
| Konu | Sonuç | Tarih |
|---|---|---|
| Bildirim eyleminden arka planda DB yazma (0.2.3) | **Çalışıyor.** `drift_flutter` `DriftNativeOptions(shareAcrossIsolates: true)`: UI izolatı ve eklentinin arka plan izolatı tek drift sunucu izolatını `IsolateNameServer` ile paylaşır; UI ölüyse ilk açan sunucuyu kurar. Açıkken (Patrol, UI DB'yi açık tutarken) ve süreç `am kill` ile öldürülmüşken (adb betiği, gerçek dokunuş) `action:*@background` yazıldı. Arka plan girişinde `DartPluginRegistrant.ensureInitialized()` şart. | 2026-12-01 |
| Geri sayan chronometer + eylem butonları (0.2.2) | **Çalışıyor, sürüm notuyla.** `flutter_local_notifications` **22.3.3**: `usesChronometer + chronometerCountDown + when`, `ongoing`, 3 eylem (Duraklat/Devam · Bitir · +5 dk), eylemler arka plan izolatında. **23.x `compileSdk 37` istiyor**; makinede platform 37 yok → 22.3.x'te kalınır (37 kurulunca yükseltme; KURULUM gerektirir). Test notu: kronometre paneli her saniye yeniden çizdiği için UiAutomator "idle" olamıyor → Patrol paneldeki butona dokunamıyor; testte eylemin `PendingIntent`'i köprüden gönderilir (sistemin dokunuşta yaptığıyla aynı yol), gerçek dokunuş adb betiğinde. Bildirim kanalı "Sessiz" bölümünde ama açık (genişletilmiş) görünüyor. | 2026-12-01 |
| Android 16 Live Update köprüsü (0.2.4) | **Çalışıyor.** Kotlin `MethodChannel`; `Notification.ProgressStyle` + `setShortCriticalText` + kronometre; terfi isteği `android.requestPromotedOngoing` extra'sı ile (setter yalnız 36.1 SDK'sında; compileSdk 36 kalır). `POST_PROMOTED_NOTIFICATIONS` manifestte. **36.1 (`task_flow_telefon_36_1`): `promoted=true`** (`FLAG_PROMOTED_ONGOING`). **36.0: `canPostPromotedNotifications()=false` → normal sürekli ilerleme bildirimine düşüyor** (ayrıca `forceFallback` testi). Karar: köprü `SDK_INT >= 36 && canPostPromotedNotifications()` ile seçer. | 2026-12-01 |
| Patrol emülatörde (0.2.1) | **Çalışıyor.** patrol 4.12.0 + CLI 4.10.0; testler `integration_test/` (`patrol.test_directory`). İzin penceresi onaylama + bildirim paneli aç/kapa geçti. Notlar: test adlarında `:` kullanma (Patrol aynı önekli adları birleştirip birini atlıyor); patrol KGP uyguluyor (Flutter "Built-in Kotlin" uyarısı, şimdilik derleniyor). | 2026-12-01 |
| Golden test + gömülü font (0.2.6) | **Çalışıyor.** `test/flutter_test_config.dart` her test dosyasından önce 6 gömülü aileyi (`FontLoader`, `rootBundle`) ve SDK'daki `MaterialIcons`'ı yükler; Ahem'e düşmediği testle ölçülür. Yerleşik `matchesGoldenFile` (alchemist gerekmedi, yeni paket yok); `test/support/golden.dart` sabit yüzey (400×640, dpr 1) + açık/koyu × metin ölçeği 1.0/1.5 üretir, görseller `test/goldens/<ad>/<parlaklık>_<ölçek>x.png`. Windows'ta ayrı süreçlerde 3 koşu piksel-birebir aynı. Not: golden'lar bu makinede üretilir; başka işletim sisteminde font işleme farkı beklenir (yalnız Windows'ta koşulur). | 2026-12-01 |
| Release'te INTERNET izni yok (0.2.7) | **Çalışıyor.** Üç katman: (1) kaynak manifestler, (2) Gradle birleşik release manifesti, (3) **asıl release APK** `aapt2 dump permissions` ile (`guard.dart apk-permissions`; en yeni build-tools'taki aapt2). `check.ps1 -Full` release APK'yı derleyip denetler. Release APK izinleri: yalnız `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. Negatif kontrol: debug APK'da INTERNET yakalandı (çıkış 1). | 2026-12-01 |
| Kesin alarm + yeniden başlatma (0.2.5) | **Çalışıyor.** `USE_EXACT_ALARM` ile `canScheduleExactNotifications()=true`, izin istemeden; `exactAllowWhileIdle` zamanında çaldı. Yeniden başlatma: eklentinin `ScheduledNotificationBootReceiver`'ı planlı bildirimleri yeniden kurar; kendi `BootReceiver`'ımız başsız motorda Dart `bootMain`'i çalıştırıp süreğen zamanlayıcı bildirimini DB'den kurar. Emülatörde BOOT_COMPLETED, `boot_completed=1`'den ~30 sn sonra geliyor. | 2026-12-01 |
| Flutter 3.50 `material_ui` paket uyumluluğu (0.2.8) | **Çalışıyor, iki çözümle.** Atılan dalda 10 paket (`flutter_local_notifications`, `home_widget` 0.10.0, `image_picker` 1.2.4, `file_picker` 13.4.1, `flutter_image_compress` 2.5.1, `fl_chart` 1.3.2, `confetti` 0.8.0, `dynamic_color` 2.1.0, `archive` 4.7.1, `patrol` 4.12.0) API'leriyle eklendi. **Debug APK: geçti** (emülatörde açıldı, hata yok, dinamik renk geldi). `material_ui` içinde render widget testi: geçti. **Windows debug: FLN hariç geçti.** Sorunlar ve çözümler: (1) FLN 23.x `compileSdk 37` ister → **22.3.3'e sabitle** (37 kurulunca yükselt). (2) `flutter_local_notifications_windows` ATL ister (`atlbase.h`) → **KURULUM GEREKİYOR**: VS Build Tools 2022 "C++ ATL for latest v143 build tools" (Faz 5'e kadar engel değil). (3) `material_ui` kendi `Theme`/`ThemeData`'sını tanımlar (çatal): `package:flutter/material` kullanan paketler temamızı göremez → `fl_chart` yalnız `CandlestickChart`'ta `Theme.of` okur (kullanmıyoruz; renkleri her grafikte açıkça veririz), `confetti` yalnız `Colors` sabitleri kullanır (zararsız), `dynamic_color` 2.1.0 zaten `material_ui`'de. (4) KGP uyarısı: `flutter_image_compress_common`, `home_widget`, `patrol` — gelecek Flutter'da derleme kırılabilir; sürüm yükseltmelerinde izlenir. | 2026-12-01 |

**Paket sürümleri (ROADMAP 0.1.2):** seçilen sürümler ve gerekçeleri `docs/PROGRESS.md` → "Paket gerekçeleri" tablosunda tutulur (tek yer; çalışma yönergesi kural 8). — 2026-11-30

## 9. Değişiklik geçmişi
- 2026-11-30 — v1 (A–K) cevapları işlendi.
- 2026-11-30 — v2 (X, L–U) cevapları işlendi; belge tamamlandı; tasarım ve yol haritası bu sürüme göre üretildi.
### Uygulayıcı kararları
- 2026-11-30 — **C1 — Uygulayıcı önerisi.** ✔ denetçi onaylı. ROADMAP 0.1.2'deki "D §1.3 paket seti" yalnızca çekirdek paketlerle uygulandı (Riverpod, Drift, go_router, freezed/json, uuid, intl, path_provider, kod üreticiler, lint, mocktail). Özellik paketleri (bildirim, ek dosya, grafik, konfeti, arşiv, dinamik renk, widget, paylaşım, Windows, patrol) **ilk kullanıldıkları ROADMAP adımında** gerekçesiyle eklenir. Neden: kullanılmayan bağımlılık ve yerel yapılandırma yükü (ör. `flutter_local_notifications` desugaring) erken gelmesin; çalışma yönergesi kural 8 (paket başına gerekçe) adım adım uygulanabilsin. Sürümler PROGRESS "Paket gerekçeleri" tablosunda (K §8 notu).
- 2026-11-30 — **C2 — Uygulayıcı önerisi.** ✔ denetçi onaylı. Motorlarda yasaklı importlar çalışma yönergesindeki sıkı listeye göre denetlenir: `package:flutter`, `package:drift`, `dart:io`, `dart:ui` (DESIGN §1.2 yalnız ilk ikisini sayıyordu).
- 2026-12-01 — **C3 — Uygulayıcı önerisi, denetçi onayı bekliyor.** `android/gradle.properties` (ve spike) içinde `android.builder.sdkDownload=false`: AGP eksik SDK platformunu paylaşılan SDK'ya kendiliğinden indirmez, hata verir. Neden: 0.2.8 taramasında FLN 23'ün `compileSdk 37` isteği yüzünden AGP `platforms/android-37.0`'ı (149 MB) sessizce kurdu (çalışma yönergesi kural 10 ihlali); fark edilince silindi, sistem eski hâline döndü. Yeni platform gerekirse RAPOR'da KURULUM GEREKİYOR.

- 2026-12-01 — **C4 — Uygulayıcı önerisi.** ✔ denetçi onaylı. Ayarların kapsamı (DATA_MODEL §7 `scope`): **görünüm ayarları** (tema, açık/koyu, ileride metin boyutu/vurgu) `device` — telefon ile tablet/masaüstü farklı seçilebilsin; **zaman ve görev varsayılanları** (gün başlangıcı, varsayılan süre) `synced`. Registry'de `AppSettings` sınıfında (Drift tablosu `Settings` ile ad çakışmasın diye).
- 2026-12-01 — **C5 — Uygulayıcı önerisi.** ✔ denetçi onaylı. Sade'nin **koyu sürümü ve referansta olmayan token'lar** (tehlike/başarı rengi, perde, koyu vurgu seçenekleri) 0.3.9'da türetildi (`lib/core/theme/themes/sade.dart`); 0.4.1'de denetçi onayına sunulur. Referans değerler birebir tutuldu; kontrast bulgusu: `#3B6FF5` üstüne beyaz yazı 4,39:1 (<4,5; 15/600 düğme metni "büyük metin" sayılır ≥3:1) — 0.4.6'daki kontrast testinde sıkı eşik kararı gerekir.
- 2026-12-01 — **C6 — Uygulayıcı önerisi.** ✔ denetçi onaylı. 0.4.2/0.4.3 gelene kadar alt sekme çubuğu, NavigationRail ve ayar satırlarındaki simgeler **geçici olarak** Material bileşen/simge setiyle (tema token'larından boyalı) çizilir; DNT-7'ye göre 0.4'te tamamen tasarım kitine geçilir. Yeni ekran bunlara bağlanmadan önce 0.4 bitmelidir.
- 2026-12-01 — **C7 — Uygulayıcı önerisi.** ✔ denetçi onaylı. UUID v7 kendi küçük üreticimizle (`lib/core/ids`) yapıldı: aynı milisaniyede ve saat geri atlayınca da **kesin artan** kimlik gerekiyordu (`uuid` paketi yalnız zaman damgası veriyor). `uuid` bağımlılığı şimdilik kullanılmıyor; denetçi kararına göre kaldırılır (pubspec'ten çıkarmak paket değişikliği olduğundan yapılmadı).

- 2026-12-01 — **C8 — Uygulayıcı önerisi.** ✔ denetçi onaylı. DNT-11'e ek: `accentText` (accentStrong'un, vurgu renkli metnin **sayfa zemininde** de 4.5:1 vermesi için gerekirse biraz daha koyulaştırılmış hâli; Sade/Belge'de accentStrong ile aynı, Akış/Pastel'de farklı) ve `accentGraphic` (bilgi taşıyan grafikler — halka, çubuk, onay — için: referans vurgu zeminle ve kartla ≥3:1 ise o, değilse accentStrong). accentStrong DNT-11'deki beklenen örneklerle birebir (≤2/255 fark); Pastel örneği (#E0844A→#BB5C20) tema varsayılanı olmayan 4. vurgu seçeneği.
- 2026-12-01 — **C9 — Uygulayıcı önerisi.** ✔ denetçi onaylı. Dokunma alanı ≥44 dp kuralı (D §6 kural 6) gereği tüm satırlar en az 44 dp yüksek; Gece ve Belge'nin taslaktaki daha sıkı satır yüksekliği (≈34 dp) uygulanmadı, yoğunluk yazı boyutu ve boşluklarla korundu.
- 2026-12-01 — **C10 — Uygulayıcı önerisi.** ✔ denetçi onaylı, **değişti** (bkz. C8–C13 özeti). `textFaint`/`textGhost` (biten ve sıradaki işler, taslakta bilinçli soluk) 4.5:1 testinden muaf; bunlar dışındaki tüm metin çiftleri 10 tema varyantında 4.5:1 testli. Akış'ın mavi kapsülündeki beyaz tik yalnız glif (3:1).
- 2026-12-01 — **C11 — Uygulayıcı önerisi.** ✔ denetçi onaylı. İkon seti taslaklardaki SVG şekillerinden elle derlendi (`AppIcons`, 20 ikon, küçük bir SVG yol ayrıştırıcısıyla çizilir); yeni paket yok, font yok. `Icons.*` ve stok Material bileşenleri `design-rules` bekçisi (check.ps1) ile yasak.
- 2026-12-01 — **C12 — Uygulayıcı önerisi.** ✔ denetçi onaylı. Bileşen galerisi Ayarlar'ın altındaki "Bileşen galerisi" satırından her sürümde (release dahil) açılır; Furkan'ın faz kontrolü için. Ayarlar kaydını değiştirmez.
- 2026-12-01 — **C13 — Uygulayıcı önerisi.** ✔ denetçi onaylı. Yeni ayarlar (cihaz kapsamlı): `appearance.textScale` (%80–150, adım 5, sistem ölçeğiyle çarpılır), `appearance.accent` (0–3), `appearance.highContrast`. Yüksek kontrast: metin saf siyah/beyaz, ikincil metin = ana metin, çizgiler ikincil metin renginde, çizgi kalınlığı 1.5/2. Dinamik renk 4.1.3'te.
- 2026-12-01 — **C8–C13 özeti:** C8 ✔ · C9 mobilde ≥44 dp ✔ (masaüstünde Faz 5'te yoğun seçenek) · C10 değişti: tamamlanmış/atlanmış öğeler muaf, 'sıradaki' öğeler en az 3:1 · C11 ✔ · C12 galeri Ayarlar'da 'Geliştirici' grubu altında ✔ · C13 ✔
- 2026-12-01 — **C14 — Uygulayıcı önerisi.** ✔ onaylı (DNT-19). (1) `projects.color` ARGB yerine **palet dizini** (0–7) saklar: renk tema ve açık/koyu değişince doğru kalır; oluşturmada en az kullanılan dizin atanır (DATA_MODEL §3 güncellendi). (2) Kit'e form bileşenleri eklendi (0.4 kitinde yoktu): `AppTextField`, `ChoiceRow`, `ColorSwatchRow`, `showAppDatePicker` (Material tarih seçicisi varsayılan görünüm olacağından kendi ay ızgarası) ve `AppIcons.dragHandle`/`chevronLeft`; galeriye "Form alanları" bölümü. (3) Hata düzeltmesi: Sade'nin büyük harfli başlıkları `toUpperCase` ile "AKTIF" yazıyordu; Türkçe `upperTr`/`lowerTr` (`İ`/`ı`) eklendi. (4) Proje kartında ilerleme/kalan süre görevler (1.2) gelince dolacak; şimdilik yalnız son tarih ve havuz seçim modu gösterilir. (5) `todayProvider` (mantıksal gün, `time.dayStart` ayarına göre) çekirdeğe eklendi. (6) Proje düzenleme sayfası kabuğun dışında tam ekran rota (`/projects/:id/edit`); dokun ve basılı tut aynı sayfayı açar, proje detayı 1.2.3'te gelir.
- 2026-12-02 — **C15 — Uygulayıcı önerisi.** ✔ onaylı (DNT-20; «Toplu ekle (yapıştır)» → 1.4.4, «şablon» → 1.5.9). (1) Yeni ayarlar (DESIGN §5): `today.upcomingMode` (`faded`|`compact`|`all`, D2), `today.dimmedCount` (1–6, 3), `today.rowTap` (`detail`|`start`, D9, cihaz), `today.swipeRight` (`complete`, cihaz) / `today.swipeLeft` (`postpone`, cihaz) (D8; `complete`|`postpone`|`none`), `tasks.prioritySystem` (`three`|`four`|`eisenhower`), `appearance.haptics` (açık, cihaz). Ayarlar ekranına kendiliğinden girdi. (2) Notlardaki ve Bağlantı alanındaki adresler bağlantı olarak çizilir; dokununca **panoya kopyalanır** (yeni paket yok): tarayıcıda açma, ek görüntüleyiciyle birlikte 1.3.3'te paket kararıyla gelir (IDEAS). (3) Kaydırma satırı yerinden oynatmaz: sağ/sol eylem yapılır, satır veri değişince listeden çıkar (Dismissible `confirmDismiss` her zaman `false`); ertele menüsü: Yarın · Hafta sonu (en yakın cumartesi) · Haftaya (Pazartesi) · Tarih seç. Ertele `planned_date` yazar ve `postpone_count`'u artırır. (4) Tamamlama: onay kutusu → titreşim → 300 ms üstü çizili+bulanık önizleme (**bu sırada veri yazılmaz**) → yazma → 400 ms kayarak çıkış → sıradaki 1,2 sn vurgu → 4 sn Geri al. Geri al, görevin önceki durumunu (durum, bitiş, sıra, planlanan gün, erteleme sayısı) aynen yazar. (5) Proje sayfası rotası `/projects/:id`; kart dokunma = proje sayfası, basılı tut = düzenleme sayfası (1.1'de dokunma düzenlemeydi). Görev sayfası `/task/:id` (derin bağlantı `taskflow://task/<id>` zaten bu yola düşüyordu). (6) Proje başlığı meta metni uzayabildiği için `ProjectHeader` satırı sağdaki metni genişliğin %50'sine (etiketleri %60'ına) sınırlıyor, 2 satıra sarıyor; Gece'nin kit golden'ında 98 px'lik ince fark oluştu, golden'lar bilinçli güncellendi. `ProjectHeader.onLongPress` ve `AppTextField.focusNode` eklendi. (7) Proje sayfası menüsünde yalnız *Projeyi düzenle* ve *Görevleri düzenle* var; DESIGN §3.8'deki toplu ekle (yapıştır) ve şablon ENGINES §13/şablon fazlarında gelir. (8) `test/goldens/failures/` (flutter_test hata çıktısı) yanlışlıkla izleniyordu; indeksten çıkarıldı, `.gitignore`'a eklendi.

### Denetçi kararları
- 2026-11-30 — **DNT-1** — Çevrimdışı ilkesi uygulamanın **çalışma anı** içindir. Derleme anında ağ (pub get, Gradle, sqlite3'ün sha256 doğrulamalı ikili indirmesi) kabul. Release APK'da `INTERNET` izni yok kuralı aynen geçerli.
- 2026-11-30 — **DNT-2** — `material_ui` ayrışması nedeniyle üçüncü taraf paket uyumluluğu ROADMAP 0.2.8 ile önceden doğrulanır.
- 2026-11-30 — **DNT-3** — Live Update API 36.1'de geldi. Makinede kurulu 36.1 sistem imajıyla (`sdkmanager --list_installed`) `avdmanager` kullanılarak `task_flow_telefon_36_1` AVD'si oluşturulabilir; yeni indirme gerekiyorsa RAPOR'da "KURULUM GEREKİYOR". Ana emülatör `task_flow_telefon` kalır; Live Update testleri 36.1'de koşar.
- 2026-11-30 — **DNT-4** — Kesirli sıra anahtarında sıralama her zaman `(sort_key, id)`. 50 karakter sınırında yalnız o listenin yeniden anahtarlanması kabul edilen nadir istisnadır (ENGINES §12).
- 2026-11-30 — **DNT-5** — İtalik fontlar gömülmez. `BASLANGIC.md` klasör yolundan bağımsız yazılır.
- **DNT-6** (2026-12-01, Furkan ile) — 12 ön ayar yerine **5 özenli tema**: **Sade** (Things hissi, varsayılan), **Belge** (Notion hissi), **Gece** (Linear/Akiflow hissi, koyu), **Akış** (Structured hissi, zaman çizelgesi odaklı), **Pastel** (modern pastel). Her temanın açık + koyu sürümü ve kendi paletinden 4 vurgu rengi. Kesin ayarlar: **tema, açık/koyu/sistem, metin boyutu**. Yüksek kontrast ayrı tema değil, her temada açılan erişilebilirlik ayarı. His birebir yakalanır; başka ürünün logo/ikon/ekranı kopyalanmaz. Görsel referans: `docs/design/ref/*.dc.html`, token'lar: `docs/design/TOKENS.md`. Furkan onayladı.
- **DNT-7** (2026-12-01) — Varsayılan Flutter Material görünümü **yasak**. Faz 1'den önce **0.4 Tasarım temeli** (token'lar, ikonlar, bileşen kiti, tema ayarları, galeri + golden). 1.2, 1.7, 1.8 sonlarında ekran görüntüleriyle görsel denetim.
- **DNT-8** (0.2 raporu) — **C3 onaylandı** (`android.builder.sdkDownload=false`): derleme araçları paylaşılan SDK'ya kendiliğinden bir şey indiremez; eksik bileşen olursa derleme açık hatayla durur ve "KURULUM GEREKİYOR" yazılır. 0.2.8'deki istem dışı indirmeyi fark edip geri alman doğru davranıştı.
- **DNT-9** (0.2 raporu) — `flutter_local_notifications` **22.3.x'e sabitlenir** (Android tarafı yeterli; Live Update kendi Kotlin köprümüzde). Android SDK Platform 37 ve VS "C++ ATL (v143)" kurulumları **Faz 5 öncesine toplu** bırakılır: denetçi kurulum betiğini günceller, Furkan tek seferde çalıştırır. Bir paket daha önce Platform 37 isterse "KURULUM GEREKİYOR" yaz.
- **DNT-10** (0.2 raporu) — `spikes/` klasörü `analysis_options.yaml`'da analiz dışına alınır (check.ps1 süresi); spike kodu 1.8'de gerçek koda taşınınca silinir. KGP uygulayan paketler (patrol, home_widget, flutter_image_compress_common) sürüm yükseltmelerinde izlenir (IDEAS.md değil, PROGRESS "İzlenecek riskler" listesine). fl_chart'ta renkler her zaman tema token'larından açıkça verilir.
- 2026-12-01 — **DNT-11** — Kontrast: her temada iki vurgu token'ı. `accent` = onaylı referans renk (dolgu, çubuk, halka, ikon). `accentStrong` = aynı ton, açıklığı 4.5:1 olana kadar otomatik koyulaştırılmış (Gece'de gerekirse açılaştırılmış) sürüm; üzerinde metin taşıyan vurgu yüzeyleri ve vurgu renkli metin bunu kullanır. Eşikler: normal metin 4.5:1, büyük metin (≥24 px veya ≥19 px kalın) 3:1, bilgi taşıyan metin dışı öğeler 3:1 (altındaysa `accentStrong`). Türetme kodda ve testli, elle sabit yazılmaz. Beklenen örnekler: Sade #3B6FF5→#376CF5, Belge #2383E2→#1C77D2, Akış #F0603E→#DD3811, Pastel #E0844A→#BB5C20.
- 2026-12-01 — **DNT-12** — `uuid` paketi kaldırılır (C7).
- 2026-12-01 — **DNT-13** — patrol teşhisi: `where.exe patrol` `Pub\Cachein\patrol.bat`'ı buluyor ve klasör Git Bash PATH'inde; sorun Git Bash'in `.bat`'ı uzantısız çalıştıramaması. çalışma yönergesi §7'ye "Git Bash'te `patrol.bat` kullan" notu eklendi; ortam betiği değişikliği gerekmiyor.
- 2026-12-01 — **DNT-14** — "Vakit kalırsa" havuzları: gereklilik ve hobi gibi "bir ara yapılacaklar" listeleri. Proje tipi `pool`; Furkan madde madde liste verir (toplu ekleme). Bugün'ün en altında havuzdan en az 1 öğe görünür; seçim havuz başına sıradaki (en üstteki, varsayılan) veya rastgele (tarih tohumlu, gün içinde sabit, "başka göster" ile değişir). Plan bitince bölüm vurgulanır ("Bugünlük plan tamam — vaktin varsa:"). Tekrarlanabilir öğeler (hobi) yapılınca havuzun sonuna gider. Havuz öğeleri bütçede planlanan sayılmaz. Öneri motoru plan bitince veya aday yokken havuzdan önerir. Ayarlar: gösterilecek sayı (1), görünürlük (her zaman en altta / sadece plan bitince), seçim modu.
- 2026-12-01 — **DNT-15** — GitHub: depo https://github.com/frkn1446/task_flow (herkese açık, MIT lisansı). Yerel git sürer; denetçi onaylı her alt faz sonunda push. GitHub Actions/bulut CI yok. Uygulamanın çalışma anı çevrimdışı ilkesi değişmez (DNT-1).
- 2026-12-01 — **DNT-16** — 0.4 görsel denetimi: tasarım onaylı, düzeltilecekler: (1) yüzen ekle düğmesi ve Akış'ın yüzen sekme çubuğu altında sert kenarlı gri blok → gerçek bulanık gölge; (2) koyu temalarda açık vurgu dolgusu üstünde beyaz yazı okunmuyor (Sade ve Pastel "Şimdi ne yapsam?") → dolgu üstü metin rengi kontrasta göre otomatik seçilsin; 10 token setinde tüm dolu düğme etiketleri ≥4.5:1 testi; (3) "Vazgeç" (tehlike) düğmesi diğerlerinden ince → aynı yükseklik; (4) Pastel koyu zamanlayıcı kartında "18:42" görünmüyor; (5) Akış zaman çizelgesi her zaman saat sırasında (galeride 13:00'dan sonra 11:30 var); sıradaki (soluk) öğenin kapsülü de soluk; (6) Gece proje başlığının sağındaki açıklamasız "12" → kaldır veya anlamlı etiket; (7) "sıradaki" soluk metinler en az 3:1.
- 2026-12-01 — **DNT-17** — 0.5 onaylı; geçmişin ilk push öncesi yeniden yazılması doğru. PROGRESS'teki geçersiz commit hash'leri commit başlıklarıyla değiştirildi.
- 2026-12-02 — **DNT-18** (Furkan) — Depoda geliştirme aracının adı geçmez. Commit geçmişindeki ortak yazar satırları silindi, atıf kapatıldı. Çalışma yönergesi ve araç ayarları yalnız yerelde. Belgelerde rol adı "uygulayıcı". Bu yeniden yazım için tek seferlik `--force-with-lease` verildi; sonrasında force-push yasağı sürer.
- 2026-12-02 — **DNT-19** (1.1 raporu) — 0.4.7 onaylı (denetçi yeni genel_*.png'leri doğruladı; textGhost ≥3:1 için #B3B8C0 değişti → docs/design/TOKENS.md güncellendi). 1.1 onaylı; C14 onaylı. Devirler 1.2.1'in kabulüne eklendi. Patrol her görsel denetim adımında (1.2.11, 1.7.9, 1.8.14) emülatörde koşulur. Alt faz başına tek commit kabul.
- 2026-12-02 — **DNT-20** (0.5.7 + 1.2 raporu) — 0.5.7 onaylı; eski commit'lerin dosya içeriklerindeki ad kabul. 1.2 ve C15 onaylı. "Bugün'e katkı" Faz 2'ye değil 1.7.1 Bugün derleyicisine aittir. TOKENS.md'deki textGhost değerleri hesapla değil çalışan token setinden okunarak 10 set için yazıldı. Patrol koşuları emülatörde temiz durumla başlar (`pm clear`; `tool/patrol.ps1`); test kalıntılarını uygulayıcı temizler. 1.3.3'te bağlantı açma için `url_launcher` eklenebilir (INTERNET izni gerektirmez; release izin denetimi sürer; gerekçe PROGRESS'e yazılır).
- 2026-12-02 — **C16 — Uygulayıcı önerisi, denetçi onayı bekliyor.** ✔ onaylı (DNT-21; izin beyaz listesi şartıyla) (1) `open_filex` 5.0.0 eklendi: eki başka uygulamada açmak (1.3.3) Android 7+ FileProvider ister; url_launcher yerel dosyayı açamaz. DNT-20 yalnız url_launcher'a izin vermişti; gerekçe PROGRESS paket tablosunda, `INTERNET` izni yok (release manifest denetimi yeşil). (2) Ekler `tasks` özelliğinin altında (`tasks/{data,domain,presentation}/attachments`): mimari testi özellik klasör listesini sabitliyor. (3) Ek satırı sahibinin çöpe gitmesinden etkilenmez; sahip geri gelince ekler de gelir (alt adımlarla aynı kural, DATA_MODEL §3). Ek tek başına silinince `deleted_at` dolar, dosya diskte kalır (çöp süresince geri yüklenebilir); kalıcı silme `purge` ile dosyayı da siler (1.9'da çöp kutusu bağlar). (4) Fotoğraf küçültme: uzun kenar 1920, kalite 85, yalnız jpg/png/webp/heic; kazanç yoksa veya kodlayıcı hata verirse özgün dosya saklanır (hata loglanır). Yeni ayar `tasks.shrinkPhotos` (cihaz, açık). (5) Not/Bağlantı adresine dokunma tarayıcıda açar; açan yoksa panoya kopyalar ve söyler. (6) Rutin ve rutin adımı sahip türleri depoda hazır; arayüz bağlantısı rutinler (1.5) gelince eklenir, bu yüzden 1.3.4 şimdilik görev ve proje (düzenleme sayfası) için arayüzlüdür. (7) Eksik dosya: görüntüleyicide yer tutucu + "Yeniden ekle" (eski satır silinir). (8) Test altyapısı: `bootstrapApp({overrides})` eklendi; Patrol sistem seçici ekranlarını güvenilir süremediği için yalnız seçici sahte, dosya deposu/özet/Android küçültücü gerçektir.
- 2026-12-02 — **DNT-21** (1.3 raporu + 1.2 görsel denetimi) — 1.3 ve C16 onaylı. Şartlar: (a) release manifesti için izin beyaz listesi testi (`check.ps1 -Full`); listede olmayan izin (ör. `REQUEST_INSTALL_PACKAGES`, `INTERNET`, geniş depolama) derlemeyi kırar; (b) `tool/patrol.ps1`'e süre sınırı + temiz kapanış; (c) gerçek kamera/dosya seçici kontrolü `docs/manual_checks/faz-1.md`'ye; (d) rutin/rutin adımı ek arayüzü 1.5.3'e devredildi. 1.2 görsel düzeltmeleri: (1) Proje sayfası başlık satırında yalnız ad kalır; meta alttaki tarih satırıyla tek satırda (taşarsa kısaltılır); (2) Gece Projeler listesinde meta metni kullanılabilir genişliği kullanır; (3) Görev sayfasındaki Not kartında ipucu yalnız boşken görünür; (4) «Yeni görev» alanı ile «Ekle» düğmesi aynı yükseklikte (≥44 dp).
- 2026-12-02 — **C17 — Uygulayıcı önerisi, denetçi onayı bekliyor.** ✔ onaylı (DNT-22) (1.4) (1) Projeler sekmesindeki üst geçiş şimdilik **Projeler | Inbox** (AppChip satırı); Rutinler 1.5'te araya girer. Inbox çipi açık görev sayısını gösterir. (2) Inbox satırı: onay kutusu (tamamlar, Geri al), dokununca görev sayfası, sağda «Projeye taşı» düğmesi (proje seçici, Geri al'lı). Taşınan görev hedef projenin **sonuna** gider, durumu korunur; havuz dışına taşınan tekrarlanabilir öğe tekrarı bırakır (DNT-14). (3) Hızlı ekleme (+): tek satır + çipler (Süre, Proje, Tarih, Öncelik, Daha fazla) + Toplu + Ekle. Hedef varsayılan Inbox; «Tarih» **planlanan günü** yazar (Bugün · Yarın · Hafta sonu · Haftaya · Tarih seç); öncelik seçenekleri `tasks.prioritySystem` ayarını izler; «Daha fazla» görevi ekleyip görev sayfasını açar; ekleme sonrası Geri al çubuğu. (4) Ayrıştırıcı (`plan_import`, ENGINES §13) belirsiz kalan ayrıntılar: `#`…`######` başlık (boşluklu); madde işareti `- * • – 1. 1)` veya işaretsiz satır; girinti **göreli** (en küçük girinti 0 sayılır), tab = 2 boşluk, daha derin girinti de düz alt adım; `>` satırı önceki göreve eklenir (görevden önceki not uyarı verir); etiketler büyük/küçük harf ve Türkçe harf duyarsız; `!yüksek|orta|düşük` → 1/2/3, `!1`–`!4` kanonik; süre `25dk`, `1sa30dk`, `1,5sa` (1 dk–24 sa); miktar `<sayı> <birim>`; tanınmayan, geçersiz (tarih/süre/değer) ya da aynı türden ikinci etiket **metinde kalır**, ilk üçü uyarı verir; etiketlerden sonra başlığı boş kalan öğe atlanır (uyarı). (5) Toplu sayfa `/import[?project=<id>]` (proje menüsündeki «Toplu ekle» projeyi önceden seçer): yapıştır alanı, «AI için istem kopyala», «Panodan yapıştır», canlı önizleme (proje/görev/alt adım sayıları, süre-öncelik-son gün-miktar çipleri, uyarılar), hedef: **Metne göre** (başlık = yeni proje, `[havuz]` = havuz, başlıksızlar Inbox) · **Inbox** · mevcut proje/havuz (başlıklar kullanılmaz, önizleme söyler). Kayıt tek işlemde; yarıda hata hiçbir şey bırakmaz. Onaydan sonra Geri al yok (önizleme güvencesi). 1.4.7 (havuza madde madde liste) aynı sayfadır: hedef olarak havuz seçilir. (6) «AI için istem» metni `importPrompt` ARB anahtarında; araç/ürün adı içermez (testle korunur); istemin sonundaki örnek ayrıştırıcıdan uyarısız geçer (testli). (7) Kit: `AppButton`, sınırlı-gevşek genişlikte (Wrap) tam genişliğe yayılıyordu; içerik genişliğine düzeltildi (kit ve Projeler golden'ları bilinçli güncellendi). `AppTextField.label` boş verilirse etiket satırı çizilmez. (8) `TaskRepository.create` energy/context/target alanlarını, `moveToProject` + `restoreMove` eklendi; şema değişmedi. «Hızlı ekleme yakında» yer tutucu metni (`quickAddComingSoon`) kaldırıldı.
- 2026-12-02 — **DNT-22** (1.4 raporu) — 1.4 ve C17 onaylı; DNT-21'in 4 görsel düzeltmesi denetçi tarafından doğrulandı. İzinler: `READ_MEDIA_IMAGES/VIDEO/AUDIO` ve `READ_EXTERNAL_STORAGE` manifestten `tools:node="remove"` ile atılır (sistem fotoğraf seçici ve SAF izin istemez); izin beyaz listesi boşaltıldı (yalnız uygulamanın kendi `<appId>.*` izni geçer). Bildirim/alarm izinleri 1.8'de gerekçesiyle beyaz listeye eklenir. Gerçek sistem seçicileri (Galeri: sistem fotoğraf seçici, Dosya seç: SAF) emülatörde `integration_test/system_picker_test.dart` ile Patrol'le sürülür. Küçük düzeltme: görev sayfasında başlık yanındaki daire, başlık kutusuyla dikeyde ortalı (etiket satırın üstüne alındı; regresyon testli).
- 2026-12-02 — **C18 — Uygulayıcı önerisi, denetçi onayı bekliyor.** ✔ onaylı (DNT-23); duraklatmada missed kayıtları yumuşak silinir, Geri al ile döner; spor set kayıtları 1.6.4'te. (1.5) (1) **Tekrar motoru** (ENGINES §2): kural JSON'u `RecurrenceRule` ile doğrulanır (`weekly` günleri 1–7 ve boş değil, `every_n_days` n≥1, `monthly_day` 1–31 — kısa aylarda ayın son günü, `times_per_week` 1–7). `isDue` sonucu `due | carried(kaynak gün) | notDue`. Devir: kuralın **önceki vadeli günü** açıksa (kayıt yok, duraklatılmamış, kilitli değil) sonraki vadeli güne dek her gün `carried` görünür; bitiş tarihinden sonra devir yok; `times_per_week` devretmez; 366 günden eski vadeli gün aranmaz. Kaydı olan her gün (done/not_needed/skipped/missed) kapalıdır. `nextOccurrences` `times_per_week` için boş döner (sabit günü yok). (2) **Seri motoru** (ENGINES §7): gün bazlı; `done` +1, `not_needed`/vadesiz/duraklatılmış/kilitli gün ve bugün (açıkken) nötr, `skipped`/`missed`/geçmişte kimsenin kapatmadığı vadeli gün eksi; her ISO haftasında ilk `allowedMisses` (varsayılan 1) eksi affedilir, sonraki seriyi sıfırlar. `times_per_week` rutinlerde seri **hafta** sayar: biten hafta yeterli `done` ile +1, eksik biten hafta seriyi sıfırlar (içinde duraklatma/kilitli gün olan veya başlangıç haftası olan eksik hafta nötr; sürmekte olan hafta nötr). `completionRate(aralık)` yapılan/vadeli (not_needed ve bugünün açığı dışarıda; `times_per_week`'te hafta başına min(done,hedef)/hedef). Rozet seri ≥ 2 iken görünür. (3) **Şema v5** (DATA_MODEL §4 notları): `routines`, `routine_steps`, `routine_logs`, `routine_pauses`, `templates`; `workout_set_logs` Faz 2'ye bırakıldı. `routine_logs` tekil dizini silinmişleri de kapsar; sonuç geri alınınca satır yumuşak silinir, aynı güne yeni sonuç satırı diriltir. Bitmemiş zincir ilerlemesi cihaz durumunda (`ui_state`, `routine_run:<id>:<gün>`) tutulur, bitince `step_progress` olarak yazılır. (4) **Rutinler görünümü** (Projeler | Rutinler | Inbox): gün dilimine göre bölümler (Sabah, Öğle, Akşam, Gece, Gün içinde, Pasif); kesin saat ≥05:00 sabah, ≥12:00 öğle, ≥17:00 akşam, ≥21:00 ve <05:00 gece bölümüne girir; bölüm içinde kesin saatliler saate göre, sonra kullanıcı sırası. Tür filtresi (Tümü/Tekil/Zincir/Kontrol/Spor). Tekil işte onay kutusu, zincir/spordaysa ▶ yürütücüyü açar, kontrol maddesinde **Yaptım** ve **Gerek yok** düğmeleri; ikisi de satırı aynı biçimde kapatır (üstü çizili, kapalı), yalnız saklanan sonuç farklıdır (X5); her kapatma Geri al'lıdır. (5) **Duraklatma**: tek rutin ya da tümü, ileriye sınırsız, geriye en fazla 7 gün; başlangıç/bitiş tarihleri + 1 gün/3 gün/1 hafta kısayolları; geriye dönük duraklatma kapsadığı günlerdeki `missed` sonuçlarını siler (günler nötrleşir); Rutinler görünümünde etkin duraklatmalar ve «Bitir» düğmesi görünür; duraklatma için Geri al çubuğu yok (Bitir ile sonlandırılır). (6) **Şablonlar**: 5 hazır Türkçe şablon kodda, metinleri ARB'de (`tpl*`); «Şablon olarak kaydet» rutini (adımlarıyla) ve projeyi (tipi + açık görevler) kullanıcı şablonu olarak saklar (Geri al'lı); rutin şablonları «Şablondan ekle» sayfasında, proje şablonları «Yeni proje» sayfasında «Şablondan başla» ile kullanılır; kullanıcı şablonu silinebilir (onaylı). (7) **Yürütücü**: adım adım ekran, geri sayım halkası (süre aşılınca `-0:05` gibi eksiye gider), sıradaki adım önizlemesi, adımın ilk fotoğrafı büyük; Tamam/Atla/Süre değiştir (yalnız o sefer)/Adım ekle (yalnız o sefer, sona eklenir); `advance_mode = auto` iken süre bitince sonraki adıma geçer; spor rutininde yalnız günün `weekday_mask`'ine uyan adımlar gelir; ekrandan çıkıp dönünce kalınan yerden devam eder; son adım kapanınca gün `done` yazılır. Spor setlerinin girişi ve dinlenme sayacı Faz 2'de (`workout_set_logs` ile) gelir. (8) **Tekrarlı proje işleri**: projeye bağlı `single` rutinler proje sayfasında «Tekrarlı işler» bölümünde (yoksa bölüm yok) ve proje menüsündeki «Tekrarlı iş ekle» ile eklenir. (9) **Ayarlar**: `routines.allowedMisses` (0–3, varsayılan 1) ve `routines.defaultAdvance` (elle | otomatik, varsayılan elle). (10) **Kit / araç**: `AppIcons.chevronUp`; adım sırası okla değiştirilir (sürükleme yok); `tool/patrol.ps1` derleme hatasında 0 dönmesin diye geçen test özeti arar; `tool/picker_fixtures.ps1` gerçek seçici testi için görsel yükler. İngilizce ARB iskeleti yeni anahtarlarla güncellendi.
- 2026-12-02 — **DNT-23** (1.5 raporu) — 1.5 koşullu onaylı; push, rutin Patrol akışı geçince. Patrol takılması teşhis edilir; şablon «Sil» çipi gerçek dokunuşla doğrulanır; duraklatma Geri al'lıdır.
- 2026-12-02 — **DNT-24** — Çalışma düzeni: komutlar birden çok alt fazı kapsar. Alt faz sonunda check.ps1 (+ ilgili Patrol) yeşilse RAPOR PROGRESS'e yazılır, commit + push, sonraki alt faza geçilir. Duraklar: görsel denetim adımları (1.7.9, 1.8.14), faz sonları, ENGEL/KISMEN, yeni izin ya da karar gerektiren konu. README'nin geliştirme süreci bölümü kaldırıldı. Katkıda bulunanlar sorunu GitHub önbelleğiydi; depo boş olarak yeniden oluşturuldu.
- 2026-12-02 — **C19 — Uygulayıcı önerisi, denetçi onayı bekliyor.** ✔ onaylı (DNT-25) (1.6) (1) **Şema v6:** `workout_set_logs` (`routine_id`, `step_id`, `date`, `set_index`, `reps`, `weight?`, `done_at`; DATA_MODEL §4). `routine_log_id` yerine `routine_id` + `date` kullanıldı: koşu sürerken günlük sonuç satırı henüz yoktur (C18 madde 3). Aynı (hareket, gün, set no) seti yeniden girmek satırı günceller; silme yumuşaktır. (2) **Yürütücü:** spor rutininde hareket adımı, süre sınırı yoksa halka yerine **Setler** bölümünü gösterir (süre varsa halka da durur). Set satırı: yapılmışsa ✓ + `tekrar × kg`; yapılmamışsa gri **Hedef** ve **Geçen sefer** (hareketin bugünden önceki son günü, aynı set numarası). Satıra dokununca tekrar/ağırlık sayfası; alanlar sırayla o setin kendi değeri, geçen seferki, hedef ile dolar; ağırlık boş = vücut ağırlığı; yapılmış set sayfadan silinebilir. Kayıt anında yazılır (yürütücüden çıkmak veri kaybettirmez). «Set ekle» planlanandan fazla set ekler; planlanandan fazla kayıtlı set varsa hepsi görünür. (3) **Dinlenme sayacı:** yeni bir set kaydedilince hareketin `rest_sec` süresi geri sayar (son ssette ve `rest_sec` boşken yok; kayıtlı seti düzeltmek dinlenme başlatmaz); bitince «Dinlenme bitti», «Dinlenmeyi atla»/«Kapat» ile kapanır. Dinlenme bildirimi/titreşimi zamanlayıcı fazında (1.8) gelir. (4) **Geçmiş:** hareket başına basit liste (gün başlığı, setler, en ağır ve toplam kg), yürütücüden ve hareket sayfasından açılır; grafik Faz 3. (5) **Haftalık program** (düzenleme sayfası, yalnız spor): her gün için o günün hareketleri (`weekday_mask`), boş gün «Dinlenme günü», bugün çerçeveli; günün «Hareket ekle» düğmesi yeni hareketi yalnız o güne atar. Hareket satırında süre yerine hedef özeti (`3 × 10 · 20 kg · 90 sn dinlenme`). (6) **Geri alınan duraklatma (DNT-23):** duraklatma için «Rutinler duraklatıldı» + Geri al çubuğu; Geri al duraklatmayı siler ve duraklatmanın yumuşak sildiği `missed` kayıtlarını geri getirir (kapsadığı günde sonradan yeni sonuç yazıldıysa o güne dokunulmaz). (7) **Sayfa (sheet) kök gezginde (DNT-23 teşhisi):** `showAppBottomSheet` `useRootNavigator: true` ile açılır. Sekme sayfalarından açılan sayfalar sekmenin kendi gezgininde kalıyor, kabuğun «+» düğmesi sayfanın üstünde durup sağ alttaki dokunuşları yakalıyordu (şablon sayfasındaki «Sil» çipi buydu). Alt sayfalar artık sekme çubuğunu da kaplar.
- 2026-12-02 — **C20 — Uygulayıcı önerisi, denetçi onayı bekliyor.** ✔ onaylı (DNT-26) (1.7) (1) **Bugün derleyici** (`lib/core/engines/today_builder/`, ENGINES §4): motor kendi girdi tiplerini taşır (`TodayTask/Project/Routine`), veri katmanı eşler; cihaz sınıfı `visible_on` biti (`deviceBit`) olarak verilir (telefon 1, tablet 2, masaüstü 4, web 8). Bölümler: gün dilimine göre rutinler (kesin saatliler önce, saate göre), kontroller, projeler, Inbox, tamamlananlar, Vakit kalırsa. **`planned_date ≤ bugün`** olan açık görev, projesinin bloğuna (sıralı projede aktif görevin yanına, soluk listeden çıkarak) ya da Inbox bölümüne girer; yani Dünden kalanlar ekranında çözülmemiş geçmiş plan da Bugün'de görünür. Serbest projede ayar (`today.showFirstOfFree`, varsayılan açık) ilk açık işi de getirir. Havuz (pool) işleri yalnız Vakit kalırsa'da. Kilitli gün + `continue_on_locked` motorda hazır (`lockedDays`, Faz 2.2'ye dek boş). (2) **Vakit kalırsa:** aday listesi = her havuz sırayla, kendi seçiminden başlayarak (`next`: ilk açık; `random`: hash(tarih, havuz id) tohumlu) dairesel dizilir; gösterilecek N öğe `(ofset + i) % aday` ile seçilir; «Başka göster» ofseti artırır ve **gün başına** `ui_state` (`today_pool_offset:<gün>`) içinde saklanır (gün değişince 0). Ayarlar: `today.ifTimeAllowsCount` (0–5, 1; 0 gizler), `today.ifTimeAllowsShow` (`always` | `afterPlan`), `today.showFirstOfFree`. Plan bitti (`planComplete`) = rutin, kontrol, proje görevi ve Inbox açık öğesi kalmadı; bitince bölüm «Bugünlük plan tamam — vaktin varsa:» başlığı ve vurgu çerçevesiyle gelir. (3) **Gün kapanışı** (`day_close`, ENGINES §11; şema v7 `day_plans`): Bugün açılırken ve gün değişince çalışır; dün ve öncesi için, en çok **14 gün** geriye, `closed_at` boş her gün işlenir; o gün vadesi olan ve logu olmayan rutine `missed` yazılır (devreden, `times_per_week`, pasif, duraklatılmış ve kilitli günler hariç); iki kez çalışmak aynı sonucu verir. Rutin olmayan kurulumda gün kapanmış sayılmaz (sonradan eklenen rutin yalnız kendi başlangıcından itibaren bakar). (4) **Dünden kalanlar:** `planned_date < bugün` açık görevler, en eski plan başta; Devret (planlanan gün = bugün, sayaç değişmez), Ertele (seçilen gün, `postpone_count++`), Bırak (planlanan gün boş), «Hepsini devret» (tek geri alma); hepsi Geri al'lı. Ekran, o gün ilk açılışta kendiliğinden açılır (gün başına bir kez, oturum belleği), kapatılırsa Bugün'de «Dünden kalanlar (N)» düğmesi kalır; liste boşalınca `carryover_resolved_at` yazılır. (5) **Satır davranışı:** görev satırı proje listesiyle aynı `TaskTile` (kaydırma, tamamlama önizlemesi, Geri al); uzun basma menüsü: Aç · Bugünden çıkar · Ertele · Sil; proje başlığına dokunma katlar (bellekte), uzun basma projeyi açar; sıralı projede soluk sıradakiler ve «+N daha». Gecikmiş işin süre metninin önüne «3 gün gecikti» yazılır (kit'te son tarih rozeti yok; kırmızı rozet kit değişikliği gerektirir, 2.x'e bırakıldı). ▶ 1.8'de bağlanır. Rutin ve kontrol satırları rutin listesindeki `RoutineRow`'dur (Yaptım / Gerek yok, seri rozeti). (6) **«Bugün'e ekle»:** proje sayfasında görev uzun basma menüsünde (`planned_date` = bugün, Geri al'lı). (7) **Cihaz görünürlüğü:** görevler `visible_on` ile süzülür; yeni **spor** rutini `visible_on = 3` (telefon + tablet) ile oluşur, masaüstünde gizlenir (`Routine.visibleOn` modele eklendi). (8) **Üst şerit:** mantıksal tarih (Salı, 1 Aralık), «Planlanan: X» (tahmini süresi olan açık görevler + rutin/kontrol süreleri; tam bütçe Faz 2.1), «Şimdi ne yapsam?» → `/suggest` yer tutucusu. (9) **Test altyapısı:** `ProjectsApp.launch` artık nötr bir ekranda (`/timer`) açılır ve veriyi orada tohumlar; Bugün canlı sorgulu gerçek ekran olduğundan eski «/today nötr yer» varsayımı bıraktı. Bugün (shell) ve hızlı ekleme golden'ları bilinçli güncellendi. (10) **Taslak karşılaştırması** (`docs/design/ref`): taslaktaki bütçe şeridi (Kullanılabilir · Rutinler · İşler · Boşta) Faz 2.1'e, çalışan zamanlayıcı kartı 1.8'e, «Bugün 3 / 10 sayfa» tempo satırı 2.3'e aittir; proje bölümü başlığı («Projeler») eklendi. (11) **Patrol teşhisi:** takılma animasyon değil, testin belirsiz anlamsal bulucusuydu (animasyonlu listede etiket hem liste öğesine hem onay düğmesine eşleşir); testte `.last` kullanıldı, üretim kodu ve settle politikası değişmedi.
- 2026-12-03 — **DNT-25** (Furkan) — Adım adım düzene dönüldü: her komut tek alt faz kapsar; push kuralı DNT-24'teki gibi (check.ps1 + ilgili Patrol yeşilse push, RAPOR, DUR). 1.6 ve C19 onaylı. Arayüzde sonsuz/tekrarlayan animasyon yok (çalışan zamanlayıcı hariç); vurgular tek seferlik olur ve azaltılmış hareket ayarına uyar.
- 2026-12-03 — **DNT-26** (Furkan) — **Uzun koşu.** (1) Ara kullanım sürümü yok: faz sonu elle kontrol listeleri ve release APK teslimi tek nihai listede toplanır (`docs/manual_checks/nihai.md`; faz-1 maddeleri taşındı); release derlemesi `check -Full` içinde doğrulanmaya devam eder. (2) Uzun koşu komutunda alt faz sonunda durulmaz: check.ps1 (+ ilgili Patrol) yeşilse PROGRESS'e RAPOR kaydı, «Şu an» güncellemesi, commit ve push; push ağ hatası verirse iş durmaz, push sonraki alt faz sonunda yeniden denenir. Yalnız ENGEL/KISMEN, onaylanmamış izin/karar gerekmesi ve Faz 6.0 (senkron yöntemi) durdurur; görsel denetim adımlarında durulmaz, görseller `docs/screenshots/<alt faz>/genel_*.png` olarak üretilip push edilir. (3) **Önceden onaylı izinler (1.8)**, izin beyaz listesindedir: `POST_NOTIFICATIONS` (zamanlayıcı/hatırlatma bildirimi), `USE_EXACT_ALARM` (süre dolma ve rutin hatırlatması tam saatinde; takvim/alarm uygulaması niteliği), `RECEIVE_BOOT_COMPLETED` (yeniden başlatmada zamanlanmış uyarıların yeniden kurulması), `VIBRATE` (süre doldu titreşimi), `WAKE_LOCK` (bildirim/alarm işleyicisi), `POST_PROMOTED_NOTIFICATIONS` (Android 16 Live Update), `ACCESS_NOTIFICATION_POLICY` (Rahatsız Etme seçeneği, varsayılan kapalı). Ön plan servisi ve `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` **onaylı değil**; gerekirse DUR. Samsung pil rehberi yalnız ilgili sistem ayar ekranını açar.
- 2026-12-03 — **C21 — Uygulayıcı önerisi, denetçi onayı bekliyor.** (1.8) (1) **Bildirim katmanı tamamen yerel Kotlin** (`TimerNotifications.kt`), `flutter_local_notifications` kullanılmadı: sürekli bildirim, Live Update, tam zamanlı alarmlar (süre doldu, çan, aşıma geçiş) ve Rahatsız Etme tek yerde; paket eklenmedi (DNT-9'daki sabitleme gereksiz kaldı). Dart yalnız `TimerNotificationSpec` üretir (metinler ARB'den); Kotlin son spec'i `SharedPreferences`'ta tutar, böylece alarmlar ve yeniden başlatma (`TimerBootReceiver`) Dart çalışmadan bildirimi aynen kurar; uygulama açılışında/ön plana dönüşte Dart tüm durumu DB'den yeniden kurar (H9). (2) **Eylemler** (Duraklat/Devam · Bitir · +5 dk) `TimerActionReceiver` → başsız motor → `timerActionMain` → DB (paylaşılan drift sunucusu) → güncel bildirim; ön plan servisi yok. (3) **Tek çalışan oturum:** DATA_MODEL «en çok 1 running/paused» ile ENGINES H2 «yeni başlatma öncekini duraklatır» çelişiyordu; en çok **1 running**, duraklatılmışlar açık kalır ve sürdürülebilir (sürdürmek çalışanı duraklatır). (4) **Aşım:** bildirim geri sayar, `endAt`'te alarm bildirimi kronometreyi ileri sayıma çevirip «süre aştı» yazar; Bugün/ekranda `+MM:SS`. (5) **Çan (H5):** çalışılan her N dakikada (varsayılan 10) sonraki 12 çan, duraklatınca iptal, devamda yeniden; 5 sn sonra kapanan hafif bildirim. Süre doldu: yüksek önemli kanal, ses/titreşim ayarı kanal seçimiyle (4 kanal), tam ekran değil. (6) **Pomodoro (H7):** oturum tüm turları planlar (`çalışma×tur + mola×(tur−1)`), ekran tur/faz/kalan gösterir; bildirim faz geçişlerinde çan çalar ve toplam süreyi sayar (fazı bildirimde ayrıca saymak başsız Dart gerektirirdi). (7) **Bitir akışı:** açık görevse «Görevi de tamamla / Açık kalsın»; tamamlanırsa ayar açıksa aynı projenin sıradaki açık görevi «Başlat?» ile önerilir; tempo sorusu kancası Faz 2.3'te. (8) **İzin akışı:** ilk zamanlayıcıda bildirim kapalıysa açıklamalı sayfa (bir kez); reddedilirse zamanlayıcı uygulama içinde çalışır, zamanlayıcı ekranında uyarı şeridi + sistem ayarları kısayolu. Rahatsız Etme açılırken erişim yoksa sistem erişim ekranı açılır; çalışan oturum yokken önceki filtre geri konur. (9) **Süre kayıtları (H8):** görev sayfasında toplam, liste, elle ekleme (süre çipi, bitiş = şimdi), süre değiştirme/silme (`manual`, silme yumuşak). Başlangıç/bitiş saat seçicisi 2.x'e. (10) **Bağlama:** görev ▶ (proje, Bugün), tek işli rutin ▶; zincir/spor rutin yürütücüsünde «Bildirimde de say» adım zamanlayıcısı. Yürütücünün kendi sayacı değişmedi. (11) **Test altyapısı:** çalışan zamanlayıcı saniyede bir yenilendiğinden bu ekranlarda `pumpAndSettle` kullanılmaz (DNT-25 çalışan-zamanlayıcı istisnası); canlı sorgu açıkken `runAsync` içinde DB yazımı kilitlenir (harness notu), yazımlar sınama bölgesinden yapılır; görüntü testlerinde `timerNowProvider` tek değer verir.
- 2026-12-03 — **C22 — Uygulayıcı önerisi, denetçi onayı bekliyor.** (1.9) (1) **Çöp kutusu:** bir proje/rutin kendi çocuklarını temsil eder (projeyle aynı anda silinen görevler, silinen görevin ekleri/alt adımları ayrı satır olmaz); daha önce ayrı silinmiş görevler ayrı listelenir ve proje çöpteyken geri yüklenirse Inbox'a gelir. Kalıcı silme sert siler (görev: alt adım, etiket bağı, ek + dosya, süre kaydı; rutin: adım, kayıt, spor seti, duraklatma, süre kaydı). Retention `tasks.trashDays` (varsayılan 30, 1–365); temizlik uygulama açılışında ve ön plana dönüşte, testlerde kapalı (`maintenanceEnabled`). (2) **Arama:** motor `lib/core/engines/search`; eşleşme `lowerTr` ile (İ→i, I→ı); tüm kelimeler başlık/not/üst ad içinde geçmeli; sıralama: başlık önek > başlık içerir > başlıkta tüm kelimeler > gövde. Filtre varsa yalnız görevler döner. Etiket araması 2.x. Erişim: Ayarlar → Araçlar listesi ve Bugün başlığındaki simge (DESIGN'daki Projeler sekmesi arama çubuğu ayrıca eklenmedi). (3) **Geçmiş:** biten görevler (`done_at`, mantıksal güne göre) ve `done` rutin sonuçları; «not_needed» geçmişe girmez.

