# Nihai kullanım kontrolü (beğendin mi?) — TASLAK

> DNT-26: ara kullanım sürümü yok; faz sonu kontrol listeleri ve release APK teslimi bu tek nihai listede toplanır. Faz 1'den taşınan maddeler aşağıdadır; sonraki fazların maddeleri eklenir.
> **APK:** `task_flow\build\app\outputs\flutter-apk\app-release.apk`

## Telefona kurulum

APK: `task_flow\build\app\outputs\flutter-apk\app-release.apk` (kalıcı anahtarla imzalı). İki yoldan biri yeter.

**Yol A — USB ile (`adb install -r`)**
1. Telefonda Ayarlar → **Telefon hakkında** → **Yazılım bilgileri** → **Yapım numarası**'na 7 kez dokun (Geliştirici seçenekleri açılır).
2. Ayarlar → **Geliştirici seçenekleri** → **USB ile hata ayıklama**'yı aç.
3. Telefonu USB ile bilgisayara bağla; telefonda çıkan «USB hata ayıklamasına izin verilsin mi?» sorusuna **İzin ver** de.
4. `..\kurulum\6_TERMINAL.cmd` ile terminal aç, `task_flow` klasöründe `adb devices` yaz: telefon listede `device` olarak görünmeli. Emülatör de açıksa kapat.
5. `adb install -r build\app\outputs\flutter-apk\app-release.apk` → `Success` yazmalı.

**Yol B — APK'yı telefona kopyalayıp açma**
1. `app-release.apk` dosyasını USB (dosya aktarımı) ile telefonun **İndirilenler** klasörüne kopyala.
2. Telefonda **Dosyalarım** → İndirilenler → APK'ya dokun.
3. «Güvenlik nedeniyle bu kaynaktan yükleme yapılamıyor» uyarısında **Ayarlar** → **Bu kaynaktan izin ver** (bilinmeyen uygulamaları yükle) anahtarını aç → geri dön → **Yükle**.
4. Kurulum bitince istersen aynı izni kapat (Ayarlar → Uygulamalar → Özel erişim → Bilinmeyen uygulamaları yükle).
5. Samsung'da **Otomatik Engelleyici** açıksa kurulum engellenir: Ayarlar → Güvenlik ve gizlilik → Otomatik Engelleyici'yi kurulum süresince kapat.

**Not:** Telefonda daha önce deneme anahtarıyla imzalı bir task_flow varsa üzerine kurulmaz («uygulama yüklenmedi»). Önce uygulamada **Yedek al**, sonra kaldır, yenisini kur, yedekten geri yükle.

**Yedek:** `..\anahtar` klasörünü USB/harici diske kopyala; kaybolursa uygulama güncellenemez.

## Kontrol listesi

1. **Kamera.** Bir görevi aç → **Ek ekle** → **Kamera**. Gerçek kamera açılsın, fotoğraf çek, onayla. Görevde küçük resim görünmeli; dokununca tam ekran açılmalı, iki parmakla yakınlaşmalı.
2. **Galeri ve dosya.** Aynı yerden **Galeri**'den bir fotoğraf, **Dosya**'dan bir PDF seç. İkisi de listelenmeli; PDF'e dokununca başka bir uygulamada açılmalı. (Emülatörde gerçek sistem seçicileri Patrol ile doğrulandı; burada gerçek telefonda bir kez bak.)
3. **İzinler.** Telefonda Ayarlar → Uygulamalar → task_flow → İzinler: hiçbir izin görünmemeli (DNT-22: sistem seçicileri izin istemez); İnternet/konum/kişiler/medya yok.

4. **Rutin (1.5).** Projeler → **Rutinler** → **Yeni rutin** → «Sabah» adı, **Zincir**; açılan sayfada 3 adım ekle (süreli), gün dilimi Sabah. Listede ▶'e dokun: adımlar tek tek gelsin, **Tamam / Atla / Süre değiştir / Adım ekle** çalışsın; uygulamayı arka plana alıp dön, kaldığın adımdan devam etsin.
5. **Kontrol maddesi.** **Kontrol** türünde rutin ekle; listede **Yaptım** ve **Gerek yok** aynı şekilde kapatsın, **Geri al** açsın.

