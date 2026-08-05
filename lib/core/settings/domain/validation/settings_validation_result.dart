/// Result of a settings validation run.
///
/// Contains the overall validity plus any per-field error messages.
class SettingsValidationResult {
  final bool isValid;
  final Map<String, String> errors;

  const SettingsValidationResult({
    required this.isValid,
    this.errors = const {},
  });

  factory SettingsValidationResult.valid() =>
      const SettingsValidationResult(isValid: true);

  factory SettingsValidationResult.invalid(Map<String, String> errors) =>
      SettingsValidationResult(isValid: false, errors: errors);

  String? errorFor(String field) => errors[field];

  @override
  String toString() => isValid
      ? 'SettingsValidationResult.valid'
      : 'SettingsValidationResult.invalid($errors)';
}
