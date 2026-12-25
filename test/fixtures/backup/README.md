# Yedek fixture'ları (DNT-33)

- `backup_schema_v8.zip` — yedeklemenin ilk sürümünün (1.11, commit `2f1f381`, şema 8, yedek biçimi 1) **kendi koduyla** alınmış gerçek yedek. O commit'in ayrı bir çalışma kopyasında, o sürümün `test/core/backup/backup_test.dart` içindeki `_Device.fill` verisine ek olarak bir havuz projesi, tamamlanmış bir görev, bir kontrol rutini ve ikinci kontrol listesi maddesiyle üretildi (`BackupService.create`). `test/durability/backup_cycle_test.dart` bunun bugünkü sürüme sorunsuz yüklendiğini doğrular.
- `backup_schema_v14.zip` — DNT-34 öncesi son sürümün (commit `70ad284`, şema 14) **kendi koduyla** alınmış gerçek yedek: `seedRealistic` verisi + tamamlanmış ama sayacı açık kalmış bir görev, adım oturumu açık bir zincir rutin, sonradan arayüzden kalkan iki ayar ve bilerek seçilmiş «Orta» oyunlaştırma.
- Fixture değiştirilmez; yeni bir şema sürümü için gerekirse aynı yöntemle yeni dosya eklenir.