6. **Zamanlayıcı (1.8).** Bugün'de bir görevin yanındaki ▶'e dokun. İlk seferde bildirim izni açıklaması çıkar, **İzin ver**. Üstte koyu zamanlayıcı kartı belirir. Telefonu kilitle: kilit ekranında ve durum çubuğunda canlı süre görünmeli (Android 16). Bildirimden **Duraklat**, **+5 dk**, **Bitir** düğmelerini dene; uygulama kapalıyken de çalışmalı.
7. **Süre doldu.** 1 dakikalık bir görev başlat, uygulamayı kapat. Süre bitince ses/titreşimli uyarı gelmeli; bildirimdeki sayaç artı yönde (aşım) saymaya devam etmeli.
8. **Süre kayıtları.** Görev sayfasında **Süre kayıtları**: biten oturumlar ve toplam görünmeli; **Süre ekle** ile elle süre yaz, bir kayda dokunup değiştir ya da kaldır.
9. **Yeniden başlatma.** Zamanlayıcı çalışırken telefonu yeniden başlat; açılınca bildirim geri gelmeli ve süre doğru olmalı.
10. **İlk açılış (1.10).** Uygulamayı temiz kur: 3 ekranlık tanıtım çıkmalı; **Örnek verilerle başla** de, Bugün dolu gelmeli. Ayarlar → Araçlar → **Örnek verileri sil** ile hepsi gitmeli (kendi eklediklerin kalır). **Samsung pil rehberi**ndeki iki düğme ilgili sistem ekranını açmalı.
11. **Yedekleme (1.11).** Ayarlar → **Yedekleme** → **Yedek al**: zip'i bir klasöre kaydet. Birkaç görevi sil, sonra **Yedekten geri yükle** → **Birleştir** ya da **Tam değiştir**; her şey geri gelmeli (ekler dahil). Yedeği tablete atıp orada da yükle.
12. **Çöp kutusu ve arama (1.9).** Bir görevi sil → Ayarlar → **Çöp kutusu**'ndan geri yükle. **Ara**'ya «istanbul» yaz, «İstanbul» geçen kayıtlar gelmeli.

13. **Tempo (2.3).** Bir projeye hedef ver: «Kitap», birim **sayfa**, toplam 30, son tarih 10 gün sonra. Bugün'de proje başlığı altında «Bugün: 3 sayfa (0/3)» çıkmalı. Görevde **Alan ekle → Hedef** ile görev düzeyinde de dene (son tarih ekle). Bir zamanlayıcıyı bitirince «Kaç sayfa yaptın?» sorusu gelsin; 3 de, satır «Bugünlük tamam» olsun.
14. **Takvim (2.4).** Takvim sekmesi: ay görünümünde proje bitişi renkli nokta, görev bitişi bayrak olarak görünsün. Bir güne dokun: altta bitişler (kalan gün + günlük kota), planlanan işler. **Görev planla**, **Hatırlatma ekle** (saat seç) dene; bir güne **uzun bas** → **Tam gün** ya da kısmi süre ile kilitle (taramalı görünür), tekrar uzun basıp kaldır. **Hafta** düğmesi 7 günlük listeyi göstersin. Tablette panel sağda olmalı.
15. **Zaman çizelgesi (2.5).** Bugün'de **Zaman çizelgesi** çipi: kesin saatli bir rutin (ör. 11:00 Spor) kendi saatinde, diğer işler «Şimdi» çizgisinden sırayla akmalı; altta «Tüm işler ~HH:MM'de biter». Seçim uygulamayı kapatıp açınca kalmalı. Tablette liste yanında görünmeli.
16. **Günü planla ve bildirimler (2.6).** Bugün'de **Günü planla**: kullanılabilir süreyi seç, işleri ekle, aşırı planlamada kırmızı uyarı gelsin, **Planı onayla**. Ayarlar → Bildirimler'de saatleri/anahtarları gör. 21:00 (ya da saati yakına çekip) «Yarını planla» bildirimi gelsin, dokununca Günü planla açılsın; akşam planlarsan ertesi sabah 08:00 bildirimi gelmesin. Takvimde yarına saatli hatırlatma ekle: saatinde bildirim gelsin. Sessiz saatlerde (23:00–07:00) bildirim gelmesin, bitişte gelsin. İzin vermediysen bildirimler görünmez: ilk zamanlayıcıda **İzin ver** dediğinden emin ol.
17. **Haftalık değerlendirme (2.7).** Takvim → **Haftalık değerlendirme**: geçen haftanın görev/odak/rutin sayıları, gelecek bitişler, not kutusu (kapatıp açınca kalır), **Haftayı planla**. Pazar 20:00 bildirimi de bu ekranı açmalı.

18. **Şimdi ne yapsam? (3.1).** Bugün'de **Şimdi ne yapsam?** düğmesi: süre çipi (15–90 dk ya da «Kalan boşta süre») ve enerji seç; tek bir öneri kartı gelmeli, son tarihi yakın/öncelikli iş önde, 1–2 «neden» etiketiyle. **Başka öner** sıradakini, **Bugün değil** işi o gün için çıkarsın, **Başla** zamanlayıcıyı açsın. 15 dk seçince 15 dk'dan uzun iş hiç çıkmasın; hiçbiri sığmıyorsa «alt adımlara bölelim mi?» gelsin.
19. **İstatistik (3.3–3.4).** İstatistik sekmesi: Gün/Hafta/Ay/Tümü ve proje çipleri; Genel, Projeler (tempo çizgisi), Zaman (doğruluk, saat ısı haritası), Rutinler, Spor, Hafta sekmeleri sayıları mantıklı göstersin; **İstatistiği CSV olarak aktar** dosyayı kaydetsin.
20. **Oyunlaştırma (3.5).** Ayarlar → Oyunlaştırma: Kapalı/Hafif/Orta/Ağır. İstatistik → **Başarılar**: Hafif'te rozetler, Orta'da seviye + XP çubuğu, Ağır'da puan ve **Ödül dükkânı** (kendi ödülünü ekle, puanla **Al**). Bir görevi tamamlayıp **Geri al** de: puan geri gitsin. Bir projenin son görevini bitirince konfeti yağsın; Ayarlar'dan kapatınca yağmasın.
21. **Hızlı ayarlar kutucukları (3.6).** Durum çubuğunu aşağı çek → kalem simgesi → **Şimdi ne yapsam?** ve **Zamanlayıcı** kutucuklarını ekle. Birincisi öneri ekranını açsın. Zamanlayıcı çalışırken ikincisi etkin olup görev adını göstersin, dokununca duraklat/sürdürsün (uygulama kapalıyken de); çalışmıyorken dokununca öneri ekranı açılsın.

