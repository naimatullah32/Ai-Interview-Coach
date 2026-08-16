import '../../domain/entities/question_entity.dart';

class QuestionModel extends QuestionEntity {
  const QuestionModel({
    required super.sessionId,
    required super.question,
    super.audioBase64,
    required super.questionNumber,
    required super.totalQuestions,
    required super.isLastQuestion,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      sessionId: json['sessionId']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      audioBase64: json['audioBase64']?.toString(),
      questionNumber: (json['questionNumber'] as num?)?.toInt() ?? 1,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 6,
      isLastQuestion: json['isLastQuestion'] == true,
    );
  }
}