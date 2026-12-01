# timer_notification spike (ROADMAP 0.2.1–0.2.5)

Kanıt kodu; sonuçlar `docs/DECISIONS.md` §8'de. Faz 1.8'de gerçek koda taşınınca silinir.

Bu klasörden (emülatör açıkken):
- `patrol test -t integration_test/spike_test.dart --device emulator-5554` — izin, 3 eylem + arka plan DB yazma, Live Update düşme yolu, kesin alarm
- aynı komut `--device <36.1> --dart-define=EXPECT_PROMOTED=true` ile `task_flow_telefon_36_1`'de — Live Update terfisi (DNT-3)
- `flutter build apk --debug && bash tool/closed_app_check.sh` — süreç ölüyken eyleme gerçek dokunuş → DB
- `bash tool/boot_check.sh` — yeniden başlatma sonrası süreğen bildirim + alarm (emülatörü yeniden başlatır)
