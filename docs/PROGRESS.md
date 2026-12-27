# task_flow — İlerleme (PROGRESS)

> Uygulayıcı her alt faz sonunda günceller. En yeni rapor en üstte.

## Şu an
- **Faz:** 4 — Görünüm, widget, tablet (bitti)
- **Alt faz:** 4.8 DNT-34 bitti ve onaylandı; DNT-35 onaylandı; DNT-36 (kalan düzeltmeler, 1.1.2 APK) bitti, denetçi onayı bekleniyor
- **Sıradaki adım:** 6.0 (onaydan sonra; DNT-27'ye göre Faz 6, Faz 5'ten önce)
- **Genel ilerleme:** `dart run tool/progress.dart`
- **Son güncelleme:** 2026-12-27

### 1.7 Patrol teşhisi (2026-12-03)
- Belirti: `today_test` «Gerek yok»tan sonra zaman aşımı. Ölçüm (logcat, `logs/diag-logcat.log`): `transientCallbackCount=0`, `hasScheduledFrame=false`; sonsuz/tekrarlayan animasyon yok. Kök neden: testin görev dokunuşu `find.bySemanticsLabel(taskName)` animasyonlu listede iki widget'a (liste öğesi + onay düğmesi) eşleşti; `tap()` istisna fırlattı, düzeltilince de ilk dokunuş satır ortasına gitti ve `isDone` iddiası düştü. Bu Patrol düzeninde başarısız her `expect`/istisna `flutter_test` işleyici hatasına dönüp koşuyu zaman aşımı gibi gösteriyor. Düzeltme: `.last` (onay düğmesi). Üretim kodu değişmedi.

## İzlenecek riskler
- KGP uygulayan paketler (patrol, home_widget, flutter_image_compress_common): sürüm yükseltmelerinde izlenir (DNT-10).
- `material_ui` ↔ üçüncü taraf temaları: `package:flutter/material` kullanan paketler temamızı göremez; fl_chart'ta renkler her zaman tema token'larından açıkça verilir.
- UiAutomator'ün kronometre sırasında dokunamaması: PendingIntent + adb betiğiyle doğrulanıyor.

## Faz 5 öncesi toplu kurulum
- Android SDK Platform 37 (isteğe bağlı, FLN 23 için)
- VS Build Tools "C++ ATL for latest v143 build tools (x86 & x64)"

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
| archive | 4.7.1 | Yedek ve CSV zip'i yazmak/okumak (Dart'ta yerleşik zip yok); alternatif: elle zip yazıcı (hata riskli) | Hayır (saf Dart) | 1.11.1 |
| freezed / freezed_annotation | 4.0.3 / 3.1.0 | Değişmez modeller (K R7) | Hayır | 0.1.2 |
| json_serializable / json_annotation | 6.15.2 / 4.12.0 | JSON alanları (tekrar kuralı, ayarlar, yedek) | Hayır | 0.1.2 |
| ~~uuid~~ | — | DNT-12: kaldırıldı; UUID v7 kendi üretecimizle (`lib/core/ids`) | — | 0.1.2 → kaldırıldı 0.4 |
| intl / flutter_localizations | 0.20.3 / SDK | Türkçe tarih/sayı biçimi, ARB (K R10) | Hayır | 0.1.2 |
| path_provider / path | 2.1.6 / 1.9.1 | DB, ekler, günlük ve yedek klasörleri | Hayır | 0.1.2 |
| build_runner | 2.17.1 | Kod üretimi | Hayır (yalnız geliştirme) | 0.1.2 |
| mocktail | 1.0.5 | Testlerde sahte nesneler | Hayır (yalnız test) | 0.1.2 |
| very_good_analysis | 11.0.0 | Lint (K S6). `public_member_api_docs` kapalı: uygulama, yayımlanan paket değil | Hayır (yalnız geliştirme) | 0.1.2 |
| patrol (dev) | 4.12.0 | Uçtan uca testler: izin pencereleri, bildirim paneli, arka plan (çalışma yönergesi §5). CLI 4.10.0 ile uyumlu. Not: KGP uyguluyor (Flutter Built-in Kotlin uyarısı). Alternatif: yalnız `integration_test` — native pencereleri süremez. Bakım: aktif (LeanCode, aylık sürüm). | Hayır (yalnız test) | 0.2.1 |
| image_picker | 1.2.4 | Kamera ve galeriden fotoğraf (X7, DESIGN §1.3). Sistem seçicisi; izin gerektirmez. Alternatif: kendi platform kanalımız (bakım yükü, test edilemez). Bakım: Flutter ekibi (flutter/packages). | Hayır | 1.3.2 |
| file_picker | 13.4.1 | Sistem dosya seçicisi, çoklu seçim (X7). Alternatif: kendi SAF kanalımız. Bakım: aktif (miguelpruivo). Windows/Linux/macOS eklentileri (windows_file_picker vb.) geçişli gelir, Faz 5'te işe yarar. | Hayır | 1.3.2 |
| flutter_image_compress | 2.5.1 | Fotoğrafı eklerken küçültme (X7: uzun kenar 1920, kalite 85, ayardan kapanır). Android'in kendi kodlayıcıları. Alternatif: `image` (saf Dart, çok yavaş, büyük fotoğrafta bellek) ve image_picker'ın kendi `maxWidth` seçeneği (yalnız kameradan/galeriden, dosya seçiciden gelen resmi küçültmez). KGP uyguluyor, DNT-10 izleme listesinde. | Hayır | 1.3.2 |
| crypto | 3.0.8 | Ek dosyasının sha256'sı (DATA_MODEL §3, ileride eşitleme). Dart ekibinin saf Dart paketi; zaten geçişli bağımlılıktı, doğrudan bağımlılığa çıkarıldı. | Hayır | 1.3.1 |
| url_launcher | 6.3.3 | Not/Bağlantı alanındaki adresi tarayıcıda açmak (DNT-20). `INTERNET` izni gerektirmez: açma işini tarayıcı uygulaması yapar; release izin denetimi (check.ps1 ağ yalıtımı + birleşik manifest) yeşil kaldı. Alternatif: kendi intent kanalımız. Bakım: Flutter ekibi. | Hayır (tarayıcıyı dış uygulama açar) | 1.3.3 |
| open_filex | 5.0.0 | Eki başka uygulamada açmak (1.3.3 "harici uygulamada açma"). Android 7+ `file://` yasak olduğundan FileProvider gerekir; paket kendi `FileProvider`'ını manifeste ekler. Alternatifler: url_launcher (yerel dosya URI'sini Android 7+ açamaz), kendi Kotlin köprümüz + FileProvider (bakım yükü, emülatör dışı sınanamaz). Bakım: orta (tek geliştirici; yedek plan kendi köprü). DNT-20 yalnız url_launcher'a izin verdi; open_filex **uygulayıcı önerisi**, denetçi onayı bekliyor (C16). | Hayır | 1.3.3 |

**Kaldırılan:** `flutter_lints` (yerine very_good_analysis), `cupertino_icons` (kullanılmıyor).

## Rapor geçmişi

### 2026-12-27 — DNT-36 Kalan düzeltmeler ve telefon APK'sı — TAMAM
**Widget:** süre satırı rengini «geciken iş var» durumundan da alıyordu; artık yalnız iş güne sığmayınca kırmızı. Önce başarısız Patrol testi (`summaryRed`), sonra düzeltme.
**Adımlı rutin ve spor:** görünen üç düğme Tamam, Duraklat/Devam, Atla; kalanı ⋯ menüsünde. **Sayaç:** aşım 5 temada uyarı renginde, kartta da; sayı bir kez. **Bekleyen proje:** «Bugünkü N iş gizlendi · Geri al», formda not. Testler `test/dnt36/`.
**Durability (önceki koşudaki belirsiz düşüş):** temiz açılmış emülatörde art arda 3 koşu, 3'ü de geçti (388, 428, 404 sn; her birinde 2/2 test). Düşüş yeniden üretilemedi. Eski günlükte test hiçbir iddia hatası bildirmeden sonlanmış; o sıradaki logcat yok, bu yüzden kesin neden **bilinmiyor**. Uygulamada bir hata bulunmadı.
**Son tur** (release yapı, emülatör; boş veri, sonra eski yedekten dolu veri): ekle, düzenle, başlat, duraklat, baştan, bırak, bitir, atla, kalanları atla, geri al, adımlı rutin, spor, proje, geri yükleme, widget, bildirim. Bulunup düzeltilenler, her biri testli:
- Projesiz işin bildiriminde «Serbest çalışma», kartında «Çalışıyor · Zamanlayıcı» yazıyordu; artık yalnız durum.
- Rutin ekranında +5 dk görünen adımı uzatmıyordu; adım aşımı «-0:16» yazıyordu, sayaç gibi «+0:16 · süre aştı» oldu.
- Projede iş ekleyince klavye kapanıyor, ikinci işin yazısı boşa gidiyordu.
- Yedekleme sayfası uygulamanın iç klasör yolunu gösteriyor, zaten oradayken «Varsayılan klasöre dön» sunuyordu.
- Zaman çizelgesi, tahmini dolmuş işe «süresi yok» diyordu; artık «süresi doldu».
**Görüntüler** `docs/screenshots/dnt36/` (28 dosya, açık + koyu), hepsine bakıldı.
**Sürüm** 1.1.2 (kod 4). `tool/device_checks.py upgrade --old 1.0.0` ve `--old 1.1.1`: 23 tablonun satırları aynı, bugünkü duraklatılmış sayaç dahil. 1.0.0'dan kalma, önceki günlerde açık unutulmuş sayaçlar güncellemede kapanır; süreleri değişmez (DNT-34 B).
**Patrol koşusu:** 15 dosyanın hepsi son uygulama koduyla geçti, tek turda değil: ilk turda 13'ü geçti, `routines` düştü, `widgets` başlayamadan bilgisayarda bellek azaldığı için koşu durduruldu (aynı anda başka bir projenin emülatörü ve testleri çalışıyordu); ikisi sonra tek tek koşuldu. `routines`: ▶ önce sayacı veritabanına yazar, sonra sayfayı açar; o arada çizim olmadığından `pumpAndSettle` erken dönüyordu (ölçüm: sayfa 540 ms sonra geliyor). Test artık sayfanın gelişini bekliyor, üst üste 2 koşuda geçti; uygulama kodu değişmedi.
**Cihaz denetimi** (`device_checks.py outside`): uygulama ölüyken bildirimden Duraklat, Devam, Bitir 0,4–0,6 sn; adımlı rutin yeniden başlatmadan sonra doğru sürede. İlk koşuda düğme kontrolleri düştü: bildirimden «Serbest çalışma» satırı kalkınca düğmeler yukarı kaymıştı, betiğin sabit koordinatı ıskalıyordu; yerler ölçülüp düzeltildi.
**APK:** `..\task_flow-1.1.2.apk` (depo dışında, 72 MB); kopyada sürüm 1.1.2 (4) ve v2 imza (CN=task_flow, RSA 4096) doğrulandı, `INTERNET` izni yok.
**Açık gözlemler (değiştirilmedi):** +5 dk işin tahminini değiştirmez, bu yüzden Bugün'deki «Kalan» sayaçtan az görünebilir (ENGINES §5). Adım satırına yazılan «5 dk» okunmaz, adın parçası olur (IDEAS).
**Testler:** birim 1081 · widget 1161 · golden 277 · patrol 15/15 dosya; `check -Full` yeşil; analyze 0; motor kapsamı 1438/1438.

