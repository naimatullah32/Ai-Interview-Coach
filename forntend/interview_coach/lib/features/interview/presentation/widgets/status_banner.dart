import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/interview_bloc.dart';

class StatusBanner extends StatelessWidget {
  final InterviewStatus status;
  final int seconds;

  const StatusBanner({
    super.key,
    required this.status,
    required this.seconds,
  });

  String get _label {
    switch (status) {
      case InterviewStatus.starting:
        return 'Preparing your interview…';
      case InterviewStatus.speaking:
        return 'Interviewer is speaking';
      case InterviewStatus.ready:
        return 'Tap the mic when you\'re ready';
      case InterviewStatus.recording:
        return _formatTime(seconds);
      case InterviewStatus.processing:
        return 'Transcribing your answer…';
      case InterviewStatus.generating:
        return 'Analysing your interview…';
      default:
        return '';
    }
  }

  Color get _color {
    if (status == InterviewStatus.recording) return AppColors.recording;
    if (status == InterviewStatus.speaking) return AppColors.accent;
    return AppColors.textSecondary;
  }

  String _formatTime(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    final isRecording = status == InterviewStatus.recording;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isRecording) ...[
          Container(
            height: 9,
            width: 9,
            decoration: const BoxDecoration(
              color: AppColors.recording,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Text(
          _label,
          style: TextStyle(
            fontSize: isRecording ? 26 : 15,
            fontWeight: isRecording ? FontWeight.w700 : FontWeight.w500,
            color: _color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}