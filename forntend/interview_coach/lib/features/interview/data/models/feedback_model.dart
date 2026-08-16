import '../../domain/entities/feedback_entity.dart';

class FeedbackModel extends FeedbackEntity {
  const FeedbackModel({
    required super.overallScore,
    required super.communication,
    required super.technicalDepth,
    required super.structure,
    required super.confidence,
    required super.strengths,
    required super.improvements,
    required super.fillerWords,
    required super.summary,
  });

  static int _score(dynamic v) =>
      v is num ? v.round().clamp(0, 100) : 0;

  static List<String> _strings(dynamic v) =>
      v is List ? v.map((e) => e.toString()).toList() : const <String>[];

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      overallScore: _score(json['overallScore']),
      communication: _score(json['communication']),
      technicalDepth: _score(json['technicalDepth']),
      structure: _score(json['structure']),
      confidence: _score(json['confidence']),
      strengths: _strings(json['strengths']),
      improvements: _strings(json['improvements']),
      fillerWords: _strings(json['fillerWords']),
      summary: json['summary']?.toString() ?? '',
    );
  }
}