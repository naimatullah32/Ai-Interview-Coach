import 'package:equatable/equatable.dart';

class FeedbackEntity extends Equatable {
  final int overallScore;
  final int communication;
  final int technicalDepth;
  final int structure;
  final int confidence;
  final List<String> strengths;
  final List<String> improvements;
  final List<String> fillerWords;
  final String summary;

  const FeedbackEntity({
    required this.overallScore,
    required this.communication,
    required this.technicalDepth,
    required this.structure,
    required this.confidence,
    required this.strengths,
    required this.improvements,
    required this.fillerWords,
    required this.summary,
  });

  Map<String, int> get breakdown => {
    'Communication': communication,
    'Technical Depth': technicalDepth,
    'Structure': structure,
    'Confidence': confidence,
  };

  String get verdict {
    if (overallScore >= 80) return 'Strong Hire';
    if (overallScore >= 65) return 'Hire';
    if (overallScore >= 50) return 'Borderline';
    return 'Needs Practice';
  }

  @override
  List<Object?> get props => [overallScore, summary];
}