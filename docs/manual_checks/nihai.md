# Nihai kullanım kontrolü (beğendin mi?)

> DNT-36, sürüm **1.1.2**: 12 madde. Bunlar test değil, «beğendin mi» kontrolüdür; davranışlar otomatik testlidir.
> **APK:** `..\task_flow-1.1.2.apk` (`task_flow` klasörünün bir üstünde)

## Telefona kurulum

APK: `..\task_flow-1.1.2.apk` (kalıcı anahtarla imzalı). İki yoldan biri yeter.

**Yol A — USB ile (`adb install -r`)**
1. Telefonda Ayarlar → **Telefon hakkında** → **Yazılım bilgileri** → **Yapım numarası**'na 7 kez dokun (Geliştirici seçenekleri açılır).
2. Ayarlar → **Geliştirici seçenekleri** → **USB ile hata ayıklama**'yı aç.
3. Telefonu USB ile bilgisayara bağla; telefonda çıkan «USB hata ayıklamasına izin verilsin mi?» sorusuna **İzin ver** de.
4. `..\kurulum\6_TERMINAL.cmd` ile terminal aç, `task_flow` klasöründe `adb devices` yaz: telefon listede `device` olarak görünmeli. Emülatör de açıksa kapat.
5. `adb install -r ..\task_flow-1.1.2.apk` → `Success` yazmalı.

**Yol B — APK'yı telefona kopyalayıp açma**
1. `task_flow-1.1.2.apk` dosyasını USB (dosya aktarımı) ile telefonun **İndirilenler** klasörüne kopyala.
2. Telefonda **Dosyalarım** → İndirilenler → APK'ya dokun.
3. «Güvenlik nedeniyle bu kaynaktan yükleme yapılamıyor» uyarısında **Ayarlar** → **Bu kaynaktan izin ver** (bilinmeyen uygulamaları yükle) anahtarını aç → geri dön → **Yükle**.
4. Kurulum bitince istersen aynı izni kapat (Ayarlar → Uygulamalar → Özel erişim → Bilinmeyen uygulamaları yükle).
5. Samsung'da **Otomatik Engelleyici** açıksa kurulum engellenir: Ayarlar → Güvenlik ve gizlilik → Otomatik Engelleyici'yi kurulum süresince kapat.

**Not:** Telefonda daha önce deneme anahtarıyla imzalı bir task_flow varsa üzerine kurulmaz («uygulama yüklenmedi»). Önce uygulamada **Yedek al**, sonra kaldır, yenisini kur, yedekten geri yükle.

**Yedek:** `..\anahtar` klasörünü USB/harici diske kopyala; kaybolursa uygulama güncellenemez.

## Kontrol listesi

Uygulamayı **eskisinin üzerine** kur (kaldırma). Verin durmalı. Eski sürümden kalan widget'lardan yalnız «Zamanlayıcı» yeni hâliyle («Şimdi») kalır, ötekiler kaybolur.

1. **Verin yerinde mi?** Bugün, Rutinler ve Projeler'e bak: rutinlerin, projelerin, süre kayıtların duruyor olmalı.
2. **Görev ekle.** «+» → ad yaz → **Kaydet**. Başka sayfa açılmadan Bugün'e düşmeli.
3. **Rutin ekle.** «+» → ad → **Tekrarla** → **Kaydet**. Yarın da gelmeli.
4. **Süre satırı.** Bugün'ün üstünde «Kalan … · …'da biter». Bir işi bitirince kalan azalmalı, projelerin sıradaki işleri bu süreye katılmamalı. Mantıklı geliyor mu?
5. **Sayaç.** Bir işte ▶, sonra üstteki karta dokun → **Duraklat** → **Baştan** → **Bitir**. Bitir işi de tamamlamalı, soru çıkmamalı. **Geri al**'ı dene. **Bırak** süreyi kaydedip işi açık bırakmalı. Süre aşılınca halka ve «süre aştı» uyarı rengine dönmeli.
6. **Atlama.** Bir rutini sola kaydır. Sonra Rutinler başlığının menüsünden **Kalanları atla** → **Geri al**. Atlananlar **Kapananlar** altında soluk durmalı, dokununca geri açılmalı.
7. **Adımlı rutin.** ▶ ile başlat: yalnız **Tamam**, **Duraklat** ve **Atla** görünmeli; kalanlar (Rutini bitir, Baştan başla, +5 dk…) sağ üstteki **⋯** menüsünde. Bir adımı geç, ekrandan çık, uygulamayı son uygulamalardan at, geri dön: aynı adımda, doğru süreyle sürmeli.
8. **Bildirim.** Sayaç çalışırken ekranı kilitle: canlı süre görünmeli. **Duraklat** ve **Bitir** uygulama kapalıyken de hemen tepki vermeli.
9. **Widget'lar.** Ana ekrana **Bugün**, **Şimdi** ve **Durum simgesi**ni ekle. ✓ ve ▶ hemen tepki vermeli. Süre satırı yalnız işler güne sığmayınca kırmızı olmalı; geciken iş kendi satırında kırmızıdır. Telefonu koyu moda al: renkler uymalı. Köşeler ve yazılar Samsung ana ekranında güzel duruyor mu?
10. **Diğer ve Ayarlar.** **Diğer**'den Takvim, İstatistik ve Ayarlar'a gir. Ayarlar kısa olmalı; aradığın bir şeyi bulamazsan **Gelişmiş** → arama.
11. **Kamera ve dosya.** Bir işi aç → **Gelişmiş** → **Ek ekle**: kamera, galeri ve dosya gerçek telefonda çalışmalı.
12. **Proje beklemede ve yedek.** Bugün işi olan bir projeyi **Beklemede** yap: «Bugünkü N iş gizlendi · **Geri al**» çıkmalı. Sonra **Diğer** → **Yedekleme** → **Yedek al**. Eskiden aldığın bir yedek varsa **Yedekten geri yükle** ile dene; eksiksiz gelmeli.
