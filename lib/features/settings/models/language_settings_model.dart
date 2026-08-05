/// Supported Language Options for Vysera Workspace
enum VyseraLanguage {
  indonesian(code: 'id', label: 'Bahasa Indonesia', flagEmoji: '🇮🇩'),
  english(code: 'en', label: 'English (US)', flagEmoji: '🇺🇸'),
  systemDefault(code: 'system', label: 'Sistem (Otomatis)', flagEmoji: '🌐');

  final String code;
  final String label;
  final String flagEmoji;

  const VyseraLanguage({
    required this.code,
    required this.label,
    required this.flagEmoji,
  });
}

/// Date Format Presets for Localization Foundation
enum VyseraDateFormat {
  dmy(pattern: 'dd/MM/yyyy', label: 'DD/MM/YYYY (25/12/2026)'),
  ymd(pattern: 'yyyy-MM-dd', label: 'YYYY-MM-DD (2026-12-25)'),
  mdy(pattern: 'MM/dd/yyyy', label: 'MM/DD/YYYY (12/25/2026)');

  final String pattern;
  final String label;

  const VyseraDateFormat({
    required this.pattern,
    required this.label,
  });
}

/// Independent Model for Language & Localization Settings Foundation
class LanguageSettingsModel {
  final VyseraLanguage language;
  final VyseraDateFormat dateFormat;
  final bool is24HourTime;
  final int firstDayOfWeek; // 1 = Monday, 7 = Sunday

  const LanguageSettingsModel({
    this.language = VyseraLanguage.indonesian,
    this.dateFormat = VyseraDateFormat.dmy,
    this.is24HourTime = true,
    this.firstDayOfWeek = 1,
  });

  LanguageSettingsModel copyWith({
    VyseraLanguage? language,
    VyseraDateFormat? dateFormat,
    bool? is24HourTime,
    int? firstDayOfWeek,
  }) {
    return LanguageSettingsModel(
      language: language ?? this.language,
      dateFormat: dateFormat ?? this.dateFormat,
      is24HourTime: is24HourTime ?? this.is24HourTime,
      firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
    );
  }

  Map<String, dynamic> toJson() => {
        'language': language.name,
        'dateFormat': dateFormat.name,
        'is24HourTime': is24HourTime,
        'firstDayOfWeek': firstDayOfWeek,
      };

  factory LanguageSettingsModel.fromJson(Map<String, dynamic> json) {
    return LanguageSettingsModel(
      language: VyseraLanguage.values.firstWhere(
        (e) => e.name == json['language'],
        orElse: () => VyseraLanguage.indonesian,
      ),
      dateFormat: VyseraDateFormat.values.firstWhere(
        (e) => e.name == json['dateFormat'],
        orElse: () => VyseraDateFormat.dmy,
      ),
      is24HourTime: json['is24HourTime'] as bool? ?? true,
      firstDayOfWeek: json['firstDayOfWeek'] as int? ?? 1,
    );
  }
}
