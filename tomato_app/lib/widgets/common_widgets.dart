import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/prediction_result.dart';

// ─── Metric Card ────────────────────────────────────────────────────────────

class MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color? accentColor;

  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppTheme.primary;
    return Container(
      // No fixed height — grows with content
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // shrink to content
        children: [
          // Label row — wrapped in Flexible to prevent overflow
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 12, color: color),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.textMuted,
                        letterSpacing: 0.6,
                        fontSize: 9,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                  softWrap: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Value — always fully visible, wraps if needed
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  height: 1.2,
                ),
            maxLines: 4,
            overflow: TextOverflow.visible,
            softWrap: true,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                    height: 1.3,
                  ),
              maxLines: 4,
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Section Card ────────────────────────────────────────────────────────────

class SectionCard extends StatelessWidget {
  final String title;
  final IconData? icon;
  final Widget child;
  final EdgeInsets? padding;

  const SectionCard({
    super.key,
    required this.title,
    this.icon,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                ],
                Flexible(child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                )),
              ],
            ),
          ),
          Padding(
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ─── Confidence Badge ────────────────────────────────────────────────────────

class ConfidenceBadge extends StatelessWidget {
  final double confidence;
  final AppLocalizations loc;

  const ConfidenceBadge({
    super.key,
    required this.confidence,
    required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    if (confidence >= 0.85) {
      bg = AppTheme.success.withOpacity(0.12);
      fg = AppTheme.success;
      label = loc.highConfidence;
    } else if (confidence >= 0.6) {
      bg = AppTheme.warning.withOpacity(0.12);
      fg = AppTheme.warning;
      label = loc.moderateConfidence;
    } else {
      bg = AppTheme.error.withOpacity(0.12);
      fg = AppTheme.error;
      label = loc.lowConfidence;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: fg.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '$label  ·  ${(confidence * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
          ),
        ],
      ),
    );
  }
}

// ─── Prediction Bar Row ──────────────────────────────────────────────────────

class PredictionBar extends StatelessWidget {
  final String label;
  final double probability;
  final bool isTop;

  const PredictionBar({
    super.key,
    required this.label,
    required this.probability,
    this.isTop = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isTop ? AppTheme.primary : AppTheme.textSecondary,
                        fontWeight: isTop ? FontWeight.w800 : FontWeight.w600,
                      ),
                ),
              ),
              Text(
                '${(probability * 100).toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isTop ? AppTheme.primary : AppTheme.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearPercentIndicator(
            percent: probability.clamp(0.0, 1.0),
            lineHeight: 8,
            backgroundColor: AppTheme.borderLight,
            linearGradient: isTop ? AppTheme.primaryGradient : null,
            progressColor: isTop ? null : AppTheme.textMuted.withOpacity(0.35),
            barRadius: const Radius.circular(99),
            padding: EdgeInsets.zero,
            animation: true,
            animationDuration: 800,
          ),
        ],
      ),
    );
  }
}

// ─── Bullet List ─────────────────────────────────────────────────────────────

class BulletList extends StatelessWidget {
  final List<String> items;
  final Color? bulletColor;

  const BulletList({super.key, required this.items, this.bulletColor});

  @override
  Widget build(BuildContext context) {
    final color = bulletColor ?? AppTheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ─── Source Pills ─────────────────────────────────────────────────────────────

class SourcePills extends StatelessWidget {
  final List<String> sources;

  const SourcePills({super.key, required this.sources});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: sources
          .map(
            (src) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.07),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
              ),
              child: Text(
                src,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          )
          .toList(),
    );
  }
}

// ─── Section Label ────────────────────────────────────────────────────────────

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.textMuted,
              letterSpacing: 1.0,
            ),
      ),
    );
  }
}

// ─── Image Card ──────────────────────────────────────────────────────────────

class ImageCard extends StatelessWidget {
  final String? base64Image;
  final String caption;

  const ImageCard({super.key, required this.base64Image, required this.caption});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: base64Image != null
              ? Image.memory(
                  base64Decode(base64Image!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Container(
                  height: 180,
                  color: AppTheme.borderLight,
                  child: const Center(child: Icon(Icons.image_not_supported)),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          caption,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppTheme.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ─── Healthy / Disease Badge ───────────────────────────────────────────────────

class DiseaseTypeBadge extends StatelessWidget {
  final bool isHealthy;

  const DiseaseTypeBadge({super.key, required this.isHealthy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isHealthy
            ? AppTheme.success.withOpacity(0.1)
            : AppTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isHealthy ? Icons.check_circle_outline : Icons.warning_amber_outlined,
            size: 13,
            color: isHealthy ? AppTheme.success : AppTheme.error,
          ),
          const SizedBox(width: 4),
          Flexible(child: Text(
            isHealthy ? 'HEALTHY' : 'DISEASE DETECTED',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isHealthy ? AppTheme.success : AppTheme.error,
                  fontWeight: FontWeight.w800,
                ),
            softWrap: true,
            overflow: TextOverflow.visible,
          )),
        ],
      ),
    );
  }
}
