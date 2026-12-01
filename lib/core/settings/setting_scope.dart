/// Whether a setting follows the user across devices (DATA_MODEL §7).
enum SettingScope {
  /// Shared between devices once sync exists (Faz 6).
  synced,

  /// Stays on this device (e.g. tile or widget behaviour).
  device,
}
