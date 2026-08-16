import 'package:equatable/equatable.dart';

class AnswerEntity extends Equatable {
  final String transcript;
  final String? nextQuestion;
  final String? audioBase64;
  final int questionNumber;
  final int totalQuestions;
  final bool isLastQuestion;

  const AnswerEntity({
    required this.transcript,
    this.nextQuestion,
    this.audioBase64,
    required this.questionNumber,
    required this.totalQuestions,
    required this.isLastQuestion,
  });

  @override
  List<Object?> get props => [transcript, nextQuestion, questionNumber];
}