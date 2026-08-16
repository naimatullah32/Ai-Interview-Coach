part of 'interview_bloc.dart';


abstract class InterviewEvent extends Equatable {
  const InterviewEvent();
  @override
  List<Object?> get props => [];
}

/// Session shuru — pehla question fetch + play
class InterviewStarted extends InterviewEvent {
  final String userId;
  final String role;
  final String experienceLevel;
  final int totalQuestions;

  const InterviewStarted({
    required this.userId,
    required this.role,
    required this.experienceLevel,
    required this.totalQuestions,
  });

  @override
  List<Object?> get props => [userId, role, experienceLevel, totalQuestions];
}

/// User ne mic dabaya
class RecordingStarted extends InterviewEvent {}

/// User ne stop dabaya → upload + transcribe + next question
class RecordingStopped extends InterviewEvent {}

/// Bina submit kiye recording cancel
class RecordingCancelled extends InterviewEvent {}

/// Question dobara sunna
class QuestionReplayRequested extends InterviewEvent {}

/// Aakhri answer ke baad feedback generate karo
class FeedbackRequested extends InterviewEvent {}

/// Error ke baad wapas ready state
class ErrorDismissed extends InterviewEvent {}

/// Internal — har second timer tick
class _RecordingTicked extends InterviewEvent {
  final int seconds;
  const _RecordingTicked(this.seconds);
  @override
  List<Object?> get props => [seconds];
}