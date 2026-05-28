import 'dart:io';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/prediction_result.dart';
import '../services/api_service.dart';
import 'results_screen.dart';

class AnalysisScreen extends StatefulWidget {
  final File imageFile;
  final void Function(Locale) onLocaleChanged;

  const AnalysisScreen({
    super.key,
    required this.imageFile,
    required this.onLocaleChanged,
  });

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  late File _currentImage;
  bool _isAnalyzing = false;
  String? _errorMessage;
  bool _isNotLeaf = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _currentImage = widget.imageFile;
  }

  Future<void> _changeImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (picked != null) {
      setState(() {
        _currentImage = File(picked.path);
        _errorMessage = null;
      });
    }
  }

  Future<void> _analyze() async {
    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiService.analyze(_currentImage);
      if (!mounted) return;

      final scanRecord = ScanRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: _currentImage.path,
        diseaseName: result.displayName,
        confidence: result.confidence,
        timestamp: DateTime.now(),
        isHealthy: result.diseaseInfo.isHealthy,
      );

      final returned = await Navigator.push<ScanRecord>(
        context,
        MaterialPageRoute(
          builder: (_) => ResultsScreen(
            result: result,
            originalImageFile: _currentImage,
            scanRecord: scanRecord,
            onLocaleChanged: widget.onLocaleChanged,
          ),
        ),
      );
      if (mounted) Navigator.pop(context, returned ?? scanRecord);
    } on ApiException catch (e) {
      setState(() {
        _isAnalyzing = false;
        // Show user-friendly message for OOD rejection
        final msg = e.message;
        if (msg.contains('does not appear to contain') || 
            msg.contains('cannot confidently identify')) {
          // Translate OOD messages based on locale
          final loc = AppLocalizations.of(context);
          _errorMessage = loc.isTurkish
              ? (msg.contains('does not appear')
                  ? 'Bu görüntü bir domates yaprağı içermiyor gibi görünüyor. Lütfen domates yaprağının net bir fotoğrafını çekin.'
                  : 'Model bu görüntüde domates yaprağı hastalığını güvenle tespit edemiyor. Lütfen daha net bir yaprak fotoğrafı kullanın.')
              : msg;
          _isNotLeaf = true;
        } else {
          _errorMessage = msg;
          _isNotLeaf = false;
        }
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _errorMessage = e.toString();
        _isNotLeaf = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(loc.analyzeButton),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Language switch in app bar
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                final current = Localizations.localeOf(context);
                widget.onLocaleChanged(
                  current.languageCode == 'en'
                      ? const Locale('tr')
                      : const Locale('en'),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  loc.isTurkish ? 'TR' : 'EN',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isAnalyzing
          ? _buildAnalyzingState(context, loc)
          : _buildReadyState(context, loc),
    );
  }

  Widget _buildAnalyzingState(BuildContext context, AppLocalizations loc) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated spinner
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              ),
            ),
            const Gap(28),
            Text(
              loc.analyzing,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const Gap(10),
            Text(
              loc.analyzingDesc,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppTheme.textMuted),
              textAlign: TextAlign.center,
            ),
            const Gap(32),
            // Steps
            ...[
              (Icons.remove_red_eye_outlined, loc.isTurkish ? 'Görüntü önişleme...' : 'Preprocessing image...'),
              (Icons.psychology_outlined, loc.isTurkish ? 'Model çıkarımı...' : 'Running model inference...'),
              (Icons.map_outlined, loc.isTurkish ? 'Grad-CAM oluşturuluyor...' : 'Generating Grad-CAM...'),
            ].asMap().entries.map((e) {
              return Pulse(
                delay: Duration(milliseconds: e.key * 200),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(e.value.$1,
                          size: 16, color: AppTheme.primary.withOpacity(0.7)),
                      const SizedBox(width: 8),
                      Text(
                        e.value.$2,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildReadyState(BuildContext context, AppLocalizations loc) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeIn(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.file(
                  _currentImage,
                  height: 280,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const Gap(16),
          // Image info chip
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.success.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      size: 16, color: AppTheme.success),
                  const SizedBox(width: 8),
                  Flexible(child: Text(
                    loc.imageSelected,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.success,
                          fontWeight: FontWeight.w600,
                        ),
                  )),
                ],
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const Gap(12),
            FadeIn(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.error.withOpacity(0.25)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppTheme.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.error,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Gap(24),
          // Change image buttons
          FadeInUp(
            delay: const Duration(milliseconds: 150),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _changeImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: Text(loc.isTurkish ? 'Kamera' : 'Camera'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _changeImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(loc.isTurkish ? 'Galeri' : 'Gallery'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentWarm,
                      side: const BorderSide(color: AppTheme.accentWarm),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(16),
          // Analyze button
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: SizedBox(
              height: 58,
              child: ElevatedButton.icon(
                onPressed: _analyze,
                icon: const Icon(Icons.search_rounded, size: 22),
                label: Text(
                  loc.analyzeButton,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
              ),
            ),
          ),
          const Gap(12),
          // Backend info
          FadeInUp(
            delay: const Duration(milliseconds: 250),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: AppTheme.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      loc.isTurkish
                          ? 'Backend Python sunucusunun çalışır durumda olduğundan emin olun'
                          : 'Ensure your Python backend server is running',
                      softWrap: true,
                      overflow: TextOverflow.visible,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppTheme.textMuted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
