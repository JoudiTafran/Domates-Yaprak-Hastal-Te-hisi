class PredictionResult {
  final String predictedClass;
  final String displayName;
  final double confidence;
  final List<TopPrediction> topPredictions;
  final GradCamExplanation explanation;
  final DiseaseInfo diseaseInfo;
  final String? overlayImageBase64;
  final String? heatmapImageBase64;
  final String? lowConfidenceWarning;

  PredictionResult({
    required this.predictedClass,
    required this.displayName,
    required this.confidence,
    required this.topPredictions,
    required this.explanation,
    required this.diseaseInfo,
    this.overlayImageBase64,
    this.heatmapImageBase64,
    this.lowConfidenceWarning,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      predictedClass: json['predicted_class'] ?? '',
      displayName: json['display_name'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      topPredictions: (json['top_predictions'] as List? ?? [])
          .map((e) => TopPrediction.fromJson(e))
          .toList(),
      explanation: GradCamExplanation.fromJson(json['explanation'] ?? {}),
      diseaseInfo: DiseaseInfo.fromJson(json['disease_info'] ?? {}),
      overlayImageBase64: json['overlay_image_base64'],
      heatmapImageBase64: json['heatmap_image_base64'],
      lowConfidenceWarning: json['low_confidence_warning'],
    );
  }
}

class TopPrediction {
  final String className;
  final String displayName;
  final double probability;

  TopPrediction({
    required this.className,
    required this.displayName,
    required this.probability,
  });

  factory TopPrediction.fromJson(Map<String, dynamic> json) {
    return TopPrediction(
      className: json['class_name'] ?? '',
      displayName: json['display_name'] ?? '',
      probability: (json['probability'] ?? 0.0).toDouble(),
    );
  }
}

class GradCamExplanation {
  final String staticText;
  final String dynamicText;
  final GradCamAnalysis analysis;

  GradCamExplanation({
    required this.staticText,
    required this.dynamicText,
    required this.analysis,
  });

  factory GradCamExplanation.fromJson(Map<String, dynamic> json) {
    return GradCamExplanation(
      staticText: json['static_text'] ?? '',
      dynamicText: json['dynamic_text'] ?? '',
      analysis: GradCamAnalysis.fromJson(json['analysis'] ?? {}),
    );
  }
}

class GradCamAnalysis {
  final double activeRatio;
  final int numRegions;
  final String locationLabel;
  final String strengthLabel;
  final String spreadLabel;
  final String focusLabel;

  GradCamAnalysis({
    required this.activeRatio,
    required this.numRegions,
    required this.locationLabel,
    required this.strengthLabel,
    required this.spreadLabel,
    required this.focusLabel,
  });

  factory GradCamAnalysis.fromJson(Map<String, dynamic> json) {
    return GradCamAnalysis(
      activeRatio: (json['active_ratio'] ?? 0.0).toDouble(),
      numRegions: json['num_regions'] ?? 0,
      locationLabel: json['location_label'] ?? '',
      strengthLabel: json['strength_label'] ?? '',
      spreadLabel: json['spread_label'] ?? '',
      focusLabel: json['focus_label'] ?? '',
    );
  }
}

class DiseaseInfo {
  final String displayName;
  final String type;
  final String cause;
  final String summary;
  final List<String> recommendedActions;
  final List<String> notes;
  final List<String> sources;

  DiseaseInfo({
    required this.displayName,
    required this.type,
    required this.cause,
    required this.summary,
    required this.recommendedActions,
    required this.notes,
    required this.sources,
  });

  bool get isHealthy => type == 'healthy';

  factory DiseaseInfo.fromJson(Map<String, dynamic> json) {
    return DiseaseInfo(
      displayName: json['display_name'] ?? '',
      type: json['type'] ?? '',
      cause: json['cause'] ?? '',
      summary: json['summary'] ?? '',
      recommendedActions: List<String>.from(json['recommended_action'] ?? []),
      notes: List<String>.from(json['notes'] ?? []),
      sources: List<String>.from(json['source_summary'] ?? []),
    );
  }
}

class ScanRecord {
  final String id;
  final String imagePath;
  final String diseaseName;
  final double confidence;
  final DateTime timestamp;
  final bool isHealthy;

  ScanRecord({
    required this.id,
    required this.imagePath,
    required this.diseaseName,
    required this.confidence,
    required this.timestamp,
    required this.isHealthy,
  });
}
