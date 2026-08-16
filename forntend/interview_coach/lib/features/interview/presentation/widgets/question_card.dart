import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class QuestionCard extends StatelessWidget {
  final String question;
  final int number;
  final int total;
  final VoidCallback? onReplay;

  const QuestionCard({
    super.key,
    required this.question,
    required this.number,
    required this.total,
    this.onReplay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'QUESTION $number OF $total',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              if (onReplay != null)
                GestureDetector(
                  onTap: onReplay,
                  child: const Icon(
                    Icons.replay_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            question,
            style: const TextStyle(
              fontSize: 20,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}