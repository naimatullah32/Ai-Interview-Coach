import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/interview_repository.dart';
import '../../domain/entities/question_entity.dart';
import '../../domain/entities/answer_entity.dart';
import '../../domain/entities/feedback_entity.dart';
import '../datasources/interview_remote_datasource.dart';

class InterviewRepositoryImpl implements InterviewRepository {
  final InterviewRemoteDataSource remote;
  InterviewRepositoryImpl(this.remote);

// ApiClient ka import hata do — zaroorat nahi

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on AudioException catch (e) {
      throw AudioFailure(e.message);
    } catch (_) {
      throw const ServerFailure('Unexpected error. Please try again.');
    }
  }

  @override
  Future<QuestionEntity> startInterview({
    required String userId,
    required String role,
    required String experienceLevel,
    required int totalQuestions,
  }) =>
      _guard(() => remote.startInterview(
        userId: userId,
        role: role,
        experienceLevel: experienceLevel,
        totalQuestions: totalQuestions,
      ));

  @override
  Future<AnswerEntity> submitAnswer({
    required String sessionId,
    required String audioPath,
  }) =>
      _guard(() => remote.submitAnswer(
        sessionId: sessionId,
        audioPath: audioPath,
      ));

  @override
  Future<FeedbackEntity> finishInterview(String sessionId) =>
      _guard(() => remote.finishInterview(sessionId));
}