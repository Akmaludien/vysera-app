import 'dart:convert';

import '../../domain/entities/app_settings.dart';

/// Serializes [AppSettings] to / from a JSON string.
///
/// The payload is a flat JSON object that starts from the legacy
/// `SettingsEntity.toJson()` fields and is extended with the Settings Core
/// fields, so exports remain parseable by older importers and vice versa.
class AppSettingsMapper {
  const AppSettingsMapper();

  String encode(AppSettings settings, {bool maskSecrets = false}) {
    final json = settings.toJson();
    if (maskSecrets && json['aiProviders'] is List) {
      final providers = (json['aiProviders'] as List)
          .map((e) => e is Map<String, dynamic> ? e : <String, dynamic>{})
          .toList();
      final masked = providers
          .map((e) => e['apiKey'] == null ? e : {...e, 'apiKey': null})
          .toList();
      json['aiProviders'] = masked;
    }
    return jsonEncode(json);
  }

  AppSettings decode(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Settings payload must be a JSON object.');
    }
    return AppSettings.fromJson(decoded);
  }
}
