import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../services/audio_service.dart';
import '../../domain/entities/feedback_entity.dart';
import '../../domain/entities/interview_repository.dart';

part 'interview_event.dart';
part 'interview_state.dart';

class InterviewBloc extends Bloc<InterviewEvent, InterviewState> {
  final InterviewRepository repository;
  final AudioService audioService;

  Timer? _recordTimer;
  String? _recordedPath;

  InterviewBloc({
    required this.repository,
    required this.audioService,
  }) : super(const InterviewState()) {
    on<InterviewStarted>(_onStarted);
    on<RecordingStarted>(_onRecordingStarted);
    on<RecordingStopped>(_onRecordingStopped);
    on<RecordingCancelled>(_onRecordingCancelled);
    on<QuestionReplayRequested>(_onReplayRequested);
    on<FeedbackRequested>(_onFeedbackRequested);
    on<ErrorDismissed>(_onErrorDismissed);
    on<_RecordingTicked>(_onTicked);
  }

  /* ---------------- START ---------------- */
  Future<void> _onStarted(
      InterviewStarted event,
      Emitter<InterviewState> emit,
      ) async {
    emit(state.copyWith(status: InterviewStatus.starting));

    try {
      final q = await repository.startInterview(
        userId: event.userId,
        role: event.role,
        experienceLevel: event.experienceLevel,
        totalQuestions: event.totalQuestions,
      );

      emit(state.copyWith(
        status: InterviewStatus.speaking,
        sessionId: q.sessionId,
        currentQuestion: q.question,
        currentAudio: q.audioBase64,
        questionNumber: q.questionNumber,
        totalQuestions: q.totalQuestions,
        isLastQuestion: q.isLastQuestion,
        transcript: const [],
      ));

      await _speak(q.audioBase64);
      if (emit.isDone) return;
      emit(state.copyWith(status: InterviewStatus.ready, recordSeconds: 0));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: InterviewStatus.failure,
        errorMessage: f.message,
      ));
    }
  }

  /* ---------------- RECORD ---------------- */
  Future<void> _onRecordingStarted(
      RecordingStarted event,
      Emitter<InterviewState> emit,
      ) async {
    final granted = await audioService.hasPermission();
    if (!granted) {
      emit(state.copyWith(
        status: InterviewStatus.failure,
        errorMessage: 'Microphone permission is required.',
      ));
      return;
    }

    final path = await audioService.startRecording();
    if (path == null) {
      emit(state.copyWith(
        status: InterviewStatus.failure,
        errorMessage: 'Could not start recording.',
      ));
      return;
    }

    _recordedPath = path;
    _startTimer();
    emit(state.copyWith(status: InterviewStatus.recording, recordSeconds: 0));
  }

  void _onTicked(_RecordingTicked event, Emitter<InterviewState> emit) {
    if (state.status != InterviewStatus.recording) return;
    emit(state.copyWith(recordSeconds: event.seconds));

    // 2 min ke baad auto-stop
    if (event.seconds >= 120) add(RecordingStopped());
  }

  void _startTimer() {
    _recordTimer?.cancel();
    var seconds = 0;
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      seconds++;
      add(_RecordingTicked(seconds));
    });
  }

  Future<void> _onRecordingCancelled(
      RecordingCancelled event,
      Emitter<InterviewState> emit,
      ) async {
    _recordTimer?.cancel();
    await audioService.cancelRecording();
    _recordedPath = null;
    emit(state.copyWith(status: InterviewStatus.ready, recordSeconds: 0));
  }

  /* ---------------- SUBMIT ---------------- */
  Future<void> _onRecordingStopped(
      RecordingStopped event,
      Emitter<InterviewState> emit,
      ) async {
    _recordTimer?.cancel();
    final path = await audioService.stopRecording();

    if (path == null) {
      emit(state.copyWith(
        status: InterviewStatus.failure,
        errorMessage: 'Recording failed. Please try again.',
      ));
      return;
    }

    emit(state.copyWith(status: InterviewStatus.processing));

    try {
      final answer = await repository.submitAnswer(
        sessionId: state.sessionId,
        audioPath: path,
      );

      final updatedTranscript = List<TranscriptTurn>.from(state.transcript)
        ..add(TranscriptTurn(
          question: state.currentQuestion,
          answer: answer.transcript,
        ));

      final reachedLimit = updatedTranscript.length >= state.totalQuestions;

      if (answer.isLastQuestion ||
          answer.nextQuestion == null ||
          reachedLimit) {
        emit(state.copyWith(
          transcript: updatedTranscript,
          recordSeconds: 0,
          isLastQuestion: true,
        ));
        add(FeedbackRequested());
        return;
      }

      // Agla question
      emit(state.copyWith(
        status: InterviewStatus.speaking,
        currentQuestion: answer.nextQuestion,
        currentAudio: answer.audioBase64,
        questionNumber: answer.questionNumber,
        transcript: updatedTranscript,
        recordSeconds: 0,
      ));

      await _speak(answer.audioBase64);
      if (emit.isDone) return;
      emit(state.copyWith(status: InterviewStatus.ready));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: InterviewStatus.failure,
        errorMessage: f.message,
      ));
    }
  }

  /* ---------------- REPLAY ---------------- */
  Future<void> _onReplayRequested(
      QuestionReplayRequested event,
      Emitter<InterviewState> emit,
      ) async {
    if (state.currentAudio == null) return;
    emit(state.copyWith(status: InterviewStatus.speaking));
    await _speak(state.currentAudio);
    if (emit.isDone) return;
    emit(state.copyWith(status: InterviewStatus.ready));
  }

  /* ---------------- FEEDBACK ---------------- */
  Future<void> _onFeedbackRequested(
      FeedbackRequested event,
      Emitter<InterviewState> emit,
      ) async {
    emit(state.copyWith(status: InterviewStatus.generating));

    try {
      final feedback = await repository.finishInterview(state.sessionId);
      emit(state.copyWith(
        status: InterviewStatus.completed,
        feedback: feedback,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: InterviewStatus.failure,
        errorMessage: f.message,
      ));
    }
  }

  /* ---------------- ERROR ---------------- */
  void _onErrorDismissed(ErrorDismissed event, Emitter<InterviewState> emit) {
    final fallback = state.sessionId.isEmpty
        ? InterviewStatus.initial
        : InterviewStatus.ready;
    emit(state.copyWith(status: fallback, errorMessage: null));
  }

  /* ---------------- HELPERS ---------------- */
  Future<void> _speak(String? audioBase64) async {
    if (audioBase64 == null || audioBase64.isEmpty) return;
    try {
      await audioService.playBase64(audioBase64);
    } catch (_) {
      // Audio fail hone par bhi interview rukna nahi chahiye
    }
  }

  @override
  Future<void> close() {
    _recordTimer?.cancel();
    audioService.stopPlayback();
    return super.close();
  }
}