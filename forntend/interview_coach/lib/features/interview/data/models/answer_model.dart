import '../../domain/entities/answer_entity.dart';

class AnswerModel extends AnswerEntity {
  const AnswerModel({
    required super.transcript,
    super.nextQuestion,
    super.audioBase64,
    required super.questionNumber,
    required super.totalQuestions,
    required super.isLastQuestion,
  });

  factory AnswerModel.fromJson(Map<String, dynamic> json) {
    return AnswerModel(
      transcript: json['transcript']?.toString() ?? '',
      nextQuestion: json['question']?.toString(),
      audioBase64: json['audioBase64']?.toString(),
      questionNumber: (json['questionNumber'] as num?)?.toInt() ?? 1,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 6,
      isLastQuestion: json['isLastQuestion'] == true,
    );
  }
}