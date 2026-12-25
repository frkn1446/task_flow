# DİNAMİK DENETİMİ (DNT-34)

> 2026-12-24. Her işin her eylemde, her yüzeyde ne yapması gerektiği, DNT-34 öncesinde ne yaptığı ve bunu koruyan test.
> «Şu an» sütunu DNT-34 **öncesini** (commit `70ad284`) anlatır; teşhis kod okunarak ve başarısız testlerle yapıldı. `!` = DNT-34'te düzeltildi, `=` = zaten doğruydu ya da o yüzeyde yok.
> **Sonuç (2026-12-25):** 240 hücrenin ve aşağıdaki 21 satırın hepsinin testi var ve yeşil.
> Hücre testleri `test/dnt34/matrix_test.dart` içindedir ve adı **Test** sütunundaki koddur. `test/dnt34/audit_doc_test.dart` tablodaki her kodun gerçekten bir testi olduğunu denetler.

## 1. Teşhis: emirdeki maddeler
Hepsi doğrulandı. Test: `test/dnt34/diagnosis_test.dart` (eski kodda 11/11 başarısız).

| Madde | Sonuç |
|---|---|
| `TimerService.cancel` hiçbir arayüzden çağrılmıyor, «Baştan» yok | Doğru (kod araması) |
| Tamamlanan, atlanan, silinen işin oturumu açık kalıyor | Doğru (3 test) |
| Biten adımlı/spor satırında `onToggle` null; koşu ekranı `_finished` durumundan dönemiyor | Doğru (`routine_row.dart`, `routine_run_screen.dart`) |
| `_elapsed` bellekte; «Zamanlayıcı başlat» ikinci sayaç açıyor | Doğru (`routine_run_screen.dart`) |
| W çalışılan süreyi düşmüyor | Doğru: 60 dk iş, 20 dk çalışıldı, kalan yine 60 |
| A − U saate bakmıyor, `dayBudget` zamanla yenilenmiyor | Doğru: 22:50'de kalan süre hâlâ 480 dk |
| Aktif projelerin sıradaki işi J'ye giriyor | Doğru: plana alınmamış iş 60 dk sayıldı |
| Tahminsiz iş 25 dk sayılıyor | Doğru |
| `routineStep` oturumu çift sayılıyor | Doğru: 10 dk çalışma 20 dk göründü |
| Rutini atlayan arayüz yok; atlanan rutin Bugün'den kayboluyor | Doğru |
| Widget listesi yalnız görevleri gösteriyor; duraklatılmış sayaç 00:00; `lightTokens`; `timerActionMain` widget'ı yenilemiyor; açılışta yerleşmemiş veri gidiyor; köşeler kare | Doğru |

## 2. Eylem tablosu
Yüzeyler: Uygulama (satır, sayaç kartı, sayaç ekranı) · Bildirim (Live Update düğmeleri) · Widget («Bugün» ve «Şimdi») · Kutucuk (hızlı ayarlar).

