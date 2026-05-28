import 'dart:io';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:gap/gap.dart';
import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/prediction_result.dart';
import '../widgets/common_widgets.dart';

class ResultsScreen extends StatefulWidget {
  final PredictionResult result;
  final File originalImageFile;
  final ScanRecord scanRecord;
  final void Function(Locale) onLocaleChanged;

  const ResultsScreen({
    super.key,
    required this.result,
    required this.originalImageFile,
    required this.scanRecord,
    required this.onLocaleChanged,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final result = widget.result;
    final isHealthy = result.diseaseInfo.isHealthy;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(loc.results),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context, widget.scanRecord),
        ),
        actions: [
          // Language toggle
          Padding(
            padding: const EdgeInsets.only(right: 8),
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
          // New scan button
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.add_a_photo_outlined),
              onPressed: () => Navigator.pop(context, widget.scanRecord),
              tooltip: loc.newScan,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Summary header ──────────────────────────────────────────────
          _buildSummaryHeader(context, loc, result, isHealthy),

          // ── Low confidence warning banner ────────────────────────────
          if (result.lowConfidenceWarning != null)
            _buildWarningBanner(context, loc, result.lowConfidenceWarning!),

          // ── Tab bar ─────────────────────────────────────────────────────
          Container(
            color: AppTheme.surface,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primary,
              unselectedLabelColor: AppTheme.textMuted,
              indicatorColor: AppTheme.primary,
              indicatorWeight: 3,
              dividerColor: AppTheme.borderLight,
              labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
              tabs: [
                Tab(
                  icon: const Icon(Icons.bar_chart_rounded, size: 18),
                  text: loc.diagnosis,
                ),
                Tab(
                  icon: const Icon(Icons.map_outlined, size: 18),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      loc.isTurkish ? 'Açıklanabilir AI' : 'Explainable AI',
                      maxLines: 1,
                    ),
                  ),
                ),
                Tab(
                  icon: const Icon(Icons.healing_outlined, size: 18),
                  text: loc.treatmentRecommendation.split(' ').first,
                ),
              ],
            ),
          ),

          // ── Tab views ───────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _DiagnosisTab(result: result, loc: loc),
                _GradCamTab(result: result, loc: loc),
                _TreatmentTab(result: result, loc: loc),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(BuildContext context, AppLocalizations loc, String warning) {
    final message = loc.isTurkish
        ? 'Düşük güven skoru. Model bu tahmininden emin değil. '
          'Lütfen net ve iyi aydınlatılmış bir domates yaprağı fotoğrafı kullanın.'
        : warning;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.orange.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.orange.shade800,
                    fontSize: 12,
                  ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader(BuildContext context, AppLocalizations loc,
      PredictionResult result, bool isHealthy) {
    final displayName = loc.diseaseDisplayName(result.predictedClass);
    return FadeInDown(
      duration: const Duration(milliseconds: 400),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isHealthy
                ? [
                    AppTheme.primaryDark,
                    AppTheme.primary,
                  ]
                : [
                    const Color(0xFF8B2500),
                    const Color(0xFFD44000),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: (isHealthy ? AppTheme.primary : AppTheme.error)
                  .withOpacity(0.28),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                widget.originalImageFile,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DiseaseTypeBadge(isHealthy: isHealthy),
                  const SizedBox(height: 6),
                  Text(
                    displayName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                    softWrap: true,
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ConfidenceBadge(confidence: result.confidence, loc: loc),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Diagnosis Tab ────────────────────────────────────────────────────────────

class _DiagnosisTab extends StatelessWidget {
  final PredictionResult result;
  final AppLocalizations loc;

  const _DiagnosisTab({required this.result, required this.loc});

  @override
  Widget build(BuildContext context) {
    final displayName = loc.diseaseDisplayName(result.predictedClass);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Metric cards row
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          child: IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: MetricCard(
                  label: loc.confidence,
                  value: '${(result.confidence * 100).toStringAsFixed(1)}%',
                  subtitle: result.confidence >= 0.85
                      ? loc.highConfidence
                      : result.confidence >= 0.6
                          ? loc.moderateConfidence
                          : loc.lowConfidence,
                  icon: Icons.insights_rounded,
                  accentColor: result.confidence >= 0.85
                      ? AppTheme.success
                      : result.confidence >= 0.6
                          ? AppTheme.warning
                          : AppTheme.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: loc.visualFocus,
                  value: loc.translateLocation(result.explanation.analysis.locationLabel),
                  subtitle: '${loc.region}: ${loc.translateFocus(result.explanation.analysis.focusLabel)}',
                  icon: Icons.my_location_rounded,
                  accentColor: AppTheme.accentWarm,
                ),
              ),
            ],
            ),
          ),
        ),
        const Gap(16),

        // Prediction overview
        FadeInUp(
          delay: const Duration(milliseconds: 150),
          child: SectionCard(
            title: loc.predictionOverview,
            icon: Icons.bar_chart_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Static explanation text
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.primary.withOpacity(0.12)),
                  ),
                  child: Text(
                    loc.diseaseStaticText(result.predictedClass),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Gap(16),
                SectionLabel(loc.topPredictions),
                ...result.topPredictions.asMap().entries.map(
                      (e) => PredictionBar(
                        label: loc.diseaseDisplayName(e.value.className),
                        probability: e.value.probability,
                        isTop: e.key == 0,
                      ),
                    ),
              ],
            ),
          ),
        ),
        const Gap(32),
      ],
    );
  }
}

