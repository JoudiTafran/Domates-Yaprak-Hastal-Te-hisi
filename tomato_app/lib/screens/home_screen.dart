import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:animate_do/animate_do.dart';
import 'package:gap/gap.dart';
import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/prediction_result.dart';
import 'analysis_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(Locale) onLocaleChanged;

  const HomeScreen({super.key, required this.onLocaleChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<ScanRecord> _recentScans = [];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (picked == null) return;

      if (!mounted) return;
      final result = await Navigator.push<ScanRecord>(
        context,
        MaterialPageRoute(
          builder: (_) => AnalysisScreen(
            imageFile: File(picked.path),
            onLocaleChanged: widget.onLocaleChanged,
          ),
        ),
      );
      if (result != null) {
        setState(() => _recentScans.insert(0, result));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context, loc)),
              SliverToBoxAdapter(child: _buildHeroSection(context, loc)),
              SliverToBoxAdapter(child: _buildActionButtons(context, loc)),
              SliverToBoxAdapter(child: _buildHowItWorks(context, loc)),
              if (_recentScans.isNotEmpty)
                SliverToBoxAdapter(child: _buildRecentScans(context, loc)),
              const SliverGap(32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations loc) {
    return FadeInDown(
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.eco, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Flexible(child: Text(
                  'TomatoAI',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.primaryDark,
                        fontWeight: FontWeight.w900,
                      ),
                )),
              ],
            )),
            // Language toggle
            GestureDetector(
              onTap: () {
                final currentLocale = Localizations.localeOf(context);
                final newLocale = currentLocale.languageCode == 'en'
                    ? const Locale('tr')
                    : const Locale('en');
                widget.onLocaleChanged(newLocale);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.language, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Flexible(child: Text(
                      loc.isTurkish ? 'TR → EN' : 'EN → TR',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                    )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, AppLocalizations loc) {
    return FadeInDown(
      delay: const Duration(milliseconds: 100),
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryDark,
                AppTheme.primary,
                AppTheme.primaryLight.withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                top: -10,
                child: Opacity(
                  opacity: 0.08,
                  child: Icon(
                    Icons.eco,
                    size: 120,
                    color: Colors.white,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'MobileNetV3 · Grad-CAM · XAI',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    loc.appTitle,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    loc.homeWelcome,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white.withOpacity(0.85),
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _StatChip(label: '7 Classes', icon: Icons.category),
                      const SizedBox(width: 8),
                      _StatChip(label: '96.74% Accuracy', icon: Icons.insights),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, AppLocalizations loc) {
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.camera_alt_rounded,
                label: loc.takePhoto,
                subtitle: loc.isTurkish ? 'Kamera' : 'Camera',
                gradient: AppTheme.primaryGradient,
                onTap: () => _pickImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ActionButton(
                icon: Icons.photo_library_rounded,
                label: loc.uploadImage,
                subtitle: loc.isTurkish ? 'Galeri' : 'Gallery',
                gradient: AppTheme.warmGradient,
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHowItWorks(BuildContext context, AppLocalizations loc) {
    final steps = [
      (Icons.camera_alt_outlined, loc.step1, loc.step1Desc),
      (Icons.psychology_outlined, loc.step2, loc.step2Desc),
      (Icons.bar_chart_rounded, loc.step3, loc.step3Desc),
    ];

    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      duration: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.howItWorks,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            ...steps.asMap().entries.map((e) {
              final i = e.key;
              final s = e.value;
              return _StepRow(
                number: i + 1,
                icon: s.$1,
                title: s.$2,
                desc: s.$3,
                isLast: i == steps.length - 1,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentScans(BuildContext context, AppLocalizations loc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(loc.recentScans,
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          ..._recentScans.take(3).map((scan) => _RecentScanTile(scan: scan)),
        ],
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _StatChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.9)),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withOpacity(0.95),
                  letterSpacing: 0.3,
                ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 12,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final String desc;
  final bool isLast;

  const _StepRow({
    required this.number,
    required this.icon,
    required this.title,
    required this.desc,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(icon, color: Colors.white, size: 18),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: AppTheme.primary.withOpacity(0.15),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 6, bottom: isLast ? 0 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context).textTheme.titleMedium,
                    softWrap: true,
                    overflow: TextOverflow.visible),
                const SizedBox(height: 2),
                Text(desc,
                    style: Theme.of(context).textTheme.bodyMedium,
                    softWrap: true,
                    overflow: TextOverflow.visible),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

extension on _StepRow {
  static const bool isLast = false;
}

class _RecentScanTile extends StatelessWidget {
  final ScanRecord scan;

  const _RecentScanTile({required this.scan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(scan.imagePath),
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 52,
                height: 52,
                color: AppTheme.borderLight,
                child: const Icon(Icons.image, color: AppTheme.textMuted),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scan.diseaseName,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '${(scan.confidence * 100).toStringAsFixed(1)}% confidence',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scan.isHealthy
                  ? AppTheme.success.withOpacity(0.1)
                  : AppTheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Icon(
              scan.isHealthy ? Icons.check_circle : Icons.warning_amber,
              size: 16,
              color: scan.isHealthy ? AppTheme.success : AppTheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
