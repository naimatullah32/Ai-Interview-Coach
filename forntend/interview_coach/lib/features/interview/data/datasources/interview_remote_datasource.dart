import 'dart:io';
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/question_model.dart';
import '../models/answer_model.dart';
import '../models/feedback_model.dart';

abstract class InterviewRemoteDataSource {
  Future<QuestionModel> startInterview({
    required String userId,
    required String role,
    required String experienceLevel,
    required int totalQuestions,
  });

  Future<AnswerModel> submitAnswer({
    required String sessionId,
    required String audioPath,
  });

  Future<FeedbackModel> finishInterview(String sessionId);
}

class InterviewRemoteDataSourceImpl implements InterviewRemoteDataSource {
  final ApiClient client;
  InterviewRemoteDataSourceImpl(this.client);

  @override
  Future<QuestionModel> startInterview({
    required String userId,
    required String role,
    required String experienceLevel,
    required int totalQuestions,
  }) async {
    final data = await client.post('/interview/start', data: {
      'userId': userId,
      'role': role,
      'experienceLevel': experienceLevel,
      'totalQuestions': totalQuestions,
    });
    return QuestionModel.fromJson(data);
  }

  @override
  Future<AnswerModel> submitAnswer({
    required String sessionId,
    required String audioPath,
  }) async {
    final file = File(audioPath);
    if (!await file.exists()) {
      throw AudioException('Recording file not found');
    }

    final formData = FormData.fromMap({
      'audio': await MultipartFile.fromFile(
        audioPath,
        filename: 'answer.m4a',
      ),
    });

    final data = await client.post(
      '/interview/$sessionId/answer',
      formData: formData,
    );
    return AnswerModel.fromJson(data);
  }

  @override
  Future<FeedbackModel> finishInterview(String sessionId) async {
    final data = await client.post('/interview/$sessionId/finish');
    return FeedbackModel.fromJson(
      data['feedback'] as Map<String, dynamic>,
    );
  }
}