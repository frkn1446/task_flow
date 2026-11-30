# task_flow — Başlangıç

Kurulum ve çalışma döngüsünün tamamı bir üst klasördeki **`..\KURULUM_REHBERI.md`** dosyasındadır. Betikler `..\kurulum\` altındadır; araçlar `..\araclar\` altına, sisteme dokunmadan kurulur. Paket klasörü diskte nerede olursa olsun bu göreli yollar geçerlidir.

İlk kurulum: `..\kurulum\1_KURULUM.cmd` → çıkan raporu claude.ai'deki task_flow sohbetine (denetçi) yapıştır.

Çalışma döngüsü:
1. `..\kurulum\4_CLAUDE_BASLAT.cmd` ile Claude Code'u aç.
2. Claude Code alt fazı bitirip **RAPOR** bloğunu yazar ve durur.
3. RAPOR'u denetçiye yapıştır; denetçi bir sonraki komutu verir.
4. Claude Code'da `/clear` yaz, denetçinin komutunu yapıştır → 2. adıma dön.
