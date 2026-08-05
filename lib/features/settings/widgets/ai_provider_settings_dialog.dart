import 'package:flutter/material.dart';

import '../../../shared/shared.dart';
import '../models/settings_configuration_model.dart';

class AiProviderSettingsDialog extends StatefulWidget {
  final AiProviderSettingsModel initialValue;

  const AiProviderSettingsDialog({
    super.key,
    required this.initialValue,
  });

  static Future<AiProviderSettingsModel?> show(
    BuildContext context, {
    required AiProviderSettingsModel initialValue,
  }) {
    return showDialog<AiProviderSettingsModel>(
      context: context,
      builder: (_) => AiProviderSettingsDialog(initialValue: initialValue),
    );
  }

  @override
  State<AiProviderSettingsDialog> createState() =>
      _AiProviderSettingsDialogState();
}

class _AiProviderSettingsDialogState extends State<AiProviderSettingsDialog> {
  late AiProviderPreset _provider;
  late final TextEditingController _baseUrlController;
  late final TextEditingController _apiKeyController;
  late bool _enabled;
  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();
    _provider = widget.initialValue.provider;
    _baseUrlController =
        TextEditingController(text: widget.initialValue.baseUrl);
    _apiKeyController = TextEditingController(text: widget.initialValue.apiKey);
    _enabled = widget.initialValue.isEnabled;
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _save() {
    final baseUrl = _baseUrlController.text.trim();
    if (baseUrl.isEmpty || Uri.tryParse(baseUrl)?.hasScheme != true) {
      VyseraSnackbarService.show(
        context,
        message: 'Base URL harus berupa URL valid.',
      );
      return;
    }
    Navigator.of(context).pop(
      AiProviderSettingsModel(
        provider: _provider,
        baseUrl: baseUrl,
        apiKey: _apiKeyController.text.trim(),
        isEnabled: _enabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('AI Provider Configuration'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Konfigurasi BYO API Key ini hanya disimpan pada state Settings dan belum terhubung ke AI Runtime.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AiProviderPreset>(
                initialValue: _provider,
                decoration: const InputDecoration(
                  labelText: 'Provider',
                  border: OutlineInputBorder(),
                ),
                items: AiProviderPreset.values
                    .map((provider) => DropdownMenuItem(
                          value: provider,
                          child: Text(provider.label),
                        ))
                    .toList(),
                onChanged: (provider) {
                  if (provider == null) return;
                  setState(() {
                    _provider = provider;
                    if (provider.defaultBaseUrl.isNotEmpty) {
                      _baseUrlController.text = provider.defaultBaseUrl;
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _baseUrlController,
                decoration: const InputDecoration(
                  labelText: 'Base URL',
                  hintText: 'https://provider.example/v1',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _apiKeyController,
                obscureText: _obscureApiKey,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: 'API Key',
                  hintText: 'Masukkan API key pribadi',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _obscureApiKey
                        ? 'Tampilkan API key'
                        : 'Sembunyikan API key',
                    onPressed: () =>
                        setState(() => _obscureApiKey = !_obscureApiKey),
                    icon: Icon(_obscureApiKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Aktifkan konfigurasi'),
                subtitle: const Text(
                    'Tidak mengaktifkan atau mengubah model runtime.'),
                value: _enabled,
                onChanged: (value) => setState(() => _enabled = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan konfigurasi')),
      ],
    );
  }
}