### 2026-12-27 — DNT-35 DNT-34 sonrası son düzeltme — TAMAM
**Hata:** `buildToday` gecikenleri projenin durumuna bakmadan topluyordu. Önce başarısız test: beklemede, bir gün, arşiv ve silinmiş proje × altı yüzey (Bugün, widget ve durum simgesi, öneri, bildirim planı, takvim, istatistik) = 24 test, ayrıca bilinmeyen projeli motor testi; eski kodda hepsi düştü. Aynı eksik öneride (motorun kendisinde değil, Bugün'den aldığı listede), bildirim planında, takvimde ve istatistikte de **vardı**; ortak `activeTasks` süzgeciyle düzeltildi. Aynı süzgeç dünden kalanlar ve haftalık değerlendirmede de eksikti (C46). `test/dnt35/held_projects_test.dart`.
**Süre:** adımların toplamı kullanılıyorsa «Adımlardan (N dk)» çipi seçili; elle seçilen süre önceliğini korur.
**Görüntüler** `docs/screenshots/dnt35/` (36 dosya, açık + koyu, release yapı, gerçek emülatör), hepsine bakıldı. Bulunup düzeltilenler: seri rozeti Bugün'de uzun adı sıkıştırıyordu; tempo satırı adın altına hizalı değildi; sayaç kartında durum ve ad kesiliyordu; adımlı rutinin başlığı ve düzenlemedeki ad tek satırda kesiliyordu; öncelik ve enerji başlığı iki kez yazıyordu; «Bugün» widget'ında uzun adlar kesiliyordu; açık alt sayfa tema koyuya dönünce beyaz kalıyordu (önce başarısız testle). `test/dnt35/long_names_test.dart`.
**Sıra:** `tool/progress.dart` ve ROADMAP artık DNT-27 sırasını izler (sıradaki 6.0, 5.1 değil).
**Sürüm** 1.1.1 (kod 3), kalıcı anahtarla imzalı. `tool/device_checks.py upgrade`: 1.1.0 üzerine kurulumda bütün tabloların satırları aynı, duraklatılmış sayaç dahil.
**Testler:** birim 1074 · widget 1125 · golden 277 · patrol 15/15 dosya; `check -Full` yeşil; analyze 0; motor kapsamı 1438/1438.
**Patrol koşusu:** ilk turda 12/15 geçti; düşen üç dosya incelenip aynı uygulama koduyla yeniden koşuldu, hepsi geçti. (1) `attachments`: 11 saattir açık emülatörde Android'in bekçisi `system_server`'ı öldürdü (logcat: pencere yöneticisi 73 sn kilitli). (2) `durability`: çöküşten hemen sonra, aynı emülatörü başka bir proje de kullanırken koştu; test bir sonuç bildirmeden sonlandı, tam nedeni kayıtta yok; emülatör boşken geçti. (3) `system_picker`: belge seçici en son kalınan klasörde (İndirilenler) açılıyordu, test dosyası yalnız Resimler'deydi; `tool/picker_fixtures.ps1` artık ikisine de koyuyor.
**Açık gözlemler (değiştirilmedi):** Sade temada sayaç halkası aşımda belirgin renk değiştirmiyor (DESIGN §3.5 «renk değişir» der; «+11:50 · süre aştı» yazısı var). Beklemedeki projenin bugüne alınmış işi hiçbir listede görünmez (eskiden de böyle).

### 2026-12-25 — DNT-34 Sadeleştirme ve dinamik onarımı (4.8.A–G) — TAMAM
**A** `docs/DINAMIK_DENETIM.md`: 240 hücre + 21 olay/ek hata; emirdeki teşhislerin hepsi doğrulandı (eski kodda 11/11 başarısız test). **B** Tek servis (`WorkService`): Bitir/Bırak/Baştan + Geri al, kapanan işin oturumu aynı işlemde kapanır, adımlı rutinde tek oturum, gün kapanışı ve açılış temizliği. **C** Bütçe motoru baştan: kalan = tahmin − çalışılan, bitiş saati, tek gün sonu; tüm ekranlar, bildirim ve widget aynı sonuçtan. **D** «Bugün atla», «Kalanları atla». **E** Tek ekleme/düzenleme sayfası. **F** Dört sekme, sade Bugün ve Ayarlar, 3 widget (anında tepki, geri dönüş, uygulama kapalıyken doğru saat). **G** aşağıda.
**G sonuçları.** Tablo testleri 240 + 21. Patrol: bütün dosyalar, tam gün dahil. Cihaz betiği (`tool/device_checks.py`): 1.0.0 üzerine 1.1.0 kurulumu (her tablonun satırları aynı), eski yedek, uygulama ölüyken bildirimden Duraklat/Devam/Bitir (0,3–0,4 sn), adımlı rutin ve sayaç yeniden başlatmadan sonra doğru, 33/33 alarm. Elle (adb ile): uygulama ölüyken widget'tan başlat/bitir/işaretle ve 04:00'te gün dönümü. Görüntüler `docs/screenshots/dnt34/` (açık + koyu), tek tek bakıldı.
**G'de bulunup düzeltilen hatalar:** iş ileri güne alınınca sayaç açık kalıyordu; ayar araması örnek veri satırını bulmuyordu; uygulama ölüyken gelen bağlantı kayboluyor, Bugün açılıyordu; eski yedekteki bayat sayaçlar yüklemeden sonra çalışır görünüyordu; widget önizlemesinde yinelenen kimlik release lint'ini düşürüyordu.
**Test tarafı:** bildirim paneli kontrolü sakin emülatörde üç kez düştü, betik onarılınca dördüncü ve beşinci koşuda geçti. Nedenler uygulama dışıydı: betikteki `\b` kontrol karakterine dönmüştü, emülatörde Rahatsız Etme açıktı, `uiautomator` geri sayım sürerken paneli okuyamıyor (düğmeler artık `dumpsys notification`'dan okunup gerçek dokunuşla basılıyor), açık kalan panel uygulamayı örtüyordu. `widget_snapshot_test` son kontrolde iki testte düştü: yardımcı `settle()` sabit 120 ms bekliyordu, yüklü bilgisayarda sorgulara sıra gelmiyordu (işlemci yükü altında eski yardımcı 6/6 düştü, yenisi 6/6 geçti).
**Bilinen davranış:** ekleme sayfası açıkken gelen sekme bağlantısı sayfayı kapatmaz (yazılan kaybolmasın diye dokunulmadı); gün dönümünde çalışan sayaç sürer, duraklatılmış olan kapanır. Son düzeltmelerden sonra Patrol'un tamamı değil, ilgili dosyaları yeniden koşuldu (app_smoke, widgets, durability, full_day, system_picker).
**Doğrulanamayan:** Samsung ana ekranı ve gerçek telefonda canlı bildirim; widget'ın süreç ölüyken ilk tepki süresi release'te ölçülmedi (debug'da ~0,5–1 sn).

### 2026-12-09 — DNT-33 Uygulama simgesi + dayanıklılık testi (+ kapsam değişikliği) — TAMAM
Simge: çember + geometrik tik (parametrik `tool/icon_gen.py`; #D9B44A/siyah kontrast 10,58:1), uyarlanabilir + monochrome + yuvarlak + eski mipmap, siyah açılış ekranı; «Durum simgesi» widget'ı (sarı/yalnız tik/kırmızı #C85A4B, 5,02:1; durum `day_status` motorunda; uygulama kapalıyken gün sonunda başsız yenileme) — C38, C39. Görüntüler `docs/design/icon/`, `docs/screenshots/dnt33/`.
Hızlı testler 20 tur rastgele sıra (1967 test/tur, her tur farklı tohum): 0 başarısız. Yeni kalıcı testler: veri dokunulmazlığı (widget + Patrol), yedek döngüsü + gerçek şema 8 yedeği + bozuk dosyalar, `tool/device_checks.py` (güncelleme `install -r`, `am kill`, son uygulamalardan kaydırma, yeniden başlatmada 34/34 alarm), durum widget'ı (motor, anlık görüntü, başsız yenileme, Patrol piksel testi), kapatma (13 sayfa).
Bulunup düzeltilen uygulama hataları (önce başarısız testle): (1) tablo verisi bozuk yedek ham istisna atıyor, mesaj yoktu; (2) eşzamanlı puan uzlaştırmaları aynı satırı iki kez yazıyor, bakiye iki kat; (3) yarım yüklenmiş girdilerle uzlaştırma her açılışta/geri yüklemede tüm puan satırlarını geri alıp bugünün tarihiyle yeniden yazıyordu; (4) bağlantıyla (bildirim/widget/kutucuk) açılan sayfada «Kapat» hiçbir şey yapmıyor, `GoError` (monkey 4404); (5) belgelerde ters bölülü yollar kontrol karakterine dönmüştü.
Kararsız/ortam bulguları, kök nedenleriyle: Patrol izin diyaloğu dokunuşunu Android düşürüyordu (yanıt doğrulanıp yineleniyor); `today_test` 300 ms önizleme zamanlayıcısını beklemiyordu; Patrol CLI açılışta pub.dev'e erişemeyince çöküyor (DNS kesintisi; `patrol.ps1` 30 dk bekliyor); 7,5 saatlik emülatörde system_server watchdog çöküşü (test geçmişti); monkey 2202 ANR + 5505 Impeller/OpenGLES raster çökmesi aynı uzun ömürlü süreçte, sistem grafik donmasından sonra — temiz kurulumdan yeniden üretilmedi.
Patrol: 3 tam tur (tur başı ~36 dk; kullanıcı kararıyla 10 yerine 3). Monkey: son yapıda 5 tohumun tam koşusu bulgusuz. `check -Full` yeşil (2013 test); release APK v2 imzalı, CN=task_flow, RSA 4096.

### 2026-12-08 — DNT-31 Görsel cila (+ DNT-32 Patrol koşum kuralı) — TAMAM
Güvenli alan (tüm rotalar, 4 yerleşim, otomatik test); 5 temada ekran cilası (`DESIGN §6.1`); yoğunluk/köşe/liste/hafta başı/saat biçimi (C36); mantıksal gün tutarsızlıkları önce başarısız testle, sonra düzeltme (C37). Emülatörde görülen Akış hap biçimli blok hatası düzeltildi. Görüntüler: `docs/screenshots/dnt31/` (35).
Patrol 3,5 saat takıldı. Neden (uygulama değil, test): `tiles_test` Hızlı Ayarlar panelini açık bırakıyordu, sonraki testin izin penceresi altında kaldı ve yanıt süresiz beklendi; ayrıca `bootstrapApp`'in hata kancaları geri alınmadığından başarısız test askıda kalıyordu (1.7 notundaki belirti); `tool/patrol.ps1` de başarısız koşuda 0 dönebiliyordu. Üçü düzeltildi, geçici bozuk testle doğrulandı.
Testler: birim 920 · widget 811 · golden 236 · patrol 16/16 (13 dosya tek tek, 88–159 sn, toplam 23 dk); `-Full` yeşil; analyze 0

### 2026-12-08 — DNT-30 Tek cihaz son düzeltmeleri — TAMAM
Kalıcı release anahtarı (depo dışı, RSA 4096; apksigner: v2, CN=task_flow); bildirim izni (tanıtım, Ayarlar satırı, Bugün şeridi; Patrol 1/1); yazı tipi seçimi (K6). Teşhis edilip düzeltildi: örnek veriler 00:00–04:00 arasında rutinleri takvim gününe yazıyordu (`onboarding` Patrol'ü bu yüzden takılıyordu). Görüntüler: `docs/screenshots/dnt30/`. Karar C35.
Debug turu (6 ekran, Sade açık + Gece koyu): Flutter hatası **yok** (taşma, istisna, kırmızı kutu yok). Gözle görülen, **düzeltilmeyen** sorunlar: (1) Bugün başlığı durum çubuğunun altında kalıyor; (2) Sade'de üç satırlı rutin satırları ayraçlara yapışık; (3) Gece'de Projeler satır bilgisi «…» ile kesiliyor; (4) Bugün izin şeridi tam genişlikte değil.

### 2026-12-05 — 4.4–4.7 Widget, tablet, paylaş, erişilebilirlik + Faz 4 sonu — TAMAM
Ana ekran widget'ları paketsiz (6 sağlayıcı, anlık görüntü kanalı, ✓ ile arka planda tamamlama, canlı zamanlayıcı; Patrol 1/1); tablet iki panelli Projeler + tablet golden'ları; Android paylaşım hedefi (metin/bağlantı/görsel → Inbox görevi + ek); erişilebilirlik: dokunma alanı tabanı 48 dp, 9 ekranda etiket/boyut/2.0× taşma otomatik testleri, 2.0× golden'lar, Bugün üst şeridi büyük yazıda kendi içinde kayar, sekme çubuğu etiketleri 1.3× ile sınırlı. Kararlar C33–C34. Faz 4 sonu: tam golden seti, `check -Full`, `docs/manual_checks/nihai.md` (madde 1–26).

### 2026-12-04 — 4.1–4.3 Tema cilası, galeri, ayarlar — TAMAM
AMOLED siyah, Akış'ta Bugün varsayılan zaman çizelgesi, azaltılmış hareket uyumu; Tema galerisi (`/themes`) ve `tool/export_screenshots.ps1` (129 görüntü `docs/screenshots/themes/`); ayarlarda «hepsini varsayılana dön» + JSON dışa/içe aktarma; kayıt defteri tamlık testi. Dinamik renk ve §5'teki bazı görünüm ayarları yapılmadı (C32, IDEAS). Tema seçimi için görüntüler `docs/screenshots/themes/` altında; Furkan'ın seçimi denetçi tarafından K §7'ye işlenecek.

### 2026-12-04 — 3.6 Hızlı ayarlar kutucukları + Faz 3 sonu — TAMAM
Kotlin `SuggestTileService` ve `TimerTileService` (manifestte iki hizmet, yeni izin yok); zamanlayıcı bildirimi değişince kutucuk yenilenir; zamanlayıcı kutucuğu duraklat/sürdürür, çalışmıyorsa öneri ekranını açar. Patrol 1/1 (kutucuklar kabukta, uygulama sağ kalıyor; kutucuğa dokunmak süreci yeniden başlatıp enstrümanlı koşuyu bitirdiği için bağlantı derin bağlantı testiyle kapsanıyor). Faz 3 manuel kontrol maddeleri 18–21 nihai.md'de. Karar C31.

### 2026-12-04 — 3.5 Oyunlaştırma ve kutlamalar — TAMAM
Motor `gamification` (%100; puan, seviye, rozet, defter uzlaştırma); şema v14 (`points_ledger`, `rewards`, `badges`); uzlaştırma servisi (geri alma dahil); düzey ayarı (Kapalı/Hafif/Orta/Ağır); Başarılar ekranı (rozetler, seviye + XP çubuğu, puan + ödül dükkânı); konfeti (paketsiz) proje bitince, ayarla kapanır. Testler: motor 9, depo 3, widget 9, 2 golden. Karar C30.

### 2026-12-04 — 3.3–3.4 İstatistik — TAMAM
Motor `stats` (%100); İstatistik sekmesi: aralık + proje filtresi; Genel, Projeler (süre + tempo çizgisi), Zaman (doğruluk, saat ısı haritası, en çok ertelenen), Rutinler (oran, seri, kontrol sıklığı), Spor (egzersiz başına en ağır ağırlık), Hafta (iki hafta), CSV dışa aktarma. Paket eklenmedi (kendi grafikleri). Testler: motor 14, widget 10, golden 10. Karar C29.

### 2026-12-04 — 3.1–3.2 Şimdi ne yapsam? + boşta dürtmesi — TAMAM
Motor `suggest` (%100; filtreler, ağırlıklar, nedenler, bölme önerisi, havuz); şema v13 (`suggestion_snoozes`, `weekly_reviews`); `/suggest` ekranı (süre → enerji → kart; Başla / Başka öner / Bugün değil; alt adımlara böl); boşta dürtmesi plan motorunda (ayar kapalı varsayılan). Testler: motor 15 + 4, widget 9, migration 12→13, 6 golden. Karar C28.

### 2026-12-04 — Faz 2 sonu — TAMAM
`check.ps1 -Full` yeşil (release manifest, release APK, ağ yalıtımı). Golden: Takvim, Zaman çizelgesi, Günü planla, Haftalık için 5 tema × açık/koyu (+ Takvim tablet). Patrol: 2.6.9 (2/2). Manuel kontrol maddeleri 13–17 `docs/manual_checks/nihai.md`'ye eklendi. 2.3–2.7 kararları C23–C27.

### 2026-12-04 — 2.7 Haftalık değerlendirme — TAMAM
Motor `core/engines/weekly` (%100); `/weekly` ekranı (görev/odak/rutin özeti, günlük odak çubukları, gelecek bitişler, haftanın notu, «Haftayı planla»); Takvim başlığında giriş çipi; pazar 20:00 bildirimi 2.6'daki planla geliyor. Testler: 3 motor, 5 widget, 4 golden (haftalık + Günü planla, Sade açık/koyu). Karar C27.

### 2026-12-04 — 2.6 Planlama akışı ve bildirimler — TAMAM
Motor `notification_plan` (%100: akşam/sabah/özet/haftalık/hatırlatıcı/son tarih/rutin, sessiz saat, fark); `PlanSync` + Kotlin `PlanNotifications` (tam zamanlı alarm, yeniden başlatmada kurulum; manifestte yeni `PlanAlarmReceiver`, yeni izin yok); Günü planla (`/plan`, `planned_at`); 15 bildirim ayarı (Bildirimler grubu). Patrol 2/2 (`integration_test/plan_test.dart`: bildirime dokununca planlama ekranı; akşam onaylanınca sabah bildirimi kaldırılıyor). Karar C26. Not: bildirim izni ilk zamanlayıcıda isteniyor (açık risk).

### 2026-12-04 — 2.5 Zaman çizelgesi — TAMAM
Motor `core/engines/timeline` (kesin saatli bloklar + «şimdi»den akış + bitiş saati, %100); Bugün'de Liste | Zaman çizelgesi anahtarı (`ui_state.today_view` ile hatırlanır), blok dokununca görev; tablette liste yanında. Testler: 9 motor, 6 widget, 3 golden. Karar C25.

### 2026-12-04 — 2.4 Takvim — TAMAM
Takvim sekmesi: ay + hafta görünümü, hücrede bitiş noktaları/bayrak/hatırlatma halkası/kilit deseni/doluluk çubuğu; seçili gün paneli (bitiş + kalan gün + günlük kota, planlanan, rutin, hatırlatma); panelden görev planlama, hatırlatma ekleme, günü kilitleme (uzun basma); tablette yan yana. Şema v12 `reminders` (C24). Motor `core/engines/calendar` (%100). Testler: migration 11→12, depo, 13 widget, 4 golden (Sade açık/koyu, Akış açık, Sade tablet).

### 2026-12-04 — 2.3 eki: görev düzeyi tempo (DNT-29) — TAMAM
Görevde «Alan ekle > Hedef» (birim + miktar); şema v11 `tasks.target_start` (hedefin girildiği gün = başlangıç, bitiş = görev son tarihi); `taskPace` motoru aynı `computePace`; son tarih yoksa yalnız «0/12 soru». Bugün'de görev altında «Bugün: 3 soru (0/3)» + aynı rozetler; zamanlayıcı bitince «Kaç [birim]?» görev hedefine de yazar (görev, sonra proje). Testler: migration 10→11, 4 widget testi; motor değişmedi (%100).

### 2026-12-03 — 2.3 Tempo hedefleri — TAMAM
=== RAPOR: 2.3 === Durum: TAMAM · %57,9 (146/252)
Yapılanlar: tempo motoru (%100; kota, kilitli gün, durum, süre öğrenme) · şema v10 `progress_logs` + depo · proje sayfasında İlerleme ekle, zamanlayıcı bitince «Kaç [birim]?» · Bugün'de «Bugün: 3 sayfa (0/3)» + durum · öğrenilmiş süre bütçeye giriyor.
Testler: check.ps1 yeşil; patrol yok. Açık: görev düzeyinde hedef yapılmadı (DECISIONS C23).
Sıradaki: 2.4 Takvim sekmesi
=== RAPOR SONU ===

### 2026-12-03 — 2.2 Kilitli günler — TAMAM
=== RAPOR: 2.2 === Durum: TAMAM · %55,6 (140/252)
Yapılanlar: şema v9 `locked_days` + migration testi · `locked_days` motoru (%100; yalnız tam aralık rutini durdurur, kısmi gün süreyi azaltır, geriye ≤7 gün, bitiş kilitli mi) · depo · bağlantılar: Bugün, rutin listesi/seri, gün kapanışı (missed yazılmaz), bütçe (tam kilit 0, kısmi azaltır) · Ayarlar → Kilitli günler (liste, tam/kısmi aralık ekle, kaldır) · proje sayfasında kilitli bitiş uyarısı · 2.2.3 zaten 1.5'te (rutin formu).
Testler: widget/birim yeşil (check.ps1), golden seti yeniden üretildi; patrol yok. Not: kilit notu alanı arayüzde yok (şemada var); takvimden uzun basma 2.4'te.
Sıradaki: 2.3 Tempo hedefleri
=== RAPOR SONU ===

### 2026-12-03 — 2.1 Günlük süre bütçesi — TAMAM
=== RAPOR: 2.1 === Durum: TAMAM · %53,6 (135/252)
Yapılanlar: `budget` motoru (A/R/J/W/U, uyanık aralığı, kilit parametreleri; %100) · 7 günlük kullanılabilir süre + uyanık modu ayarları · `setAvailableOverride` («bugün sadece X») · Bugün'de bütçe şeridi (tema kiti `BudgetMeter`, kalan zaman/iş, kırmızı aşırı planlama/yetişmeyebilir uyarısı) + `/budget` ayrıntı sayfası; U = oturum süreleri + oturumsuz kapanan öğelerin tahmini.
Testler: birim 797 · widget 553 · golden 167 (tam set yeniden üretildi) · patrol yok (sistem etkileşimi yok); analyze 0
Notlar: kilitli gün girdileri 2.2'de motora bağlanır (parametreler hazır).
Sıradaki: 2.2
=== RAPOR SONU ===

### 2026-12-03 — 1.11 Yedekleme ve dışa aktarma + Faz 1 sonu — TAMAM
=== RAPOR: 1.11 — Yedekleme ve dışa aktarma ===
Durum: TAMAM · Genel ilerleme: %51,6 (130/252) · Faz 1: 88/88
Yapılanlar: zip yedek (manifest + tablo JSON + ekler, sha256 doğrulama), içe aktarma (Tam değiştir / Birleştir, eski şema dönüştürme, yeni sürüm reddi), günlük otomatik yedek (son 14; Android'de klasör seçimi yok, uygulama klasörü), CSV zip, hata günlüğü görüntüleyici + dışa aktarma, migration öncesi dosya kopyası (SQLite başlığından sürüm), Ayarlar → Yedekleme; gidiş-dönüş testi (tüm tablolar + ek dosyası birebir)
Testler: birim 785 · widget 547 · golden 167 · patrol 10/10 (app_smoke, project_tasks, routines 2, today, attachments, system_picker 2, timer, onboarding); `-Full` yeşil; analyze 0
Yeni paket: archive 4.7.1 (zip; saf Dart, ağ yok) — Paket gerekçeleri tablosunda
Notlar: Android'de SAF klasörü düz dosya erişimine açık olmadığından klasör seçimi yalnız masaüstünde etkin (C22 notu); elle yedek sistem kaydet penceresiyle her yere yazılır.
Sıradaki: Faz 2 — 2.1
=== RAPOR SONU ===

### 2026-12-03 — 1.10 İlk açılış, örnek veri, Samsung rehberi — TAMAM
=== RAPOR: 1.10 — İlk açılış, örnek veri, Samsung rehberi ===
Durum: TAMAM
Genel ilerleme: %48,8 (123/252 adım)
Yapılanlar:
- 1.10.1 3 ekranlık tanıtım (`/onboarding`, Atla, son ekranda «Örnek verilerle başla» / «Boş başla»); ilk açılışta `app_meta.onboarding_done` yoksa açılır (`main` açar; testler ve Patrol kapalı)
- 1.10.2 Örnek veri: 2 proje (sıralı + serbest), 3 rutin (tek işli, kontrol, spor), Inbox işleri; id'ler `app_meta.sample_data_ids`; Ayarlar → «Örnek verileri sil» tek tuşla yalnız bunları kalıcı siler
- 1.10.3 Samsung pil rehberi (`/battery-guide`): adım adım metin + «Uygulama bilgisini aç» / «Bildirim ayarlarını aç» kısayolları (uygulama ayar değiştirmez; REQUEST_IGNORE_BATTERY_OPTIMIZATIONS kullanılmadı)
- 1.10.4 Testler
Değişen/eklenen önemli dosyalar:
- lib/features/onboarding/ — örnek veri servisi, tanıtım, pil rehberi
- lib/app/{app,bootstrap,router}.dart; lib/features/settings/presentation/settings_screen.dart — bağlantılar
- integration_test/onboarding_test.dart
Testler: birim 766/766 · widget 533/533 · golden 167/167 · patrol onboarding_test 1/1 (36.0; tam Patrol takımı Faz 1 sonunda)
flutter analyze: 0 sorun
Kabul kriterleri:
- [x] Temiz kurulumda tanıtım → örnek verilerle dolu Bugün (Patrol)
- [x] Örnekler tek tuşla siliniyor (widget + Patrol)
Yeni paketler: yok
Karar notları: yok (C21/C22 kapsamında)
Riskler / açık sorular: Örnek veri metinleri sabit Türkçe veri olarak koda gömülü (kullanıcı verisi sayılır, ARB dışı). Patrol'de bir kez Gradle yürütme hatası ve tanıtım testinde zamanlama düzeltmeleri yapıldı (üretim kodu: ayar satırı önbelleği geçersizleştirme).
Sıradaki: 1.11 — Yedekleme ve dışa aktarma
=== RAPOR SONU ===

### 2026-12-03 — 1.9 Çöp kutusu, arama, geçmiş — TAMAM
=== RAPOR: 1.9 — Çöp kutusu, arama, geçmiş ===
Durum: TAMAM
Genel ilerleme: %47,2 (119/252 adım)
Yapılanlar:
- 1.9.1 Çöp kutusu (`/trash`): proje/görev/rutin/ek/alt adım; Geri yükle (projesi hâlâ çöpteki görev Inbox'a gelir), Kalıcı sil (onaylı; ek dosyaları, alt adımlar, süre kayıtları, rutin adımı/kayıtları dahil), Boşalt, «N gün kaldı»; ayar `tasks.trashDays` (30); açılışta/ön plana dönüşte otomatik temizlik (`trashCleanupProvider`)
- 1.9.2 Geri al kapsamı doğrulandı (yeni kod yok): silme (görev, proje, rutin, ek), tamamlama, atlama, taşıma (Inbox), erteleme hepsi «Geri al» çubuklu; ilgili testler mevcut (task_repository, project_delete_cascade, today/carryover, inbox)
- 1.9.3 Arama (`/search`, `search` motoru %100): görev/proje/rutin/alt adım, başlık + not + üst ad; Türkçe harf duyarlı (`istanbul` → `İstanbul`; `I/ı` ve `İ/i` ayrı harf); en iyi eşleşme önde
- 1.9.4 Hızlı filtreler: durum, süre ≤ 15/30/60, bağlam, öncelik (Yüksek/Orta/Düşük), son tarih (gecikmiş/bugün/7 gün/tarihsiz)
- 1.9.5 Geçmiş (`/logbook`): biten görevler + rutin sonuçları, gün başlığıyla (mantıksal gün sınırına uyar)
- 1.9.6 Testler (aşağıda); girişler: Ayarlar → Araçlar listesi (Ara · Geçmiş · Çöp kutusu · galeri), Bugün başlığında arama simgesi
Değişen/eklenen önemli dosyalar:
- lib/core/engines/search/ — arama motoru
- lib/features/{trash,search,logbook}/ — depo, sağlayıcı, ekran
- lib/features/settings/presentation/settings_screen.dart — Araçlar listesi
Testler: birim/widget/golden `check.ps1` yeşil (yeni: search motoru 15, trash depo 14 + ekran 6 + temizlik 4, arama ekranı 7, geçmiş 4, golden 12) · patrol: koşulmadı (yeni ekranlar için akış gerekmedi; Faz 1 sonunda toplu)
flutter analyze: 0 sorun
Kabul kriterleri:
- [x] «istanbul» araması «İstanbul»u buluyor
- [x] Silinen her şey ayarlanan süre boyunca geri yüklenebiliyor (görev/proje/rutin/ek/alt adım)
Yeni paketler: yok
Karar notları: C22 (aşağıda)
Riskler / açık sorular: Arama sonuçları basit alt dize eşleşmesi (bulanık eşleşme yok); tarih aralığı filtresi 2.x'e bırakıldı.
Sıradaki: 1.10 — İlk açılış, örnek veri, Samsung rehberi
=== RAPOR SONU ===

### 2026-12-03 — 1.8 Zamanlayıcı ve bildirimi — TAMAM
=== RAPOR: 1.8 — Zamanlayıcı ve bildirimi ===
Durum: TAMAM
Genel ilerleme: %44,8 (113/252 adım)
Yapılanlar:
- (DNT-26 A/B) belgeler, izin beyaz listesi (7 izin), 1.7 görsel düzeltmeleri (satır içi meta/rozet, nötr seri rozeti, FAB dolgusu, ilerleme çubuğu — ayrıntı yukarıdaki kayıtta)
- 1.8.1 `timer` motoru (`lib/core/engines/timer/`): durum makinesi, geçen/kalan/aşım, +5, duraklat/devam, çan listesi, Pomodoro fazı, oturum günü, elle oturum; %100 kapsam
- 1.8.2 `timer_sessions` (şema v8) + `TimerRepository` (tek çalışan oturum: başlatma/sürdürme çalışanı duraklatır)
- 1.8.3 Zamanlayıcı ekranı, Bugün'de yapışkan kart, ▶ bağlama (görev: proje+Bugün, tek işli rutin, rutin adımı: yürütücüde «Bildirimde de say»)
- 1.8.4 Sürekli bildirim: geri sayan kronometre, aşımda ileri; Duraklat/Devam · Bitir · +5 dk; eylemler başsız motorda DB'ye yazar
- 1.8.5 Android 16 Live Update (ProgressStyle + kısa kritik metin + terfi isteği); 36.0'da düz bildirim
- 1.8.6 Süre doldu uyarısı (4 kanal: ses/titreşim ayarına göre), hatırlatma çanı (ayar, 10 dk)
- 1.8.7 Bitir akışı: görevi tamamla? → sıradaki öneri (ayar)
- 1.8.8 Pomodoro (ayar 25/5/4 tur): ekranda tur/faz, faz geçişlerinde çan
- 1.8.9 Görev sayfasında süre kayıtları: toplam, liste, elle ekleme, süre değiştirme/silme
- 1.8.10 Dayanıklılık: açılışta ve ön plana dönüşte DB'den yeniden kurulum; `TimerBootReceiver` kayıtlı bildirimi yeniden kurar
- 1.8.11 Rahatsız Etme (varsayılan kapalı; erişim yoksa sistem ekranı açılır; çalışan oturum yokken önceki filtre geri konur)
- 1.8.12 İzin akışı (ilk zamanlayıcıda açıklamalı sayfa, reddedilirse uyarı şeridi + ayar kısayolu)
- 1.8.13 Patrol: başlat → bildirimden duraklat/devam/+5/bitir (headless motor) → 1 dk'lık oturumda çan + süre doldu + aşım → bildirim kaybı/yeniden başlatma simülasyonu → açılış yeniden kurulumu; ayrıca Live Update terfisi 36.1'de
- 1.8.14 Görsel denetim: `docs/screenshots/1.8/genel_*.png` (zamanlayıcı ekranı), `bugun_*.png` (Bugün + kart), `bildirim_36_1.png` (36.1 emülatöründe gerçek bildirim)
Değişen/eklenen önemli dosyalar:
- android/app/src/main/kotlin/com/furkan/task_flow/Timer*.kt, MainActivity.kt, AndroidManifest.xml — yerel bildirim katmanı, alıcılar, izinler
- lib/core/engines/timer/, lib/core/notifications/, lib/features/timer/ — motor, köprü, servis, depo, ekranlar
- lib/core/db/tables/timer_sessions.dart, drift_schemas/drift_schema_v8.json — şema v8
- lib/core/settings/settings_registry.dart — 11 zamanlayıcı ayarı; lib/l10n/*.arb
- tool/src/apk_permissions.dart — izin beyaz listesi; tool/timer_shot.ps1 — bildirim ekran görüntüsü
Testler: birim 733/733 · widget 510/510 · golden 155/155 · patrol 9/9 (app_smoke 1, attachments 1, project_tasks 1, routines 2, today 1, system_picker 2, timer 1; timer ayrıca 36.1'de) — not: project_tasks ilk koşuda Gradle yürütme hatasıyla başlamadı, ikinci temiz koşuda geçti; system_picker 36.1 imajında iki koşuda zaman aşımına uğradı (sistem seçici arayüzü imaja bağlı), 36.0'da (`task_flow_telefon`) geçti
flutter analyze: 0 sorun
Kabul kriterleri:
- [x] Zamanlayıcı bildirimde canlı akıyor (36.1'de `promoted`, ekran görüntüsü)
- [x] Eylemler uygulama kapalıyken çalışıyor (başsız motor; Patrol'de PendingIntent ile)
- [x] Uygulama/telefon yeniden açılınca süre doğru (formül tabanlı; yeniden kurma testi)
Yeni paketler: yok (flutter_local_notifications kullanılmadı, C21)
Karar notları (DECISIONS §9'a eklenenler): C21
Riskler / açık sorular: (1) Uygulama süreci öldürülmüşken gerçek dokunuşla eylem (adb) bu koşuda yeniden doğrulanmadı; başsız motor yolu aynı koddur (0.2.3'te adb ile doğrulandı). (2) Pomodoro fazları bildirimde ayrıca sayılmaz (C21-6). (3) Başlangıç/bitiş saat seçicisi 2.x'e bırakıldı. (4) system_picker 36.1 imajında koşmuyor; ana emülatör 36.0'da geçiyor.
Sıradaki: 1.9 — Çöp kutusu, arama, geçmiş
=== RAPOR SONU ===

### 2026-12-03 — 1.7 görsel düzeltmeleri (DNT-26 B) — TAMAM
- (1) Rutin satırının meta satırı ve seri rozeti artık `TaskRow`'un içinde (`subtitle`/`badge`): kart/kapsül dışına düşmüyor, başlıkla aynı hizada.
- (2) Seri rozeti nötr (kırmızı yalnız hata/gecikme).
- (3) Bugün, Rutinler, Projeler, Inbox listelerinin alt dolgusu `fabClearance` (düğme + kenar + boşluk).
- (4) Teşhis: `_ProgressBar`'da `Stack` yalnız `FractionallySizedBox`'a göre daraldığı için iz de dolgu da değerin genişliğinde kalıyordu (1/7'de kısa soluk çubuk). Düzeltme: tam genişlikli iz + baştan dolgu.
- Regresyon: `test/core/widgets/dnt26_visual_fixes_test.dart` (16 test); golden'lar ve `docs/screenshots/1.7` yeniden üretildi. check.ps1 yeşil.


### 2026-12-03 — 1.7 Bugün ekranı (liste görünümü) — KISMEN
=== RAPOR: 1.7 — Bugün ekranı (liste görünümü) ===
Durum: KISMEN
Genel ilerleme: %39,3 (99/252 adım)
Yapılanlar:
- 1.7.1 Bugün derleyici (`lib/core/engines/today_builder/`): bölümler, `visible_on` süzgeci, gecikmiş işaretleme, bugün tamamlananlar, Vakit kalırsa (havuz seçimi, tohum, ofset, plan bitti bayrağı); %100 satır kapsamı.
- 1.7.2 Bugün ekranı: gün dilimi bölümleri, kontroller, projeler (katlanır başlık + girintili işler), Inbox, tamamlananlar, Vakit kalırsa; boş bölüm gizli.
- 1.7.3 Projelerin sıradaki işi otomatik; proje sayfasındaki görev menüsünde «Bugün'e ekle» (planned_date, Geri al'lı); Bugün'de «Bugünden çıkar».
- 1.7.4 Cihaz görünürlüğü: görev ve rutin `visible_on`; yeni spor rutini yalnız telefon + tablet.
- 1.7.5 Gün kapanışı (`day_close`, %100) + `DayCloseService` + şema v7 `day_plans`: açılışta ve gün değişince `missed` yazar (en çok 14 gün, tekrar çalışınca aynı sonuç).
- 1.7.6 «Dünden kalanlar» ekranı: Devret / Ertele / Bırak / Hepsini devret, hepsi Geri al'lı; günde bir kez kendiliğinden açılır, Bugün'de düğme kalır.
- 1.7.7 Üst şerit: mantıksal tarih, planlanan toplam süre, «Şimdi ne yapsam?» yer tutucu.
- 1.7.8 Testler (aşağıda; 03:59/04:00 gün sınırı senaryosu dahil).
- 1.7.9 Görsel denetim: `docs/screenshots/1.7/genel_{sade,belge,gece,akis,pastel}.png` (her biri açık solda, koyu sağda).
- 1.7.10 «Vakit kalırsa»: ayarlar (`today.ifTimeAllowsCount`, `today.ifTimeAllowsShow`, `today.showFirstOfFree`), «Başka göster» (gün başına saklanır), plan bitince vurgulu başlık; motor testleri %100.
Değişen/eklenen önemli dosyalar:
- lib/core/engines/{today_builder,day_close}/ — iki yeni motor
- lib/features/today/ — veri (day_plans deposu, kapanış servisi), sağlayıcılar, ekranlar
- lib/core/db/tables/day_plans.dart, drift_schemas/drift_schema_v7.json — şema v7
- lib/features/tasks/data/task_repository.dart — `plan()`; lib/features/routines — `Routine.visibleOn`
- test/features/today/, test/core/engines/{today_builder,day_close}/, test/goldens/today*_test.dart, integration_test/today_test.dart
Testler: `check.ps1 -Full` GEÇTİ (format, analyze 0 sorun, tüm birim/widget/golden testleri, motor kapsamı %100, motor içe aktarmaları, tasarım kuralları, release manifest, release APK, ağ yalıtımı) · patrol: **koşulamadı/geçmedi** — `integration_test/today_test.dart` Android 16 emülatöründe derleniyor ve başlıyor; rutin işaretleme sonrası «Gerek yok» adımından sonraki ilk `pumpAndSettle`'da takılıp zaman aşımına uğruyor (iki koşuda aynı yer; arka plana alma adımı çıkarılınca da). Neden teşhis edilemedi: widget testlerinde aynı akış geçiyor; cihazda sürekli bir animasyon/yeniden çizim şüpheli. Test doğrulanmış sayılmaz.
flutter analyze: 0 sorun
Kabul kriterleri:
- [x] Bugün bölümleri doğru içerikle (motor + widget testleri)
- [x] Gün sınırı (03:59 / 04:00), dünden kalanlar ve kapanış testli
- [ ] Bugün Patrol akışı (açılış + rutin tamamlama + kontrol maddesi) — takıldı, yukarıdaki not
Yeni paketler: yok
Karar notları (DECISIONS §9): C20 — derleyici/kapanış kuralları, Vakit kalırsa algoritması, Dünden kalanlar akışı, satır davranışı, cihaz görünürlüğü, test altyapısı (nötr başlangıç ekranı). Bilinçli golden güncellemeleri: Bugün (shell) ve hızlı ekleme.
Taslak karşılaştırması (`docs/design/ref/*.dc.html` ↔ `docs/screenshots/1.7`): taslakta olup yok: bütçe şeridi (Kullanılabilir · Rutinler · İşler · Boşta — Faz 2.1), çalışan zamanlayıcı kartı (1.8), «Bugün 3 / 10 sayfa» tempo satırı (2.3), büyük «Bugün» başlığı (sekme adıyla yinelendiği için tarih başlığı kullanıldı). Taslakla uyumlu: «Şimdi ne yapsam?» düğmesi, gün dilimi başlığı (SABAH…), kontrol maddesinde Yaptım / Gerek yok, PROJELER bölümü ve girintili işler, soluk sıradakiler + «+N». Farklı: rutin satırları rutin listesindeki satırdır (kural özeti satırı taslakta «4 adım · 20 dk» gibi kısa); gecikmiş iş rozeti kırmızı değil, süre metninin önünde yazı (kit'te rozet yok). Beş temada yerleşim aynı, renk/yoğunluk temanın kendi belirteçlerinden geliyor.
Riskler / açık sorular: Bugün Patrol takılması (yukarıda). Emülatör ortamı bu oturumda defalarca bozuldu (sistem servisleri düştü, Gradle takıldı); soğuk açılış + `gradlew --stop` ile toparlandı. «Gerek yok» sonrası takılma için sonraki oturumda logcat + `adb shell dumpsys gfxinfo` ile bakılmalı.
Sıradaki: 1.7 Patrol teşhisi, görsel denetim onayı, 1.8 — Zamanlayıcı
=== RAPOR SONU ===

### 2026-12-02 — 1.6 Spor şablonu (+ DNT-23 / 1.5 düzeltmeleri) — TAMAM
=== RAPOR: 1.6 — Spor şablonu ===
Durum: TAMAM
Genel ilerleme: %35,3 (89/252 adım)
Yapılanlar:
- DNT-23 A: yerel yönerge dosyası §2 kural 2, DECISIONS §9 C18 (✔ onaylı) + DNT-23 + DNT-24, README'den süreç bölümleri (EN+TR) kaldırıldı.
- DNT-23 B1 Patrol teşhisi: `gradlew --stop` + emülatör soğuk açılış (`-no-snapshot-load`) + logcat/patrol logu (`logs/routines_logcat.log`, `logs/patrol-*.log`). `routines_test` bu koşulda ilk denemede derlendi ve geçti (≈2 dk). Önceki takılmalar test kodundan değil, önceki zaman aşımlarının bıraktığı takılı Gradle servisinden ve açık kalmış emülatör anlık görüntüsünden geliyordu (kesin kanıt: aynı test, aynı kod, temiz ortamda geçti; logcat'te uygulama çökmesi/ANR yok). Önlem: `tool/patrol.ps1` zaman aşımında süreç ağacını öldürdükten sonra `android\gradlew.bat --stop` çalıştırır.
- DNT-23 B2 «Sil» çipi: kök neden **hata uygulamadaydı**: sekme sayfalarından açılan alt sayfalar sekmenin kendi gezgininde kalıyor, kabuğun «+» düğmesi sayfanın üstünde durup sağ alttaki dokunuşları yakalıyordu (hit-test zinciri `AddFab`'a gidiyordu). `showAppBottomSheet` artık `useRootNavigator: true` ile açar. Widget testi gerçek `tester.tap`; Patrol testi (`template sheet: the delete chip takes a real tap`) gerçek dokunuşla geçti. Geçici çözüm (`onTap!()`) kaldırıldı.
- DNT-23 B3: geriye dönük duraklatma `missed` kayıtlarını yumuşak siler; «Rutinler duraklatıldı» + Geri al çubuğu duraklatmayı siler ve silinen kayıtları geri getirir (sonradan kapatılmış güne dokunmaz). Birim + widget testli.
- 1.6.1 Spor adımı: hedef set/tekrar/ağırlık/dinlenme, hareket görseli (ek), hareket satırında hedef özeti.
- 1.6.2 Düzenleme sayfasında «Haftalık program»: günlere göre hareketler, «Dinlenme günü», günün «Hareket ekle» düğmesi yeni hareketi yalnız o güne atar.
- 1.6.3 Yürütücüde Setler bölümü: set satırları (hedef + geçen sefer gri), tekrar/ağırlık sayfası, set sonrası dinlenme sayacı, set ekle/düzelt/sil, Geçmiş.
- 1.6.4 Şema v6 `workout_set_logs` + `WorkoutSetLogRepository` (kaydet/güncelle, yumuşak sil, geçen sefer, hareket başına geçmiş) + geçmiş sayfası (basit liste).
- 1.6.5 Testler (aşağıda).
Değişen/eklenen önemli dosyalar:
- lib/core/widgets/app_bottom_sheet.dart — sayfalar kök gezginde (DNT-23 kök neden)
- lib/core/db/tables/workout_set_logs.dart, drift_schemas/drift_schema_v6.json, lib/core/db/app_database.dart — şema v6
- lib/features/routines/data/{workout_set_log_repository,routine_pause_service,routine_log_repository}.dart
- lib/features/routines/presentation/run/{workout_sets_panel,workout_set_sheet,workout_history_sheet,workout_format,run_clock}.dart, form/workout_program.dart
- tool/patrol.ps1 — zaman aşımında Gradle servisini durdurur
Testler: toplam 1238 geçti (birim + widget + golden birlikte; golden 128, bunun 12'si yeni spor yürütücü goldeni: 5 tema × açık/koyu + Sade 1,5x) · patrol 2/2 (`routines_test.dart`: zincir akışı + şablon «Sil» çipi gerçek dokunuş; Android 16 emülatörü)
flutter analyze: 0 sorun
`tool/check.ps1 -Full`: GEÇTİ (format, analyze, testler, motor kapsamı %100, motor içe aktarmaları, tasarım kuralları, release manifest, release APK, ağ yalıtımı)
Kabul kriterleri:
- [x] Bugünün programındaki hareketler sırayla setleriyle yürütülüyor ve kaydediliyor
Yeni paketler: yok
Karar notları (DECISIONS §9): C19 — şema v6 (routine_log_id yerine routine_id + date), yürütücüde set girişi/dinlenme/geçmiş davranışları, haftalık program, geri alınan duraklatma, sayfaların kök gezginde açılması.
Riskler / açık sorular: Dinlenme bitişinde ses/titreşim yok (zamanlayıcı fazı 1.8). Spor yürütücüsünün Patrol akışı yazılmadı (widget testleri + goldenlar kapsıyor); 1.7 Patrol'ünde Bugün'den yürütücüye geçiş sürülür.
Sıradaki: 1.7 — Bugün ekranı (liste görünümü)
=== RAPOR SONU ===

### 2026-12-02 — 1.5 koşullu onay kapanışı (DNT-23)
- Patrol takılması çözüldü (yukarıdaki 1.6 raporunda teşhis); `routines_test.dart` doğrulandı. 1.5 notundaki «Sil» çipi riski kapandı (kök neden: sayfa kök gezginde değildi). Push edildi.

### 2026-12-02 — 1.5 Tekrar motoru ve rutinler — TAMAM
- DNT-22 uygulandı (aynı oturum, push edildi): medya izinleri manifestten atıldı, beyaz liste boş; gerçek sistem fotoğraf seçicisi ve SAF Patrol ile sürüldü (`integration_test/system_picker_test.dart`, `tool/picker_fixtures.ps1`); başlık dairesi hizası + regresyon testi; `tool/patrol.ps1` derleme hatasında artık 0 dönmüyor.
- 1.5.1 `lib/core/engines/recurrence/`: kural modeli + JSON, `isScheduled`, `isDue` (duraklatma, kilit, `times_per_week`, devir), `nextOccurrences`.
- 1.5.2 Şema v5 (5 tablo) + migration testi + 4 repository + `RoutinePauseService` (geriye dönük duraklatma `missed`'leri nötrler).
- 1.5.3 Rutin oluşturma sayfası + düzenleme sayfası (tür, her tip kural, tarihler, gün dilimi/kesin saat, süre, öncelik, proje, davranış anahtarları, **Ek** bölümü rutinde ve her adımda — 1.3 devri), adım listesi + adım sayfası, silme + Geri al.
- 1.5.4 Rutinler görünümü (Projeler | Rutinler | Inbox), gün dilimi bölümleri, tür filtresi, durum satırı.
- 1.5.5 Yürütücü (`/routines/:id/run`): geri sayım, Tamam/Atla/Süre değiştir/Adım ekle, otomatik geçiş, kaldığı yerden devam.
- 1.5.6 Kontrol maddesi: Yaptım / Gerek yok (aynı etki, farklı kayıt), Geri al.
- 1.5.7 Duraklatma sayfası + şerit.
- 1.5.8 `lib/core/engines/streak/` (seri + tamamlanma oranı) ve rozet; ayarlar `routines.allowedMisses`, `routines.defaultAdvance`.
- 1.5.9 5 hazır şablon + rutin/proje «şablon olarak kaydet»; proje şablonu «Yeni proje»de kullanılır.
- 1.5.10 Proje sayfasında «Tekrarlı işler», proje menüsünde «Tekrarlı iş ekle».
- 1.5.11 Testler: motorlar (tekrar + seri) %100 satır kapsamı (543/543); depo/servis/yük, liste, düzenleme, duraklatma/şablon/proje, yürütücü widget testleri; golden: liste ve yürütücü × 5 tema açık/koyu + Sade 1.5x; 5 genel ekran görüntüsü (`docs/screenshots/1.5/genel_*.png`). Toplam: birim 596 · widget 424 · golden 116. Patrol: `integration_test/routines_test.dart` yazıldı ama **koşulamadı** (aşağıdaki not).
- Teşhis notları: (1) Açık sayfada canlı sorgu varken yazma bekler (bkz. 1.4 notu): testlerde tohumlama `/today` açıkken ya da sayfa açılmadan yapılır. (2) Şablon sayfasında «Sil» çipine sahte dokunuş (`tester.tap`) iletiyi tetiklemedi, doğrudan `onTap` çağrıldığında çalıştı; `HitTest` çipi gösteriyor, nedeni bulunamadı (riskler). (3) Geri sayım zamanı animasyon süresince ilerler; testler saniye aralığına izin verir. (4) Test yazı tipinde emoji yok: örnek veride emoji kullanılmadı.
- Patrol notu: `routines_test.dart` ilk koşuda test gövdesi başlamadan takıldı (ekranda Bugün, ilk `$` eylemi yok), sonraki koşularda 0 test / derleme 12 dk zaman aşımı; aynı cihazda `system_picker_test` bu oturumda sorunsuz derlenip geçmişti. Neden teşhis edilemedi (Gradle/emülatör durumu veya testin ilk yazma çağrısı şüpheli). Test doğrulanmış sayılmaz.
- Yeni paket: yok.

### 2026-12-02 — 1.4 Inbox, hızlı ekleme, toplu içe aktarma — TAMAM
- 1.4.1 Projeler sekmesine **Projeler | Inbox** geçişi; Inbox listesi (tamamla, görev sayfası, «Projeye taşı» + Geri al). `TaskRepository.moveToProject/restoreMove`.
- 1.4.2 Hızlı ekleme sayfası (+): tek satır, Süre/Proje/Tarih/Öncelik/Daha fazla çipleri, Toplu, Ekle + Geri al. Yer tutucu sayfa kalktı.
- 1.4.3 `lib/core/engines/plan_import/`: ayrıştırıcı (başlık, havuz, görev, alt adım, not, tüm etiketler, uyarılar). Saf Dart, %100 satır kapsamı (motor kapsamı 352/352).
- 1.4.4 Toplu yapıştırma sayfası `/import`: önizleme, uyarılar, hedef seçimi, tek işlemde kayıt (`PlanImporter`); proje menüsünde «Toplu ekle».
- 1.4.5 «AI için istem kopyala»: Türkçe istem ARB'de (`importPrompt`), araç adı yok (testli); örnek ayrıştırıcıdan geçer.
- 1.4.7 Havuza madde madde liste: hedef olarak havuz seçilir; `# Hobi [havuz]` başlığı da tanınır.
- 1.4.6 Testler: motor 34, importer 6, depo 6, widget (Inbox 9, hızlı ekleme 8, toplu sayfa 15), golden 13 (Inbox, hızlı ekleme, toplu sayfa; Sade açık/koyu/1.5x, Gece koyu).
- Teşhis notları: (1) `tester.runAsync` ile açık sayfa varken yazma ve `await router.push` testi sonsuza kadar bekletir → `TasksApp.write` ve `unawaited(push)`. (2) `AppButton` Wrap içinde tam genişliğe yayılıyordu (Container+alignment sınırlı genişliği doldurur) → `Center(widthFactor: 1)`; kit golden'ları güncellendi. (3) Donmuş bir `flutter test` süreci `sqlite3.dll`'i kilitleyip sonraki koşuları bozdu; takılan `flutter_tester` öldürülünce düzeldi. (4) Bazı bash heredoc'ları (tırnaklı Türkçe metin) yine bozuldu; dosyalar Write ile yazıldı.
- DNT-21 düzeltmeleri aynı oturumda 1.3 commit'ine eklenip push edildi (bkz. aşağıdaki kayıt).

### 2026-12-02 — DNT-21 düzeltmeleri (1.3 onayı + 1.2 görsel denetimi)
- (a) `tool/src/apk_permissions.dart`: release APK izin beyaz listesi (`allowedPermissions`) + uygulamanın kendi `com.furkan.task_flow.*` izinleri; dışındaki izin (INTERNET, REQUEST_INSTALL_PACKAGES, MANAGE/WRITE_EXTERNAL_STORAGE…) `check.ps1 -Full`'u kırar (birim testli). Release APK izinleri: READ_EXTERNAL_STORAGE (maxSdk 32), READ_MEDIA_IMAGES/VIDEO/AUDIO (dosya/foto seçici eklentilerinden, kapsamlı medya okuma) + uygulamanın dinamik alıcı izni. INTERNET, CAMERA, geniş depolama yok.
- (b) `tool/patrol.ps1`: süre sınırı (`-TimeoutMinutes`, 20), aşımda süreç ağacı öldürülür (kod 124); her çıkışta uygulama ve test koşucusu cihazda durdurulur.
- (c) `docs/manual_checks/nihai.md` taslağı: gerçek kamera/dosya seçici maddesi (Faz 1 sonunda tamamlanır).
- 1.2 görsel düzeltmeleri, her biri için regresyon testi (`test/features/tasks/dnt21_visual_fixes_test.dart`): (1) proje sayfası başlığında yalnız ad; ilerleme metni olgu satırıyla tek satır; (2) Gece başlığında meta kalan genişliği kullanır (ad en çok yarım); (3) Not ipucu yalnız boşken (`AppTextField` boş `label` etiketi gizler); (4) «Yeni görev» alanı ile «Ekle» aynı yükseklikte (`AppTextField.trailing` + `AppButton.stretch`). Golden'lar ve `docs/screenshots/1.2/` yeniden üretildi.

### 2026-12-02 — 1.3 Ekler (dosya/fotoğraf) — TAMAM
- Şema v4: `attachments` + `attachments_owner` dizini, migration 3→4 testli (DATA_MODEL §3 önce güncellendi). `Attachment` freezed modeli; `AttachmentStore` (`attachments/<id>.<ext>`, sha256), `AttachmentRepository` (ekle/sil/geri yükle/kalıcı sil, sıra, eksik dosya).
- Seçiciler arayüz arkasında (`AttachmentPicker`, `ImageShrinker`, `ExternalOpener`): kamera/galeri (image_picker), dosya (file_picker), küçültme (flutter_image_compress; ayar `tasks.shrinkPhotos`), açma (open_filex, url_launcher).
- Arayüz: görev sayfasında "Ek" alanı (küçük resim ızgarası + Ek ekle), proje düzenleme sayfasında Ek bölümü, tam ekran görüntüleyici `/attachment/:id` (yakınlaştırma, başka uygulamada aç, sil + Geri al, eksik dosya yer tutucusu). Not/Bağlantı adresleri tarayıcıda açılır, açılamazsa panoya kopyalanır (DNT-20).
- Ekran bileşenleri yalnız kitten (tasarım denetimi yeşil). Yeni golden: `task_attachments_{light,dark}`.
- Teşhis notları: (1) widget testinde `dart:io` çağrıları gerçek zamanda biter, devamları sahte zamanda çalışır → test yardımcısı ikisini sırayla döndürür. (2) Patrol'de bir `expect` başarısız olursa koşu takılıyor (binding hatası) → takılan koşular elle durdurulunca emülatörde `androidx.test.services` bozuldu; paketler `adb uninstall` ile silinip Patrol'ün yeniden kurmasıyla düzeldi. (3) Patrol bulucusu `Semantics` etiketini değil metni arar; küçük resim için `find.byType(AttachmentTile)`. (4) Bazı bash heredoc'ları yine bozuldu (Write kullanıldı).
- Patrol (emülatör-5554, API 36): `integration_test/attachments_test.dart` geçti (gerçek dosya deposu, sha256, Android küçültücü ile 3000×2000 fotoğraf küçüldü, arka plana alıp dönme, silme, temizlik). Koşulardan önce `tool/patrol.ps1` ile `pm clear` (DNT-20).
- Kabul: kamera/galeri/dosyadan ek eklenip görüntülenebiliyor (kamera ve galeri, birim/widget testinde sahte seçiciyle; Patrol'de seçici sahte, gerçek kamera ekranı sürülmedi); görev çöpe gidip geri gelince ek de geri geliyor (`attachment_repository_test`).

### 2026-12-02 — 1.2 Görevler, alt adımlar, sıralı akış — TAMAM
- Şema v3: `tasks`, `checklist_items`, `tags`, `task_tags` (+ 2 dizin), migration 2→3 testli. `Task`/`ChecklistItem`/`Tag` freezed modelleri; `TaskRepository` (oluştur/güncelle/tamamla/yeniden aç/bekle/atla/ertele/geri yükle/sırala/toplu süre/toplu sil), `ChecklistRepository`, `TagRepository`. Proje silinince görevleri aynı `deleted_at` ile çöpe gider, geri alınca yalnız onlar döner (1.1'den devir, testli); `repeatable` yalnız havuz öğesinde, tamamlanınca sona gider.
- Motor `project_flow` (saf Dart, %100 kapsam): `buildFlow` (aktif / soluk / +N / beklemede / tamamlanan sayısı / ilerleme / kalan süre, D2'nin 3 modu) ve `skipSortKey`.
- Arayüz: proje sayfası (`/projects/:id`; kart dokunma = sayfa, basılı tut = düzenleme), katlama (ui_state, kalıcı), tamamlama animasyonu (D3) + Geri al, kaydırma, satır eylemleri sayfası (atla / beklemeye al / ertele / sil), düzenleme modu (☰ sürükle, seçme, toplu süre, toplu sil), görev sayfası (`/task/:id`, "Alan ekle" çipleri, 12 alan), ▶ yer tutucu, Projeler kartlarında ilerleme/kalan süre.
- Yeni ayarlar (C15): sıradakilerin görünümü, soluk sayısı, satıra dokunma, sağa/sola kaydır, öncelik sistemi, titreşim.
- Teşhis notları:
  - Test deadlock'u: `tester.runAsync` içinde canlı bir drift stream'i varken yapılan yazma, stream'in yeniden sorgusu sahte saatte beklediği için sonsuza kadar bekliyor. Çözüm: veri, canlı sorgulu sayfa açılmadan önce yazılıyor (`TasksApp.open`, `pumpScreens`); sayfa açıkken yazma sahte zamanda yapılıp pump ile boşaltılıyor (`TasksApp.write`).
  - `ref` `dispose` içinde kullanılamaz (Riverpod): görev sayfası depoyu ve günlükçüyü `initState`'te alıyor, kapanırken metni yazıyor.
  - `ProjectHeader` uzun meta metninde taşıyordu (35 px); meta artık genişliğin %50'si ile sınırlı, 2 satıra sarılıyor.
  - Patrol: metin imleci yanıp söndüğü için metin yazılı sayfada `pumpAndSettle` takılıyor; o adımlarda sabit süre pump ediliyor. `tester.pageBack()` özel geri okumuzu bulamıyor; ilk `AppIcon` (geri oku) dokunuluyor.
  - Test yazı tipinde emoji ve ✓ karakteri kutu çiziyor; ekran görüntülerinde emoji yok, "tamamlandı" satırı ✓ yerine `AppIcons.check` kullanıyor.
  - Bash araç ortamında bazı heredoc'lar bozuluyor; dosyalar Write ile, düzenlemeler CRLF'yi koruyan betikle yapıldı (CRLF'li dosyada çok satırlı `replace` sessizce eşleşmiyordu: `settings_registry.dart` ve `router.dart` böyle atlandı, testler yakaladı).
- Ekran görüntüleri: `docs/screenshots/1.2/genel_<tema>.png` (proje sayfası üstte, görev sayfası altta) ve `proje_<tema>.png` (Projeler sekmesi üstte, proje düzenleme altta; 1.1 devri), her biri açık | koyu, 800 px genişlik.
- Patrol (emülatör-5554, API 36): `integration_test/project_tasks_test.dart` (proje oluştur, görev ekle, tamamla, Geri al, arka plana alıp dönme, not yaz ve yeniden aç, temizlik) ve `app_smoke_test.dart` geçti. Not: ilk deneme takılınca durdurdum; o koşunun açtığı "Patrol <sayı>" projesi emülatör veritabanında kaldı.

### 2026-12-02 — 0.5.7 Depo adı temizliği (DNT-18)
- Takip edilen dosyalardaki geliştirme aracı adı nötrleştirildi (README EN: implementer, TR: uygulayıcı; belgelerde "uygulayıcı" / "çalışma yönergesi"; kod yorumları "working guide"). Çalışma yönergesi ve araç ayar klasörü `.git/info/exclude` ile yerel; indeksten çıkarıldı (`git rm --cached`). Araç ayarlarına `attribution` boş. DECISIONS §9: DNT-18, DNT-19, C14 onaylı; ROADMAP 0.5.7, 1.2.1 ve 1.2.11 devirleri; TOKENS Sade textGhost türetilmiş değeri.

### 2026-12-01 — 1.1 Projeler — TAMAM
- Şema v2: `projects` tablosu (+ `projects_status_order` dizini), migration 1→2 testli. `Project` freezed modeli, `ProjectRepository` (oluştur/güncelle/durum/arşivden çıkar/sırala/yumuşak sil-geri al), Projeler sekmesi, oluşturma sayfası, düzenleme sayfası, tarih seçici, havuz (pool) tipi ve ayrı "Vakit kalırsa" grubu.
- 1.1.8 kısmen bağımlı: havuz oluşturma, seçim modu (sıradaki/rastgele) ve ayrı grup tamam; **öğe başına tekrarlanabilir** `tasks` tablosu gerektirir (1.2.1). Aynı şekilde proje silince görevlerin de çöpe gitmesi 1.2.1'de bağlanır (ROADMAP'a not düşüldü).
- Teşhis notları:
  - Bu araç ortamında `python3` Windows mağaza kısayoludur, `python` çalışır; heredoc içinde `'` bazı komutları bozuyor, dosyalar Write ile yazıldı. Çalışma ağacında dosyalar CRLF, git LF: düzenleme betikleri satır sonunu korur.
  - Drift: `@DriftDatabase(tables: …)` içine eklenen tablonun import'u yoksa dump boş (`entities: []`) çıkıyor ve hata vermiyor; schema.ps1 sonrası `drift_schema_v2.json` boyutuna bak.
  - `testWidgets` içinde `ensureSemantics()` tear-down'da kapanmıyor (test sonu doğrulaması önce çalışır); etiket aramak için `Semantics` widget'ı doğrudan bulundu.
  - ListView tembel olduğundan düzenleme sayfası testlerinde alt alanlara kaydırılıyor veya yüksek yüzey kullanılıyor.
  - `package:flutter/material.dart` import'u yasak değil ama gereksiz: `material_ui` `ReorderableListView` dahil her şeyi veriyor.
- Hata bulundu ve düzeltildi: büyük harfli başlıklarda Türkçe `İ` (C14-3).

### 2026-12-01 — 0.4.7 Görsel denetim düzeltmeleri (DNT-16) — TAMAM
- (1) Gri blok: neden flutter_test'in gölgeleri sert bloğa çevirmesi (`debugDisableShadows`), uygulama kodu doğruydu; kit/genel golden'ları artık `enableBlurredShadows()` ile gerçek bulanık gölgeyle üretiliyor. (2) Dolu düğme etiketleri kodda zaten ≥4.5:1'di (ink/beyaz seçimi `AccentSet`'te); 10 set × 4 vurgu × yüksek kontrast için test eklendi. (3) Gallery'deki "Vazgeç" `small` idi → kaldırıldı; her `ButtonKind` aynı yükseklik testli. (4) Pastel zamanlayıcı rakamları `onTimerButton` ile boyanıyordu (koyuda kartla aynı ton) → `timerCaption`. (5) Galeri satırları saat sırasında; sıradaki Akış kapsülü soluk. (6) Galeride açıklamasız "12" kaldırıldı. (7) `textGhost` her sette zemin ve kartta ≥3:1'e türetilir (onaylı #B3B8C0 referansı bu yüzden değişti).
- Testler: `test/core/widgets/visual_audit_test.dart`; golden'lar bilinçli güncellendi; `docs/screenshots/kit/genel_*.png` yeniden üretildi.

### 2026-12-01 — 0.4 Tasarım temeli — TAMAM
- Önce denetçi kararları: DNT-11–13 + C4–C7 onayı (`docs: auditor decisions…`), `uuid` kaldırıldı (DNT-12, ayrı commit).
- Fontlar: Manrope ve Plus Jakarta Sans gömüldü (OFL, ikisi de `google/fonts` deposundan değişken TTF; derleme anı indirmesi, uygulamada ağ yok); Nunito, Roboto, Source Serif 4 ve Caveat çıkarıldı. Gömülü: Inter, Manrope, Plus Jakarta Sans, JetBrains Mono.
- 5 tema × açık/koyu = 10 token seti (`lib/core/theme/themes/`); açık sürümler `docs/design/TOKENS.md` ve `ref/*.dc.html`'ye birebir, koyu sürümler ve Gece'nin açığı türetildi (C5, C8). Yapısal farklar `TokenStructure` ile bileşenlerde: Belge açılır başlık + kare onay + etiket çipleri, Gece görev kimliği + öncelik çubukları + halkalı zamanlayıcı + istatistik şeridi, Akış kapsül/zaman çizelgesi + yüzen sekme çubuğu, Pastel kart satırları + halka bütçe + yuvarlak üst köşeli sekme çubuğu.
- Kontrast türetmesi kodda (`contrast.dart`) ve testli; DNT-11 örnekleri birebir.
- İkon seti, bileşen kiti (görev satırı 6 durum, proje/bölüm başlığı, çip, 4 düğme türü, kontrol maddesi, zamanlayıcı kartı/halkası, bütçe göstergesi, alt sayfa, sekme çubuğu + yan şerit, ekle düğmesi, anahtar, arama alanı, boş durum). C6'daki geçici Material kabuk bileşenlerinin hepsi kitle değiştirildi.
- Ayarlar: tema seçici (5 önizleme), açık/koyu/sistem, metin boyutu, vurgu rengi, yüksek kontrast (C13). Bileşen galerisi: Ayarlar → "Bileşen galerisi".
- `check.ps1`'e **design rules** adımı eklendi: stok Material bileşeni, `Icons.*`, renk sabiti ve font adı `lib/` içinde yasak (tema klasörü hariç); bekçi kendi testiyle doğrulanıyor.
- `check.ps1` yeşil: birim 279, widget 148, golden 19 (10 bileşen + 3×4 kabuk + özgün font görseli + 5 genel bakış); motor kapsamı 142/142.
- Teşhis notları:
  - Python `open(..., 'w')` Windows'ta CRLF yazıyor; `pubspec.yaml` `
` arayan test kırıldı. Dosyalar LF'e çevrildi; yeni betiklerde `newline='
'`.
  - Gelişmiş bileşen testleri gerçek taşmaları yakaladı (boş durum, bütçe başlığı 1.5×); düzeltildi.
  - Tema geçişinde `ThemeTokens.lerp` orta noktada değiştiği için testlerde `pump(1 sn)` gerekiyor.
  - Bash araç çağrısındaki heredoc içinde `'` + özel karakter bazen ayrıştırmayı bozuyor; uzun dosyalar Write ile yazıldı.
- Genel bakış görselleri: `docs/screenshots/kit/genel_<tema>.png` (açık | koyu, 1560 px); uygulayıcı açıp incelemedi (denetçi talimatı).

### 2026-12-01 — 0.3 Çekirdek altyapı — TAMAM
- Önce denetçi güncellemesi birleştirildi (commit `docs: auditor update 2026-12-01 (themes, design foundation, 0.2 decisions)`). Sonra her adım ayrı commit: `0.3.1: add Clock, FixedClock, LogicalDate and duration formatter`, `0.3.2: add logical day engine`, `0.3.3: add UUID v7 generator and fractional index engine`, `0.3.4: add Drift database with SyncColumns, app_meta, settings, ui_state and device identity`, `0.3.5: add migration infrastructure, schema dump and migration test skeleton`, `0.3.6: add settings registry, store and Riverpod providers`, `0.3.7: add rotating file logger and global error capture`, `0.3.8: add go_router shell with five tabs, rail on tablets, FAB and taskflow:// deep links`, `0.3.9: add theme engine skeleton with 5-theme token system (Sade filled)`, `0.3.10: add registry-driven settings screen with search, editors and reset to default`, `0.3.11: add empty state, confirm dialog, undo snackbar service and bottom sheet scaffold`, `0.3.12: add shell golden tests (phone portrait, tablet landscape, light/dark, 1.0x/1.5x)`. (Geçmiş ilk push öncesi yeniden yazıldığı için eski hash'ler geçersizdi; DNT-17.)
- Sıra bağımlılığa göre değişti (günlük → ayarlar, tema → yönlendirme, ortak bileşenler → ayar ekranı); adımların hepsi ayrı commit.
- `check.ps1` yeşil: birim 210, widget 72, golden 4 (12 görsel), motor kapsamı 142/142. Patrol (emülatör-5554, 36.0): açılış, 5 sekme, koyu tema, arka plana alıp dönme geçti.
- Teşhis notları:
  - Flutter 3.50 `SnackBar` eylemliyse varsayılan `persist: true` (4 sn sonra kapanmıyor); `persist: false` verildi.
  - `ScaffoldMessenger` temanın üstünde; undo servisi tema/l10n için ayrı `rootContextKey` kullanıyor.
  - testWidgets'ta Drift: kapatmadan önce `pumpWidget(SizedBox)` + `pump(Duration.zero)` şart, yoksa askıda kalır; DB işleri `runAsync` ile.
  - Test ortamında `initialSettings` ile DB içeriği farklıysa DB akışı onu ezer; golden testi ayarı DB'ye yazar.
  - `patrol` PATH'te değildi; `...\Pub\Cache\bin\patrol.bat -d emulator-5554` ile koşuldu.
- Bilinen sınırlar: derin bağlantı (`taskflow://`) yönlendirme birim/widget testli, gerçek Android intent doğrulaması 1.8 Patrol'ünde; geçici Material kabuk bileşenleri (C6).

### 2026-12-01 — 0.2 Teknik doğrulama (spike) — TAMAM
- Önce denetçi kararları: token disiplini (commit `chore: token discipline rules`), DNT-1–5 + ENGINES/DATA_MODEL/ROADMAP/BASLANGIC (commit `docs: auditor decisions after 0.1`).
- 0.2.1–0.2.5 tek spike projesinde (`spikes/timer_notification`, commit `0.2.1-0.2.5: timer notification spike with patrol, background DB, live update, exact alarm`): adımlar aynı uygulamayı paylaştığı için tek commit. 0.2.6 `0.2.6: golden test harness with embedded fonts`, 0.2.7 `0.2.7: verify release APK permissions with aapt2`, 0.2.8 `0.2.8: package compatibility scan on Flutter 3.50 material_ui`.
- Sonuçların tamamı DECISIONS §8'de; hepsi "çalışıyor" (FLN için sürüm sabitleme ve Windows'ta ATL kurulumu notuyla).
- Patrol: ana proje 1/1 (36.0); spike 4/4 (36.0) ve 4/4 (36.1, `EXPECT_PROMOTED=true`). adb betikleri: süreç ölüyken eylem → DB GEÇTİ; yeniden başlatma → bildirim + alarm GEÇTİ.
- `check.ps1` yeşil: birim 104/104, widget 12/12, golden 1/1 (4 görsel); `-Full` ile release APK aapt2 denetimi yeşil.
- Teşhis notları:
  - Kronometreli bildirim paneli her saniye yeniden çiziyor → UiAutomator "idle" olamıyor; Patrol `tap`/`getNativeViews` başarısız/askıda. Çözüm: testte eylemin `PendingIntent`'i köprüden gönderilir; gerçek dokunuş adb betiğinde.
  - Patrol `getNotifications` yalnız ekrandaki bildirimleri okur; varlık kontrolü `getActiveNotifications()` ile.
  - Patrol test adında `:` → aynı önekli iki testten biri listeden düşüyordu; adlar değiştirildi.
  - Emülatörde BOOT_COMPLETED, `sys.boot_completed=1`'den ~30 sn sonra geliyor; betik yokluyor.
  - Benim hatam: elle teşhis sırasında açık bıraktığım bildirim paneli bir Patrol koşusunda izin penceresini örttü; koşu tekrarlandı.
- **Olay:** 0.2.8 derlemesinde AGP, FLN 23 için `platforms/android-37.0`'ı paylaşılan SDK'ya kendiliğinden indirdi (kural 10 ihlali, istem dışı). Fark edilince silindi; `android.builder.sdkDownload=false` eklendi (C3).
- Geçici dosyalar artık `tmp/` altında (git ve analiz dışı), Furkan'ın talimatı.

### 2026-11-30 — 0.1 Proje iskeleti — TAMAM
- 0.1.1–0.1.8 bitti; her adım ayrı yerel commit (`0.1.x: ...`).
- `tool/check.ps1` yeşil: format · analyze (0 sorun) · testler (birim 100/100, widget 6/6, golden 0/0) · motor kapsamı (henüz motor yok) · motor import yalıtımı · ağ yalıtımı. `-Full` ile birleştirilmiş release manifesti de denetlendi: `INTERNET` yok.
- `flutter build apk --debug` ve `flutter build windows` başarılı; APK emülatörde (`task_flow_telefon`, API 36) açıldı. `aapt2 badging`: minSdk 31, targetSdk 36, compileSdk 36, etiket `task_flow`.
- Teknik notlar:
  - Flutter 3.50'de Material `material_ui` paketinde. Türkçe Material metinleri için `material_ui`'nin `GlobalMaterialLocalizations.delegates`'i kullanılıyor; gen-l10n'un ürettiği `flutter_localizations` delegeleri `material_ui` widget'larınca bulunmuyor (testle yakalandı).
  - Dart 3.14 + very_good_analysis 11: kurucularda yeni `new(...)` sözdizimi zorunlu (`unnecessary_type_name_in_constructor`).
  - Fontlar `google/fonts` deposundan değişken (variable) TTF olarak alındı. Flutter `FontWeight`'i `wght` eksenine otomatik uyguluyor (testle ölçüldü: w700 = açık `wght=700`). Ailede tek dosya, ~3,4 MB. İtalik dosyalar gömülmedi (gerekirse Flutter eğik sentezler).
  - `check.ps1 -Full` Gradle'ı `--no-daemon` çalıştırır: arka planda kalan daemon, betiğin çıktısını borulayan çağıranı kilitliyordu (teşhis edildi, düzeltildi).
  - Debug APK'da `INTERNET` var (Flutter debug manifesti, hot reload için) — beklenen; release'te yok.