22. **Tema ve görünüm (4.1–4.3).** Ayarlar → Tema → **Tema galerisi**: 5 tema kendi renkleriyle örnek satırlarla görünsün, **Uygula** değiştirsin; karar vermek için `docs/screenshots/themes/` klasörüne de bak ve seçimini söyle. Ayarlar → Görünüm → **Saf siyah (AMOLED)**: koyu modda arka plan tam siyah olsun. Akış temasında Bugün kendiliğinden zaman çizelgesiyle açılsın. Ayarlar'ın sonunda **Ayarları dışa/içe aktar** ve **Tüm ayarları varsayılana dön** çalışsın.
23. **Ana ekran widget'ları (4.4).** Ana ekranda uzun bas → Widget'lar → task_flow: **Şimdi ne yapsam?, Zamanlayıcı, Süre bütçesi, Bugün listesi, Tempo kartı, Rutin ilerlemesi**'ni ekle. Bugün listesinde **✓** görevi uygulama kapalıyken tamamlasın, başlığa dokununca görev açılsın. Zamanlayıcı widget'ı çalışırken canlı süre göstersin; Duraklat/Bitir çalışsın. Metinler veri değişince güncellensin.
24. **Tablet (4.5).** Tablette Projeler: bir projeye dokununca sağ panelde açılmalı (seçili kart vurgulu); yatay modda Bugün liste + zaman çizelgesi, Takvim ızgara + gün paneli yan yana olmalı.
25. **Paylaş (4.6).** Tarayıcıda bir sayfada Paylaş → **task_flow**: Inbox'ta yeni görev (başlık = sayfa başlığı, bağlantı görevde). Galeriden bir fotoğraf paylaş: görev + ek olmalı. Bir uygulamadan düz metin paylaş: ilk satır başlık, tamamı not.
26. **Erişilebilirlik (4.7).** Telefon ayarlarında yazı boyutunu en büyük yap: Bugün, Takvim, Ayarlar taşmadan kullanılabilmeli. TalkBack açıkken sekmeler ve düğmeler anlamlı okunmalı. Ayarlar → Erişilebilirlik'ten «animasyonları kaldır» açıkken geçişler anında olmalı.
27. **Bildirim izni ve yazı tipi.** Temiz kurulumda tanıtımın son ekranında **İzin ver** görünmeli (istemezsen doğrudan başla). İzin vermediysen Bugün'de uyarı şeridi çıkar (**Kapat** ile gider), Ayarlar → Bildirimler'de **İzin ver** satırı durur. Ayarlar → Görünüm → **Yazı tipi**: Inter, Manrope, Plus Jakarta Sans'ı dene; **Tema varsayılanı** ile geri dön.
28. **Uygulama simgesi (DNT-33).** Ana ekranda ve uygulama çekmecesinde task_flow simgesi: siyah zemin üzerinde mat sarı bir çember ve içinde düz kollu bir tik (`docs/design/icon/icon_masks.png`). Samsung'da ana ekranda uzun bas → Ayarlar → Simge çerçeveleri: farklı çerçevelerde işaret kesilmeden ortada kalmalı. Açarken bir an siyah zemin üzerinde aynı işaret (açılış ekranı) görünmeli. Ayarlar → Duvar kâğıdı ve stil → **Tema simgeleri** açıkken simge telefonun renklerine bürünmeli.
29. **Durum simgesi widget'ı (C39).** Ana ekranda uzun bas → Widget'lar → task_flow → **Durum simgesi** (1×1) ekle. Bugün yapılacak iş varken çember **sarı**; Bugün'deki her şeyi bitirince çember kaybolur, yalnız **sarı tik** kalır; son tarihi geçmiş bir iş varsa ya da kalan iş kalan süreye sığmıyorsa çember **kırmızı**. Widget'a dokununca Bugün açılmalı. Ertesi sabah (gün başlangıcı 04:00) uygulamayı açmadan widget'a bak: yeni günün durumunu göstermeli.