| Test | İş | Eylem | Yüzey | Beklenen | Şu an (DNT-34 öncesi) | |
|---|---|---|---|---|---|---|
| `gorev-baslat-uyg` | Tek görev | Başlat | Uygulama | Tek oturum başlar, çalışan başka oturum duraklar | Çalışıyor | = |
| `gorev-baslat-bil` | Tek görev | Başlat | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-baslat-wid` | Tek görev | Başlat | Widget | ▶ işin oturumunu başlatır | Yok; liste yalnız görevleri gösteriyor | ! |
| `gorev-baslat-kut` | Tek görev | Başlat | Kutucuk | Sayaç yokken dokunmak «Şimdi ne yapsam?» açar | Çalışıyor | = |
| `gorev-duraklat-uyg` | Tek görev | Duraklat | Uygulama | Süre donar, oturum açık kalır | Çalışıyor | = |
| `gorev-duraklat-bil` | Tek görev | Duraklat | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `gorev-duraklat-wid` | Tek görev | Duraklat | Widget | Hemen durur, gerçek kalan süre görünür | Duruyor ama 00:00 görünüyor, diğer widget'lar yenilenmiyor | ! |
| `gorev-duraklat-kut` | Tek görev | Duraklat | Kutucuk | Çalışırken dokunmak duraklatır | Çalışıyor | = |
| `gorev-devam-uyg` | Tek görev | Devam | Uygulama | Aynı oturum kaldığı süreden sürer | Çalışıyor | = |
| `gorev-devam-bil` | Tek görev | Devam | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `gorev-devam-wid` | Tek görev | Devam | Widget | Hemen sürer | Çalışıyor, diğer widget'lar yenilenmiyor | ! |
| `gorev-devam-kut` | Tek görev | Devam | Kutucuk | Duraklatılmışken dokunmak sürdürür | Çalışıyor | = |
| `gorev-bastan-uyg` | Tek görev | Baştan | Uygulama | O anki oturum sayılmaz, aynı iş sıfırdan başlar; Geri al eskisini döndürür | Yok | ! |
| `gorev-bastan-bil` | Tek görev | Baştan | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-bastan-wid` | Tek görev | Baştan | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-bastan-kut` | Tek görev | Baştan | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-birak-uyg` | Tek görev | Bırak | Uygulama | Süre kaydedilir (1 dk altı atılır), iş açık kalır; Geri al oturumu açar | Yok (`TimerService.cancel` hiçbir ekrandan çağrılmıyor) | ! |
| `gorev-birak-bil` | Tek görev | Bırak | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-birak-wid` | Tek görev | Bırak | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-birak-kut` | Tek görev | Bırak | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-bitir-uyg` | Tek görev | Bitir | Uygulama | Oturum kapanır VE iş tamamlanır; Geri al ikisini de döndürür | Yalnız oturum kapanıyor; «Görev de bitti mi?» soruluyor | ! |
| `gorev-bitir-bil` | Tek görev | Bitir | Bildirim | Uygulamadakiyle aynı: oturum kapanır VE iş tamamlanır | Yalnız oturum kapanıyor, iş açık kalıyor | ! |
| `gorev-bitir-wid` | Tek görev | Bitir | Widget | ✓ ya da «Bitir»: oturum kapanır VE iş tamamlanır | ✓ görevi tamamlıyor, oturum açık kalıyor; «Bitir» işi tamamlamıyor | ! |
| `gorev-bitir-kut` | Tek görev | Bitir | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-atla-uyg` | Tek görev | Atla | Uygulama | Yok: sırası olmayan işte «Ertele» vardır | Yok | = |
| `gorev-atla-bil` | Tek görev | Atla | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-atla-wid` | Tek görev | Atla | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-atla-kut` | Tek görev | Atla | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-ertele-uyg` | Tek görev | Ertele | Uygulama | Açık oturum kapanır; iş seçilen güne geçer | Erteleniyor ama oturum açık kalıyor | ! |
| `gorev-ertele-bil` | Tek görev | Ertele | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-ertele-wid` | Tek görev | Ertele | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-ertele-kut` | Tek görev | Ertele | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-gerial-uyg` | Tek görev | Geri al | Uygulama | Bütün değerler (iş, oturum, ilerleme) eski hâline döner | İş dönüyor, oturum dönmüyor | ! |
| `gorev-gerial-bil` | Tek görev | Geri al | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-gerial-wid` | Tek görev | Geri al | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-gerial-kut` | Tek görev | Geri al | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-sil-uyg` | Tek görev | Sil | Uygulama | Açık oturum kapanır; iş çöp kutusuna gider, Geri al döndürür | Çöpe gidiyor ama oturum açık kalıyor | ! |
| `gorev-sil-bil` | Tek görev | Sil | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-sil-wid` | Tek görev | Sil | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `gorev-sil-kut` | Tek görev | Sil | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-baslat-uyg` | Proje görevi | Başlat | Uygulama | Tek oturum başlar, çalışan başka oturum duraklar | Çalışıyor | = |
| `proje-baslat-bil` | Proje görevi | Başlat | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-baslat-wid` | Proje görevi | Başlat | Widget | ▶ işin oturumunu başlatır | Yok; liste yalnız görevleri gösteriyor | ! |
| `proje-baslat-kut` | Proje görevi | Başlat | Kutucuk | Sayaç yokken dokunmak «Şimdi ne yapsam?» açar | Çalışıyor | = |
| `proje-duraklat-uyg` | Proje görevi | Duraklat | Uygulama | Süre donar, oturum açık kalır | Çalışıyor | = |
| `proje-duraklat-bil` | Proje görevi | Duraklat | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `proje-duraklat-wid` | Proje görevi | Duraklat | Widget | Hemen durur, gerçek kalan süre görünür | Duruyor ama 00:00 görünüyor, diğer widget'lar yenilenmiyor | ! |
| `proje-duraklat-kut` | Proje görevi | Duraklat | Kutucuk | Çalışırken dokunmak duraklatır | Çalışıyor | = |
| `proje-devam-uyg` | Proje görevi | Devam | Uygulama | Aynı oturum kaldığı süreden sürer | Çalışıyor | = |
| `proje-devam-bil` | Proje görevi | Devam | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `proje-devam-wid` | Proje görevi | Devam | Widget | Hemen sürer | Çalışıyor, diğer widget'lar yenilenmiyor | ! |
| `proje-devam-kut` | Proje görevi | Devam | Kutucuk | Duraklatılmışken dokunmak sürdürür | Çalışıyor | = |
| `proje-bastan-uyg` | Proje görevi | Baştan | Uygulama | O anki oturum sayılmaz, aynı iş sıfırdan başlar; Geri al eskisini döndürür | Yok | ! |
| `proje-bastan-bil` | Proje görevi | Baştan | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-bastan-wid` | Proje görevi | Baştan | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-bastan-kut` | Proje görevi | Baştan | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-birak-uyg` | Proje görevi | Bırak | Uygulama | Süre kaydedilir (1 dk altı atılır), iş açık kalır; Geri al oturumu açar | Yok (`TimerService.cancel` hiçbir ekrandan çağrılmıyor) | ! |
| `proje-birak-bil` | Proje görevi | Bırak | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-birak-wid` | Proje görevi | Bırak | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-birak-kut` | Proje görevi | Bırak | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-bitir-uyg` | Proje görevi | Bitir | Uygulama | Oturum kapanır VE iş tamamlanır; Geri al ikisini de döndürür | Yalnız oturum kapanıyor; «Görev de bitti mi?» soruluyor | ! |
| `proje-bitir-bil` | Proje görevi | Bitir | Bildirim | Uygulamadakiyle aynı: oturum kapanır VE iş tamamlanır | Yalnız oturum kapanıyor, iş açık kalıyor | ! |
| `proje-bitir-wid` | Proje görevi | Bitir | Widget | ✓ ya da «Bitir»: oturum kapanır VE iş tamamlanır | ✓ görevi tamamlıyor, oturum açık kalıyor; «Bitir» işi tamamlamıyor | ! |
| `proje-bitir-kut` | Proje görevi | Bitir | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-atla-uyg` | Proje görevi | Atla | Uygulama | Açık oturum aynı işlemde kapanır; iş atlanır | İş atlanıyor ama oturum açık kalıyor | ! |
| `proje-atla-bil` | Proje görevi | Atla | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-atla-wid` | Proje görevi | Atla | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-atla-kut` | Proje görevi | Atla | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-ertele-uyg` | Proje görevi | Ertele | Uygulama | Açık oturum kapanır; iş seçilen güne geçer | Erteleniyor ama oturum açık kalıyor | ! |
| `proje-ertele-bil` | Proje görevi | Ertele | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-ertele-wid` | Proje görevi | Ertele | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-ertele-kut` | Proje görevi | Ertele | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-gerial-uyg` | Proje görevi | Geri al | Uygulama | Bütün değerler (iş, oturum, ilerleme) eski hâline döner | İş dönüyor, oturum dönmüyor | ! |
| `proje-gerial-bil` | Proje görevi | Geri al | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-gerial-wid` | Proje görevi | Geri al | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-gerial-kut` | Proje görevi | Geri al | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-sil-uyg` | Proje görevi | Sil | Uygulama | Açık oturum kapanır; iş çöp kutusuna gider, Geri al döndürür | Çöpe gidiyor ama oturum açık kalıyor | ! |
| `proje-sil-bil` | Proje görevi | Sil | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-sil-wid` | Proje görevi | Sil | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `proje-sil-kut` | Proje görevi | Sil | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-baslat-uyg` | Tek rutin | Başlat | Uygulama | Tek oturum başlar, çalışan başka oturum duraklar | Çalışıyor | = |
| `rutin-baslat-bil` | Tek rutin | Başlat | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-baslat-wid` | Tek rutin | Başlat | Widget | ▶ işin oturumunu başlatır | Yok; liste yalnız görevleri gösteriyor | ! |
| `rutin-baslat-kut` | Tek rutin | Başlat | Kutucuk | Sayaç yokken dokunmak «Şimdi ne yapsam?» açar | Çalışıyor | = |
| `rutin-duraklat-uyg` | Tek rutin | Duraklat | Uygulama | Süre donar, oturum açık kalır | Çalışıyor | = |
| `rutin-duraklat-bil` | Tek rutin | Duraklat | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `rutin-duraklat-wid` | Tek rutin | Duraklat | Widget | Hemen durur, gerçek kalan süre görünür | Duruyor ama 00:00 görünüyor, diğer widget'lar yenilenmiyor | ! |
| `rutin-duraklat-kut` | Tek rutin | Duraklat | Kutucuk | Çalışırken dokunmak duraklatır | Çalışıyor | = |
| `rutin-devam-uyg` | Tek rutin | Devam | Uygulama | Aynı oturum kaldığı süreden sürer | Çalışıyor | = |
| `rutin-devam-bil` | Tek rutin | Devam | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `rutin-devam-wid` | Tek rutin | Devam | Widget | Hemen sürer | Çalışıyor, diğer widget'lar yenilenmiyor | ! |
| `rutin-devam-kut` | Tek rutin | Devam | Kutucuk | Duraklatılmışken dokunmak sürdürür | Çalışıyor | = |
| `rutin-bastan-uyg` | Tek rutin | Baştan | Uygulama | O anki oturum sayılmaz, aynı iş sıfırdan başlar; Geri al eskisini döndürür | Yok | ! |
| `rutin-bastan-bil` | Tek rutin | Baştan | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-bastan-wid` | Tek rutin | Baştan | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-bastan-kut` | Tek rutin | Baştan | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-birak-uyg` | Tek rutin | Bırak | Uygulama | Süre kaydedilir (1 dk altı atılır), iş açık kalır; Geri al oturumu açar | Yok (`TimerService.cancel` hiçbir ekrandan çağrılmıyor) | ! |
| `rutin-birak-bil` | Tek rutin | Bırak | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-birak-wid` | Tek rutin | Bırak | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-birak-kut` | Tek rutin | Bırak | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-bitir-uyg` | Tek rutin | Bitir | Uygulama | Oturum kapanır VE iş tamamlanır; Geri al ikisini de döndürür | Yalnız oturum kapanıyor, rutin açık kalıyor | ! |
| `rutin-bitir-bil` | Tek rutin | Bitir | Bildirim | Uygulamadakiyle aynı: oturum kapanır VE iş tamamlanır | Yalnız oturum kapanıyor, iş açık kalıyor | ! |
| `rutin-bitir-wid` | Tek rutin | Bitir | Widget | ✓ ya da «Bitir»: oturum kapanır VE iş tamamlanır | ✓ yok; «Bitir» rutini tamamlamıyor | ! |
| `rutin-bitir-kut` | Tek rutin | Bitir | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-atla-uyg` | Tek rutin | Atla | Uygulama | Açık oturum aynı işlemde kapanır; iş atlanır | Rutini atlayan düğme yok; atlanan kayıt Bugün'den kayboluyor | ! |
| `rutin-atla-bil` | Tek rutin | Atla | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-atla-wid` | Tek rutin | Atla | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-atla-kut` | Tek rutin | Atla | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-ertele-uyg` | Tek rutin | Ertele | Uygulama | Yok: rutin ertelenmez, «Bugün atla» vardır | Yok | = |
| `rutin-ertele-bil` | Tek rutin | Ertele | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-ertele-wid` | Tek rutin | Ertele | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-ertele-kut` | Tek rutin | Ertele | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-gerial-uyg` | Tek rutin | Geri al | Uygulama | Bütün değerler (iş, oturum, ilerleme) eski hâline döner | İş dönüyor, oturum dönmüyor | ! |
| `rutin-gerial-bil` | Tek rutin | Geri al | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-gerial-wid` | Tek rutin | Geri al | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-gerial-kut` | Tek rutin | Geri al | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-sil-uyg` | Tek rutin | Sil | Uygulama | Açık oturum kapanır; iş çöp kutusuna gider, Geri al döndürür | Çöpe gidiyor ama oturum açık kalıyor | ! |
| `rutin-sil-bil` | Tek rutin | Sil | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-sil-wid` | Tek rutin | Sil | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `rutin-sil-kut` | Tek rutin | Sil | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-baslat-uyg` | Adımlı rutin | Başlat | Uygulama | Tek oturum başlar, çalışan başka oturum duraklar | Rutin değil, tek tek adımlar için oturum açılıyor; koşu ekranının kendi sayacı ayrıca işliyor | ! |
| `adimli-baslat-bil` | Adımlı rutin | Başlat | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-baslat-wid` | Adımlı rutin | Başlat | Widget | ▶ işin oturumunu başlatır | Yok; liste yalnız görevleri gösteriyor | ! |
| `adimli-baslat-kut` | Adımlı rutin | Başlat | Kutucuk | Sayaç yokken dokunmak «Şimdi ne yapsam?» açar | Çalışıyor | = |
| `adimli-duraklat-uyg` | Adımlı rutin | Duraklat | Uygulama | Süre donar, oturum açık kalır | Oturum duruyor, ekrandaki adım sayacı durmuyor | ! |
| `adimli-duraklat-bil` | Adımlı rutin | Duraklat | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `adimli-duraklat-wid` | Adımlı rutin | Duraklat | Widget | Hemen durur, gerçek kalan süre görünür | Duruyor ama 00:00 görünüyor, diğer widget'lar yenilenmiyor | ! |
| `adimli-duraklat-kut` | Adımlı rutin | Duraklat | Kutucuk | Çalışırken dokunmak duraklatır | Çalışıyor | = |
| `adimli-devam-uyg` | Adımlı rutin | Devam | Uygulama | Aynı oturum kaldığı süreden sürer | Adım sayacı ekrandan çıkınca sıfırlanıyor | ! |
| `adimli-devam-bil` | Adımlı rutin | Devam | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `adimli-devam-wid` | Adımlı rutin | Devam | Widget | Hemen sürer | Çalışıyor, diğer widget'lar yenilenmiyor | ! |
| `adimli-devam-kut` | Adımlı rutin | Devam | Kutucuk | Duraklatılmışken dokunmak sürdürür | Çalışıyor | = |
| `adimli-bastan-uyg` | Adımlı rutin | Baştan | Uygulama | Oturum sayılmaz, adım ilerlemesi sıfırlanır, sıfırdan başlar | Yok | ! |
| `adimli-bastan-bil` | Adımlı rutin | Baştan | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-bastan-wid` | Adımlı rutin | Baştan | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-bastan-kut` | Adımlı rutin | Baştan | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-birak-uyg` | Adımlı rutin | Bırak | Uygulama | Süre kaydedilir (1 dk altı atılır), iş açık kalır; Geri al oturumu açar | Yok (`TimerService.cancel` hiçbir ekrandan çağrılmıyor) | ! |
| `adimli-birak-bil` | Adımlı rutin | Bırak | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-birak-wid` | Adımlı rutin | Bırak | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-birak-kut` | Adımlı rutin | Bırak | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-bitir-uyg` | Adımlı rutin | Bitir | Uygulama | Oturum kapanır VE iş tamamlanır; Geri al ikisini de döndürür | Adım oturumu kapanıyor; biten koşu geri açılamıyor | ! |
| `adimli-bitir-bil` | Adımlı rutin | Bitir | Bildirim | Uygulamadakiyle aynı: oturum kapanır VE iş tamamlanır | Yalnız oturum kapanıyor, iş açık kalıyor | ! |
| `adimli-bitir-wid` | Adımlı rutin | Bitir | Widget | ✓ ya da «Bitir»: oturum kapanır VE iş tamamlanır | ✓ yok; «Bitir» rutini tamamlamıyor | ! |
| `adimli-bitir-kut` | Adımlı rutin | Bitir | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-atla-uyg` | Adımlı rutin | Atla | Uygulama | Açık oturum aynı işlemde kapanır; iş atlanır | Rutini atlayan düğme yok; atlanan kayıt Bugün'den kayboluyor | ! |
| `adimli-atla-bil` | Adımlı rutin | Atla | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-atla-wid` | Adımlı rutin | Atla | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-atla-kut` | Adımlı rutin | Atla | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-ertele-uyg` | Adımlı rutin | Ertele | Uygulama | Yok: rutin ertelenmez, «Bugün atla» vardır | Yok | = |
| `adimli-ertele-bil` | Adımlı rutin | Ertele | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-ertele-wid` | Adımlı rutin | Ertele | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-ertele-kut` | Adımlı rutin | Ertele | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-gerial-uyg` | Adımlı rutin | Geri al | Uygulama | Bütün değerler (iş, oturum, ilerleme) eski hâline döner | Satırdan geri açılamıyor (`onToggle` null) | ! |
| `adimli-gerial-bil` | Adımlı rutin | Geri al | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-gerial-wid` | Adımlı rutin | Geri al | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-gerial-kut` | Adımlı rutin | Geri al | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-sil-uyg` | Adımlı rutin | Sil | Uygulama | Açık oturum kapanır; iş çöp kutusuna gider, Geri al döndürür | Çöpe gidiyor ama oturum açık kalıyor | ! |
| `adimli-sil-bil` | Adımlı rutin | Sil | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-sil-wid` | Adımlı rutin | Sil | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `adimli-sil-kut` | Adımlı rutin | Sil | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-baslat-uyg` | Kontrol | Başlat | Uygulama | Tek oturum başlar, çalışan başka oturum duraklar | Kontrolde ▶ yok | ! |
| `kontrol-baslat-bil` | Kontrol | Başlat | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-baslat-wid` | Kontrol | Başlat | Widget | ▶ işin oturumunu başlatır | Yok; liste yalnız görevleri gösteriyor | ! |
| `kontrol-baslat-kut` | Kontrol | Başlat | Kutucuk | Sayaç yokken dokunmak «Şimdi ne yapsam?» açar | Çalışıyor | = |
| `kontrol-duraklat-uyg` | Kontrol | Duraklat | Uygulama | Süre donar, oturum açık kalır | Çalışıyor | = |
| `kontrol-duraklat-bil` | Kontrol | Duraklat | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `kontrol-duraklat-wid` | Kontrol | Duraklat | Widget | Hemen durur, gerçek kalan süre görünür | Duruyor ama 00:00 görünüyor, diğer widget'lar yenilenmiyor | ! |
| `kontrol-duraklat-kut` | Kontrol | Duraklat | Kutucuk | Çalışırken dokunmak duraklatır | Çalışıyor | = |
| `kontrol-devam-uyg` | Kontrol | Devam | Uygulama | Aynı oturum kaldığı süreden sürer | Çalışıyor | = |
| `kontrol-devam-bil` | Kontrol | Devam | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `kontrol-devam-wid` | Kontrol | Devam | Widget | Hemen sürer | Çalışıyor, diğer widget'lar yenilenmiyor | ! |
| `kontrol-devam-kut` | Kontrol | Devam | Kutucuk | Duraklatılmışken dokunmak sürdürür | Çalışıyor | = |
| `kontrol-bastan-uyg` | Kontrol | Baştan | Uygulama | O anki oturum sayılmaz, aynı iş sıfırdan başlar; Geri al eskisini döndürür | Yok | ! |
| `kontrol-bastan-bil` | Kontrol | Baştan | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-bastan-wid` | Kontrol | Baştan | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-bastan-kut` | Kontrol | Baştan | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-birak-uyg` | Kontrol | Bırak | Uygulama | Süre kaydedilir (1 dk altı atılır), iş açık kalır; Geri al oturumu açar | Yok (`TimerService.cancel` hiçbir ekrandan çağrılmıyor) | ! |
| `kontrol-birak-bil` | Kontrol | Bırak | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-birak-wid` | Kontrol | Bırak | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-birak-kut` | Kontrol | Bırak | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-bitir-uyg` | Kontrol | Bitir | Uygulama | Oturum kapanır VE iş tamamlanır; Geri al ikisini de döndürür | Yalnız oturum kapanıyor, rutin açık kalıyor | ! |
| `kontrol-bitir-bil` | Kontrol | Bitir | Bildirim | Uygulamadakiyle aynı: oturum kapanır VE iş tamamlanır | Yalnız oturum kapanıyor, iş açık kalıyor | ! |
| `kontrol-bitir-wid` | Kontrol | Bitir | Widget | ✓ ya da «Bitir»: oturum kapanır VE iş tamamlanır | ✓ yok; «Bitir» rutini tamamlamıyor | ! |
| `kontrol-bitir-kut` | Kontrol | Bitir | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-atla-uyg` | Kontrol | Atla | Uygulama | Açık oturum aynı işlemde kapanır; iş atlanır | Yalnız «Gerek yok» var | ! |
| `kontrol-atla-bil` | Kontrol | Atla | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-atla-wid` | Kontrol | Atla | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-atla-kut` | Kontrol | Atla | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-ertele-uyg` | Kontrol | Ertele | Uygulama | Yok: rutin ertelenmez, «Bugün atla» vardır | Yok | = |
| `kontrol-ertele-bil` | Kontrol | Ertele | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-ertele-wid` | Kontrol | Ertele | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-ertele-kut` | Kontrol | Ertele | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-gerial-uyg` | Kontrol | Geri al | Uygulama | Bütün değerler (iş, oturum, ilerleme) eski hâline döner | İş dönüyor, oturum dönmüyor | ! |
| `kontrol-gerial-bil` | Kontrol | Geri al | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-gerial-wid` | Kontrol | Geri al | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-gerial-kut` | Kontrol | Geri al | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-sil-uyg` | Kontrol | Sil | Uygulama | Açık oturum kapanır; iş çöp kutusuna gider, Geri al döndürür | Çöpe gidiyor ama oturum açık kalıyor | ! |
| `kontrol-sil-bil` | Kontrol | Sil | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-sil-wid` | Kontrol | Sil | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `kontrol-sil-kut` | Kontrol | Sil | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-baslat-uyg` | Spor | Başlat | Uygulama | Tek oturum başlar, çalışan başka oturum duraklar | Rutin değil, tek tek adımlar için oturum açılıyor; koşu ekranının kendi sayacı ayrıca işliyor | ! |
| `spor-baslat-bil` | Spor | Başlat | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-baslat-wid` | Spor | Başlat | Widget | ▶ işin oturumunu başlatır | Yok; liste yalnız görevleri gösteriyor | ! |
| `spor-baslat-kut` | Spor | Başlat | Kutucuk | Sayaç yokken dokunmak «Şimdi ne yapsam?» açar | Çalışıyor | = |
| `spor-duraklat-uyg` | Spor | Duraklat | Uygulama | Süre donar, oturum açık kalır | Oturum duruyor, ekrandaki adım sayacı durmuyor | ! |
| `spor-duraklat-bil` | Spor | Duraklat | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `spor-duraklat-wid` | Spor | Duraklat | Widget | Hemen durur, gerçek kalan süre görünür | Duruyor ama 00:00 görünüyor, diğer widget'lar yenilenmiyor | ! |
| `spor-duraklat-kut` | Spor | Duraklat | Kutucuk | Çalışırken dokunmak duraklatır | Çalışıyor | = |
| `spor-devam-uyg` | Spor | Devam | Uygulama | Aynı oturum kaldığı süreden sürer | Adım sayacı ekrandan çıkınca sıfırlanıyor | ! |
| `spor-devam-bil` | Spor | Devam | Bildirim | Uygulamadakiyle aynı | Çalışıyor | = |
| `spor-devam-wid` | Spor | Devam | Widget | Hemen sürer | Çalışıyor, diğer widget'lar yenilenmiyor | ! |
| `spor-devam-kut` | Spor | Devam | Kutucuk | Duraklatılmışken dokunmak sürdürür | Çalışıyor | = |
| `spor-bastan-uyg` | Spor | Baştan | Uygulama | Oturum sayılmaz, adım ilerlemesi sıfırlanır, sıfırdan başlar | Yok | ! |
| `spor-bastan-bil` | Spor | Baştan | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-bastan-wid` | Spor | Baştan | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-bastan-kut` | Spor | Baştan | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-birak-uyg` | Spor | Bırak | Uygulama | Süre kaydedilir (1 dk altı atılır), iş açık kalır; Geri al oturumu açar | Yok (`TimerService.cancel` hiçbir ekrandan çağrılmıyor) | ! |
| `spor-birak-bil` | Spor | Bırak | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-birak-wid` | Spor | Bırak | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-birak-kut` | Spor | Bırak | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-bitir-uyg` | Spor | Bitir | Uygulama | Oturum kapanır VE iş tamamlanır; Geri al ikisini de döndürür | Adım oturumu kapanıyor; biten koşu geri açılamıyor | ! |
| `spor-bitir-bil` | Spor | Bitir | Bildirim | Uygulamadakiyle aynı: oturum kapanır VE iş tamamlanır | Yalnız oturum kapanıyor, iş açık kalıyor | ! |
| `spor-bitir-wid` | Spor | Bitir | Widget | ✓ ya da «Bitir»: oturum kapanır VE iş tamamlanır | ✓ yok; «Bitir» rutini tamamlamıyor | ! |
| `spor-bitir-kut` | Spor | Bitir | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-atla-uyg` | Spor | Atla | Uygulama | Açık oturum aynı işlemde kapanır; iş atlanır | Rutini atlayan düğme yok; atlanan kayıt Bugün'den kayboluyor | ! |
| `spor-atla-bil` | Spor | Atla | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-atla-wid` | Spor | Atla | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-atla-kut` | Spor | Atla | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-ertele-uyg` | Spor | Ertele | Uygulama | Yok: rutin ertelenmez, «Bugün atla» vardır | Yok | = |
| `spor-ertele-bil` | Spor | Ertele | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-ertele-wid` | Spor | Ertele | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-ertele-kut` | Spor | Ertele | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-gerial-uyg` | Spor | Geri al | Uygulama | Bütün değerler (iş, oturum, ilerleme) eski hâline döner | Satırdan geri açılamıyor (`onToggle` null) | ! |
| `spor-gerial-bil` | Spor | Geri al | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-gerial-wid` | Spor | Geri al | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-gerial-kut` | Spor | Geri al | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-sil-uyg` | Spor | Sil | Uygulama | Açık oturum kapanır; iş çöp kutusuna gider, Geri al döndürür | Çöpe gidiyor ama oturum açık kalıyor | ! |
| `spor-sil-bil` | Spor | Sil | Bildirim | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-sil-wid` | Spor | Sil | Widget | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |
| `spor-sil-kut` | Spor | Sil | Kutucuk | Yok: yüzeyde bu düğme yok, bilinmeyen eylem hiçbir şeyi değiştirmez | Yok | = |

Toplam 240 hücre, 74 tanesi düzeltildi.

## 3. Zaman ve süreç olayları

| Test | Durum | Beklenen | Şu an (DNT-34 öncesi) | |
|---|---|---|---|---|
| `gun-sinir-calisan` | Çalışan oturum gün sınırını geçer | Çalışmaya devam eder, başladığı güne yazılır | Çalışıyor | = |
| `gun-sinir-duraklatilmis` | Duraklatılmış oturum önceki günden kalır | Gün kapanışında biter, süresi kaydedilir | Açık kalıyor | ! |
| `gun-sinir-rutinsiz` | Hiç rutin yokken gün kapanır | Yine de eski oturumlar kapanır | Gün kapanışı erken dönüyor | ! |
| `gun-sinir-rutin-bitir` | Gece yarısından sonra dünkü rutin oturumu bitirilir | Oturumun günü tamamlanır, bugün değil | Hiçbir gün tamamlanmıyor | ! |
| `gun-sinir-butce` | Ekran açıkken gün değişir | Kalan süre yeni günün planından hesaplanır | Değişen veri olmadan yenilenmiyor | ! |
| `oldur-calisan` | Uygulama öldürülür, sayaç çalışıyordu | Süre zaman damgasından doğru gelir | Çalışıyor | = |
| `oldur-adimli` | Adımlı rutin sırasında uygulama öldürülür | Adım ve adım süresi kaldığı yerden sürer | Adım süresi sıfırlanıyor | ! |
| `oldur-widget` | Uygulama kapalıyken widget/bildirim işlemi | Aynı servisten geçer, tüm widget'lar yenilenir | Bildirim işlemi widget'ı yenilemiyor | ! |
| `yeniden-baslat-calisan` | Telefon yeniden başlar | Bildirim ve alarmlar geri kurulur, süre doğru | Çalışıyor (DNT-33) | = |
| `yeniden-baslat-adimli` | Adımlı rutin sırasında yeniden başlar | Adım süresi bozulmaz | Sıfırlanıyor | ! |
| `saat-geri` | Saat geri alınır | Çalışılan süre eksiye düşmez, kalan artmaz | Süre 0'a kırpılıyor | = |
| `saat-ileri` | Saat ileri alınır | Kalan 0'ın altına düşmez, gün sonu uyarısı güncellenir | Bütçe saate bakmıyor | ! |
| `acilis-temizlik` | Hedefi kapalı ya da silinmiş eski açık oturum | Açılışta bir kez temizlenir, süresi kaydedilir | Sonsuza dek açık | ! |

## 4. Denetimde bulunan ek hatalar
Hepsi bu koşuda düzeltildi.

| Test | Hata |
|---|---|
| `ek-gunluk-adim` | Adımlı rutinin süresi, o gün geçerli olmayan adımları da topluyor (`routineMinutes` gün maskesine bakmıyor) |
| `ek-adimli-plan` | Adımlı rutin için başlatılan oturumun süresi adımların toplamı değil, varsayılan 25 dk |
| `ek-oneri-tek-rutin` | «Şimdi ne yapsam?» tek rutinde «Başla» denince adımlı koşu ekranını açıyor: «bulunamadı» |
| `ek-istek-kodu` | Durum ve zamanlayıcı widget'ları aynı `PendingIntent` kodunu (45) kullanıyor |
| `ek-devir-oturum` | Devir ekranında taşınan ya da bırakılan işin oturumu açık kalıyor |
| `ek-proje-sil` | Proje silinince görevlerinin açık oturumu kalıyor |
| `ek-devreden-kapanan` | Devreden (dünden kalan) rutin bugün yapılsa ya da atlansa da yarın yine geliyor |
| `ek-haftalik-kapanan` | «Haftada N kez» rutin bugün kapanınca Bugün'den tamamen kayboluyor, geri açılamıyor |

**Baştan sona kontrolde (G) bulunanlar**, hepsi düzeltildi:
- Düzenleme sayfasında iş ileri bir güne alınınca çalışan sayacı açık kalıyordu (`ek-devir-oturum` bunu da sınar).
- Gelişmiş ayarlardaki arama «Örnek verileri sil» satırını bulmuyordu (`onboarding_test.dart`).
- Uygulama süreci ölüyken bildirime ya da bağlantıya dokununca istenen sayfa yerine Bugün açılıyordu: bağlantı, uygulama daha açılırken geliyor ve kayboluyordu (`early_link_test.dart`; cihazda önce 3/3 yanlış, sonra 3/3 doğru).
- Eski yedek yüklenince yedekteki bayat sayaçlar uygulama yeniden açılana kadar çalışır görünüyordu (`backup_screen_test.dart`).
