# Faz 0 — Kullanım kontrolü (beğendin mi?)

> Test değil, hızlı bir "elime aldım, nasıl" kontrolü. En fazla 10 madde, her biri birkaç dokunuş.
> **APK:** `task_flow\build\app\outputs\flutter-apk\app-release.apk` (telefona kur) — ya da emülatörde `task_flow_telefon` ile aç.

1. **Açılış.** Uygulamayı aç. "Bugün" başlığı ve altta 5 sekme (Bugün · Takvim · Projeler · İstatistik · Ayarlar) görünmeli. Sağ altta "+" düğmesi var.
2. **Sekme gezinme.** Beş sekmeye sırayla dokun. "+" düğmesi yalnız Bugün, Takvim ve Projeler'de görünmeli; İstatistik ve Ayarlar'da yok.
3. **"+" düğmesi.** Bugün'de "+"ya dokun. Alttan "Hızlı ekle" sayfası açılmalı; sayfayı aşağı kaydırarak kapat.
4. **Tema seçici.** Ayarlar → **Tema**'ya dokun. Beş tema (Sade, Belge, Gece, Akış, Pastel) kendi renk ve yazı tipleriyle listelenir. Birini seç; uygulama hemen o temaya geçmeli. Sekme çubuğunun şekli de değişir (Akış'ta yüzen kart, Pastel'de yuvarlak üst köşeler).
5. **Açık / koyu.** Ayarlar → **Açık / koyu** → Koyu. Sonra Sistem'e dön. Her temada hem açık hem koyu hoşuna gidiyor mu?
6. **Vurgu rengi ve yazı boyutu.** Ayarlar'da **Vurgu rengi**'nin dört noktasından birine dokun (renk değişir). **Metin boyutu**'na dokun, + ile %120 yap; yazılar büyümeli. "Varsayılana dön" simgesi (↺) değeri geri alır ve altta "Geri al" çıkar.
7. **Yüksek kontrast.** **Yüksek kontrast**'ı aç: yazılar koyulaşmalı, çizgiler belirginleşmeli. Kapat.
8. **Bileşen galerisi.** Ayarlar'ı en alta kaydır → **Bileşen galerisi**. Üstteki çiplerle her temayı ve "Koyu"yu dene: görev satırları, proje başlıkları, zamanlayıcı, bütçe, düğmeler, sekme çubuğu. Tasarım taslaklarındaki hissi veriyor mu?
9. **Kalıcılık.** Bir tema seç, uygulamayı tamamen kapat (son uygulamalardan sil), yeniden aç: seçtiğin tema, renk ve boyut duruyor mu?
10. **Arama.** Ayarlar'da arama kutusuna "gun" yaz: "Gün başlangıcı" görünmeli (Türkçe harfsiz de bulur). Kutuyu çarpıyla temizle.