// ─── GradCAM Tab ─────────────────────────────────────────────────────────────

class _GradCamTab extends StatelessWidget {
  final PredictionResult result;
  final AppLocalizations loc;

  const _GradCamTab({required this.result, required this.loc});

  @override
  Widget build(BuildContext context) {
    final analysis = result.explanation.analysis;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Images row
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          child: SectionCard(
            title: loc.gradcamView,
            icon: Icons.map_outlined,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ImageCard(
                        base64Image: result.overlayImageBase64,
                        caption: loc.gradcamOverlay,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ImageCard(
                        base64Image: result.heatmapImageBase64,
                        caption: loc.gradcamHeatmap,
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                // Explanation text
                SectionLabel(loc.explanation),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppTheme.accent.withOpacity(0.18)),
                  ),
                  child: Text(
                    loc.translateDynamicText(result.explanation.dynamicText),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(16),

        // Analysis metrics
        FadeInUp(
          delay: const Duration(milliseconds: 150),
          child: Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: loc.evidenceStrength,
                  value: loc.translateStrength(analysis.strengthLabel),
                  subtitle: loc.isTurkish
                      ? 'Yaprak genelinde ${loc.translateSpread(analysis.spreadLabel)} tespit edildi'
                      : 'Detected ${analysis.spreadLabel} across the leaf',
                  icon: Icons.electric_bolt_rounded,
                  accentColor: analysis.strengthLabel == 'strong'
                      ? AppTheme.success
                      : analysis.strengthLabel == 'moderate'
                          ? AppTheme.warning
                          : AppTheme.textMuted,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  label: loc.highlightedRegions,
                  value: analysis.numRegions.toString(),
                  subtitle:
                      '${loc.focusPattern}: ${loc.translateFocus(analysis.focusLabel)}',
                  icon: Icons.center_focus_strong_rounded,
                  accentColor: AppTheme.accentWarm,
                ),
              ),
            ],
          ),
        ),
        const Gap(32),
      ],
    );
  }
}

// ─── Treatment Tab ────────────────────────────────────────────────────────────

class _TreatmentTab extends StatelessWidget {
  final PredictionResult result;
  final AppLocalizations loc;

  const _TreatmentTab({required this.result, required this.loc});

  @override
  Widget build(BuildContext context) {
    final info = result.diseaseInfo;
    final isHealthy = info.isHealthy;
    final accentColor = isHealthy ? AppTheme.success : AppTheme.accentWarm;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        // Cause & Summary
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          child: SectionCard(
            title: loc.treatmentRecommendation,
            icon: Icons.healing_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cause
                _InfoBlock(
                  label: loc.cause,
                  text: loc.translateCause(info.cause),
                  color: accentColor,
                  icon: Icons.bug_report_outlined,
                ),
                const Gap(12),
                // Summary
                _InfoBlock(
                  label: loc.summary,
                  text: loc.translateSummary(info.summary),
                  color: AppTheme.primary,
                  icon: Icons.summarize_outlined,
                ),
              ],
            ),
          ),
        ),
        const Gap(16),

        // Recommended Actions
        if (info.recommendedActions.isNotEmpty)
          FadeInUp(
            delay: const Duration(milliseconds: 150),
            child: SectionCard(
              title: loc.recommendedActions,
              icon: Icons.checklist_rounded,
              child: BulletList(
                items: info.recommendedActions.map((a) => loc.translateAction(a)).toList(),
                bulletColor: accentColor,
              ),
            ),
          ),
        const Gap(16),

        // Notes
        if (info.notes.isNotEmpty)
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: SectionCard(
              title: loc.notes,
              icon: Icons.sticky_note_2_outlined,
              child: BulletList(
                items: info.notes.map((n) => loc.translateNote(n)).toList(),
                bulletColor: AppTheme.accent,
              ),
            ),
          ),
        const Gap(16),

        // Sources
        if (info.sources.isNotEmpty)
          FadeInUp(
            delay: const Duration(milliseconds: 250),
            child: SectionCard(
              title: loc.sources,
              icon: Icons.library_books_outlined,
              child: SourcePills(sources: info.sources),
            ),
          ),
        const Gap(32),
      ],
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String label;
  final String text;
  final Color color;
  final IconData icon;

  const _InfoBlock({
    required this.label,
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Flexible(child: Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                    ),
                overflow: TextOverflow.visible,
                softWrap: true,
              )),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: Theme.of(context).textTheme.bodyMedium,
            softWrap: true, overflow: TextOverflow.visible),
        ],
      ),
    );
  }
}
