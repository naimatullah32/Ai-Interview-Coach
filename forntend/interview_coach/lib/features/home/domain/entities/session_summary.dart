import 'package:equatable/equatable.dart';

class SessionSummary extends Equatable {
  final String id;
  final String role;
  final String experienceLevel;
  final int overallScore;
  final DateTime createdAt;

  const SessionSummary({
    required this.id,
    required this.role,
    required this.experienceLevel,
    required this.overallScore,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id];
}