class DuaDisplaySettings {
  final bool showArabic;
  final bool showTransliteration;
  final bool showTranslation;

  const DuaDisplaySettings({
    this.showArabic = true,
    this.showTransliteration = true,
    this.showTranslation = true,
  });

  factory DuaDisplaySettings.fromJson(Map<String, dynamic> json) {
    return DuaDisplaySettings(
      showArabic: json['show_arabic'] as bool? ?? true,
      showTransliteration: json['show_transliteration'] as bool? ?? true,
      showTranslation: json['show_translation'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'show_arabic': showArabic,
      'show_transliteration': showTransliteration,
      'show_translation': showTranslation,
    };
  }

  DuaDisplaySettings copyWith({
    bool? showArabic,
    bool? showTransliteration,
    bool? showTranslation,
  }) {
    return DuaDisplaySettings(
      showArabic: showArabic ?? this.showArabic,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showTranslation: showTranslation ?? this.showTranslation,
    );
  }
}
