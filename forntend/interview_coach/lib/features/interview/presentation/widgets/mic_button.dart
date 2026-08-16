import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class MicButton extends StatelessWidget {
  final bool isRecording;
  final bool enabled;
  final VoidCallback onTap;

  const MicButton({
    super.key,
    required this.isRecording,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isRecording ? AppColors.recording : AppColors.primary;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 92,
        width: 92,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? color : AppColors.surfaceAlt,
          boxShadow: enabled && isRecording
              ? [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 28,
              spreadRadius: 6,
            ),
          ]
              : null,
        ),
        child: Icon(
          isRecording ? Icons.stop_rounded : Icons.mic_rounded,
          size: 40,
          color: enabled ? Colors.white : AppColors.textMuted,
        ),
      ),
    );
  }
}