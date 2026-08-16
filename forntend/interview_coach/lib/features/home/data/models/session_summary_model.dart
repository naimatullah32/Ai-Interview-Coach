import '../../domain/entities/session_summary.dart';

class SessionSummaryModel extends SessionSummary {
  const SessionSummaryModel({
    required super.id,
    required super.role,
    required super.experienceLevel,
    required super.overallScore,
    required super.createdAt,
  });

  factory SessionSummaryModel.fromJson(Map<String, dynamic> json) {
    final fb = json['feedback'];
    return SessionSummaryModel(
      id: json['_id']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Unknown role',
      experienceLevel: json['experienceLevel']?.toString() ?? 'fresher',
      overallScore: fb is Map && fb['overallScore'] is num
          ? (fb['overallScore'] as num).round()
          : 0,
      createdAt:
      DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }
}