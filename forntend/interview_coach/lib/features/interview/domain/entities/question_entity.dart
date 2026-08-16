import 'package:equatable/equatable.dart';

class QuestionEntity extends Equatable {
  final String sessionId;
  final String question;
  final String? audioBase64;
  final int questionNumber;
  final int totalQuestions;
  final bool isLastQuestion;

  const QuestionEntity({
    required this.sessionId,
    required this.question,
    this.audioBase64,
    required this.questionNumber,
    required this.totalQuestions,
    required this.isLastQuestion,
  });

  double get progress =>
      totalQuestions == 0 ? 0 : questionNumber / totalQuestions;

  @override
  List<Object?> get props => [sessionId, question, questionNumber];
}