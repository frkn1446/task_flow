# task_flow — Başlangıç

Kurulum ve çalışma döngüsünün tamamı bir üst klasördeki **`..\KURULUM_REHBERI.md`** dosyasındadır. Betikler `..\kurulum\` altındadır; araçlar `..\araclar\` altına, sisteme dokunmadan kurulur. Paket klasörü diskte nerede olursa olsun bu göreli yollar geçerlidir.

İlk kurulum: `..\kurulum\1_KURULUM.cmd` → çıkan raporu task_flow denetçi sohbetine yapıştır.

Çalışma döngüsü:
1. `..\kurulum\4_*.cmd` (başlatma betiği) ile uygulayıcıyı aç.
2. Uygulayıcı alt fazı bitirip **RAPOR** bloğunu yazar ve durur.
3. RAPOR'u denetçiye yapıştır; denetçi bir sonraki komutu verir.
4. Uygulayıcı oturumunda `/clear` yaz, denetçinin komutunu yapıştır → 2. adıma dön.
