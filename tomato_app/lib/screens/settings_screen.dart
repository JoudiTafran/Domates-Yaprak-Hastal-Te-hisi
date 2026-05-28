import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  final void Function(Locale) onLocaleChanged;

  const SettingsScreen({super.key, required this.onLocaleChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();
  bool _isSaving = false;
  bool _isPinging = false;
  bool? _pingResult;

  @override
  void initState() {
    super.initState();
    _loadUrl();
  }

  Future<void> _loadUrl() async {
    final url = await ApiService.getBaseUrl();
    _urlController.text = url;
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await ApiService.setBaseUrl(_urlController.text.trim());
    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved!'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  Future<void> _ping() async {
    setState(() {
      _isPinging = true;
      _pingResult = null;
    });
    await ApiService.setBaseUrl(_urlController.text.trim());
    final ok = await ApiService.ping();
    setState(() {
      _isPinging = false;
      _pingResult = ok;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.settings)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          // Language section
          _SectionHeader(title: loc.language, icon: Icons.language),
          const Gap(12),
          _LanguageOption(
            label: 'English',
            flag: '🇬🇧',
            isSelected: !loc.isTurkish,
            onTap: () => widget.onLocaleChanged(const Locale('en')),
          ),
          const Gap(10),
          _LanguageOption(
            label: 'Türkçe',
            flag: '🇹🇷',
            isSelected: loc.isTurkish,
            onTap: () => widget.onLocaleChanged(const Locale('tr')),
          ),
          const Gap(28),

          // Backend URL section
          _SectionHeader(title: loc.backendUrl, icon: Icons.dns_outlined),
          const Gap(12),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: TextField(
              controller: _urlController,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'http://10.0.2.2:8000',
                hintStyle: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(color: AppTheme.textMuted),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
                prefixIcon: const Icon(Icons.link, color: AppTheme.textMuted),
              ),
            ),
          ),
          const Gap(8),
          Text(
            loc.isTurkish
                ? '• Android emülatör için: http://10.0.2.2:8000\n• Gerçek cihaz için: bilgisayarınızın IP adresi\n  örn: http://192.168.1.100:8000'
                : '• Android emulator: http://10.0.2.2:8000\n• Real device: your computer\'s local IP\n  e.g. http://192.168.1.100:8000',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.textMuted, fontSize: 12),
          ),
          const Gap(16),

          // Ping + Save buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPinging ? null : _ping,
                  icon: _isPinging
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _pingResult == null
                              ? Icons.network_check_rounded
                              : _pingResult!
                                  ? Icons.check_circle_outline
                                  : Icons.error_outline,
                          size: 18,
                          color: _pingResult == null
                              ? AppTheme.primary
                              : _pingResult!
                                  ? AppTheme.success
                                  : AppTheme.error,
                        ),
                  label: Text(
                    _pingResult == null
                        ? (loc.isTurkish ? 'Bağlantı Test Et' : 'Test Connection')
                        : _pingResult!
                            ? (loc.isTurkish ? 'Bağlandı!' : 'Connected!')
                            : (loc.isTurkish ? 'Bağlanamadı' : 'Failed'),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _pingResult == null
                        ? AppTheme.primary
                        : _pingResult!
                            ? AppTheme.success
                            : AppTheme.error,
                    side: BorderSide(
                      color: _pingResult == null
                          ? AppTheme.primary
                          : _pingResult!
                              ? AppTheme.success
                              : AppTheme.error,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined, size: 18),
                  label: Text(loc.saveSettings),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
          const Gap(28),

          // Model Info section
          _SectionHeader(title: loc.modelInfo, icon: Icons.model_training),
          const Gap(12),
          _InfoTile(label: loc.isTurkish ? 'Model' : 'Model', value: 'MobileNetV3-Small'),
          _InfoTile(label: loc.accuracy, value: '96.74%'),
          _InfoTile(label: loc.classes, value: '7 (6 diseases + healthy)'),
          _InfoTile(label: loc.isTurkish ? 'XAI Yöntemi' : 'XAI Method', value: 'Grad-CAM'),
          _InfoTile(label: loc.isTurkish ? 'Veri Seti' : 'Dataset', value: 'PlantVillage (10,754 images)'),
          const Gap(28),

          // About
          _SectionHeader(title: loc.aboutApp, icon: Icons.info_outline),
          const Gap(12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Text(
              loc.isTurkish
                  ? 'Bu uygulama, MobileNetV3-Small tabanlı derin öğrenme modeli ile domates yaprağı hastalıklarını tespit eder. Grad-CAM ile modelin kararları görsel olarak açıklanır ve JSON tabanlı bir bilgi tabanından tedavi önerileri sunulur.\n\nSakarya Üniversitesi — 2025-2026'
                  : 'This app detects tomato leaf diseases using a MobileNetV3-Small deep learning model. Decisions are visually explained via Grad-CAM and treatment recommendations are provided from a JSON knowledge base.\n\nSakarya University — 2025-2026',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Gap(40),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Flexible(child: Text(title, style: Theme.of(context).textTheme.titleLarge,
          softWrap: true, overflow: TextOverflow.visible)),
      ],
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final String flag;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.label,
    required this.flag,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primary.withOpacity(0.08)
              : AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium,
              softWrap: true, overflow: TextOverflow.visible)),
            const SizedBox(width: 8),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppTheme.primary, size: 22),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppTheme.textMuted),
                softWrap: true, overflow: TextOverflow.visible)),
            const SizedBox(width: 8),
            Flexible(child: Text(value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.primary,
                    ),
                textAlign: TextAlign.end,
                softWrap: true, overflow: TextOverflow.visible)),
          ],
        ),
      ),
    );
  }
}
