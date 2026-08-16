part of 'interview_bloc.dart';

enum InterviewStatus {
  initial,
  starting,      // session create ho raha hai
  speaking,      // AI question bol raha hai
  ready,         // user record kar sakta hai
  recording,     // mic on hai
  processing,    // upload + whisper + next question
  generating,    // final feedback ban raha hai
  completed,     // feedback ready
  failure,
}

class TranscriptTurn extends Equatable {
  final String question;
  final String answer;
  const TranscriptTurn({required this.question, required this.answer});
  @override
  List<Object?> get props => [question, answer];
}

class InterviewState extends Equatable {
  final InterviewStatus status;
  final String sessionId;
  final String currentQuestion;
  final String? currentAudio;
  final int questionNumber;
  final int totalQuestions;
  final bool isLastQuestion;
  final int recordSeconds;
  final List<TranscriptTurn> transcript;
  final FeedbackEntity? feedback;
  final String? errorMessage;

  const InterviewState({
    this.status = InterviewStatus.initial,
    this.sessionId = '',
    this.currentQuestion = '',
    this.currentAudio,
    this.questionNumber = 0,
    this.totalQuestions = 0,
    this.isLastQuestion = false,
    this.recordSeconds = 0,
    this.transcript = const [],
    this.feedback,
    this.errorMessage,
  });

  double get progress =>
      totalQuestions == 0 ? 0 : questionNumber / totalQuestions;

  bool get canSubmit => recordSeconds >= 5;

  bool get isBusy =>
      status == InterviewStatus.starting ||
          status == InterviewStatus.processing ||
          status == InterviewStatus.generating;

  InterviewState copyWith({
    InterviewStatus? status,
    String? sessionId,
    String? currentQuestion,
    String? currentAudio,
    int? questionNumber,
    int? totalQuestions,
    bool? isLastQuestion,
    int? recordSeconds,
    List<TranscriptTurn>? transcript,
    FeedbackEntity? feedback,
    String? errorMessage,
  }) {
    return InterviewState(
      status: status ?? this.status,
      sessionId: sessionId ?? this.sessionId,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      currentAudio: currentAudio ?? this.currentAudio,
      questionNumber: questionNumber ?? this.questionNumber,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      isLastQuestion: isLastQuestion ?? this.isLastQuestion,
      recordSeconds: recordSeconds ?? this.recordSeconds,
      transcript: transcript ?? this.transcript,
      feedback: feedback ?? this.feedback,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    sessionId,
    currentQuestion,
    questionNumber,
    recordSeconds,
    transcript,
    feedback,
    errorMessage,
  ];
}