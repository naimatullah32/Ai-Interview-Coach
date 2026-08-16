import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes/app_router.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import '../../../../core/widgets/layout/screen_padding.dart';
import '../bloc/interview_bloc.dart';
import '../widgets/mic_button.dart';
import '../widgets/status_banner.dart';
import '../widgets/question_card.dart';

class SessionScreen extends StatelessWidget {
  final SessionArgs args;
  const SessionScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    debugPrint('🖥️ SessionScreen -> $args');

    return BlocProvider.value(
      value: context.read<InterviewBloc>()
        ..add(InterviewStarted(
          userId: args.userId,
          role: args.role,
          experienceLevel: args.experienceLevel,
          totalQuestions: args.totalQuestions,
        )),
      child: _SessionView(role: args.role),
    );
  }
}

class _SessionView extends StatelessWidget {
  final String role;
  const _SessionView({required this.role});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InterviewBloc, InterviewState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == InterviewStatus.failure &&
            state.errorMessage != null) {
          AppSnackbar.error(context, state.errorMessage!);
        }
        if (state.status == InterviewStatus.completed &&
            state.feedback != null) {
          Navigator.pushReplacementNamed(
            context,
            AppRoutes.feedback,
            arguments: state.feedback,
          );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final exit = await _confirmExit(context);
            if (exit == true && context.mounted) Navigator.pop(context);
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(role),
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () async {
                  final exit = await _confirmExit(context);
                  if (exit == true && context.mounted) Navigator.pop(context);
                },
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(
                  value: state.progress,
                  minHeight: 3,
                  backgroundColor: AppColors.surfaceAlt,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
            ),
            body: SafeArea(
              child: ScreenPadding(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    if (state.currentQuestion.isNotEmpty)
                      QuestionCard(
                        question: state.currentQuestion,
                        number: state.questionNumber,
                        total: state.totalQuestions,
                        onReplay: state.status == InterviewStatus.ready
                            ? () => context
                            .read<InterviewBloc>()
                            .add(QuestionReplayRequested())
                            : null,
                      ),
                    const Spacer(),
                    if (state.isBusy)
                      const CircularProgressIndicator(strokeWidth: 2.5)
                    else
                      MicButton(
                        isRecording: state.status == InterviewStatus.recording,
                        enabled: state.status == InterviewStatus.ready ||
                            state.status == InterviewStatus.recording,
                        onTap: () {
                          final bloc = context.read<InterviewBloc>();
                          if (state.status == InterviewStatus.recording) {
                            if (!state.canSubmit) {
                              AppSnackbar.info(
                                context,
                                AppConstants.tooShortAnswer,
                              );
                              return;
                            }
                            bloc.add(RecordingStopped());
                          } else {
                            bloc.add(RecordingStarted());
                          }
                        },
                      ),
                    const SizedBox(height: 26),
                    StatusBanner(
                      status: state.status,
                      seconds: state.recordSeconds,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 34,
                      child: state.status == InterviewStatus.recording
                          ? TextButton(
                        onPressed: () => context
                            .read<InterviewBloc>()
                            .add(RecordingCancelled()),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                          : null,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _confirmExit(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Leave interview?'),
        content: const Text('Your progress in this session will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Leave',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}