/// The five themes (DNT-6). [id] is the value stored in settings.
enum AppThemeId {
  sade('sade'),
  belge('belge'),
  gece('gece'),
  akis('akis'),
  pastel('pastel');

  new(this.id);

  final String id;

  /// The theme stored as [id]; unknown ids fall back to [sade].
  static AppThemeId fromId(String id) {
    for (final value in values) {
      if (value.id == id) return value;
    }
    return sade;
  }
}
