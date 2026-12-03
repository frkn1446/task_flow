# Nihai kullanım kontrolü (beğendin mi?) — TASLAK

> DNT-26: ara kullanım sürümü yok; faz sonu kontrol listeleri ve release APK teslimi bu tek nihai listede toplanır. Faz 1'den taşınan maddeler aşağıdadır; sonraki fazların maddeleri eklenir.
> **APK:** `task_flow\build\app\outputs\flutter-apk\app-release.apk`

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
