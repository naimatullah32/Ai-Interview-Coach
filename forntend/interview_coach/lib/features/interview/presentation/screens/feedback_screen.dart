import 'package:flutter/material.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/data/score_ring.dart';
import '../../../../core/widgets/layout/screen_padding.dart';
import '../../../../core/widgets/surfaces/app_card.dart';
import '../../domain/entities/feedback_entity.dart';
import '../widgets/score_breakdown_chart.dart';
import '../widgets/insight_list.dart';

class FeedbackScreen extends StatelessWidget {
  final FeedbackEntity feedback;
  const FeedbackScreen({super.key, required this.feedback});

  @override
  Widget build(BuildContext context) {
    final scoreColor = AppColors.forScore(feedback.overallScore);

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Your Results'),
      //   automaticallyImplyLeading: false,
      // ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ScreenPadding(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      /* ---- Hero score ---- */
                      Center(
                        child: Column(
                          children: [
                            ScoreRing(
                              score: feedback.overallScore,
                              size: 160,
                              label: 'out of 100',
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: scoreColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: scoreColor.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                feedback.verdict,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: scoreColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      /* ---- Summary ---- */
                      if (feedback.summary.isNotEmpty)
                        AppCard(
                          child: Text(
                            feedback.summary,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      const SizedBox(height: 28),

                      /* ---- Breakdown chart ---- */
                      const Text(
                        'Score breakdown',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ScoreBreakdownChart(scores: feedback.breakdown),
                      const SizedBox(height: 32),

                      /* ---- Strengths ---- */
                      InsightList(
                        title: 'What went well',
                        items: feedback.strengths,
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                      ),
                      const SizedBox(height: 24),

                      /* ---- Improvements ---- */
                      InsightList(
                        title: 'Work on this',
                        items: feedback.improvements,
                        icon: Icons.trending_up_rounded,
                        color: AppColors.warning,
                      ),

                      /* ---- Filler words ---- */
                      if (feedback.fillerWords.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text(
                          'Filler words detected',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: feedback.fillerWords
                              .map((w) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              w,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),

            /* ---- Actions ---- */
            /* ---- Actions ---- */
            ScreenPadding(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20, top: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PrimaryButton(
                      label: 'Practice again',
                      icon: Icons.refresh_rounded,
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.home,
                              (r) => false,
                        );
                        Navigator.pushNamed(context, AppRoutes.setup);
                      },
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.home,
                              (r) => false,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Back to home',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}