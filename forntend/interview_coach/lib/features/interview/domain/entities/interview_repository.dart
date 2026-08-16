import '../entities/question_entity.dart';
import '../entities/answer_entity.dart';
import '../entities/feedback_entity.dart';

abstract class InterviewRepository {
  Future<QuestionEntity> startInterview({
    required String userId,
    required String role,
    required String experienceLevel,
    required int totalQuestions,
  });

  Future<AnswerEntity> submitAnswer({
    required String sessionId,
    required String audioPath,
  });

  Future<FeedbackEntity> finishInterview(String sessionId);
}