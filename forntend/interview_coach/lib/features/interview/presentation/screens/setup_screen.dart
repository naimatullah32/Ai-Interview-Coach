import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes/app_router.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../../core/widgets/inputs/selection_chips.dart';
import '../../../../core/widgets/layout/screen_padding.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/setup_cubit.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SetupCubit(),
      child: const _SetupView(),
    );
  }
}

class _SetupView extends StatelessWidget {
  const _SetupView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Interview')),
      body: SafeArea(
        child: BlocBuilder<SetupCubit, SetupState>(
          builder: (context, state) {
            final cubit = context.read<SetupCubit>();

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: ScreenPadding(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          const _SectionLabel('Which role?'),
                          SelectionChips(
                            options: AppConstants.popularRoles,
                            selected:
                            state.customRole.isEmpty ? state.role : '',
                            onSelected: cubit.selectRole,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            onChanged: cubit.setCustomRole,
                            decoration: const InputDecoration(
                              hintText: 'Or type a custom role…',
                              prefixIcon: Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          const _SectionLabel('Experience level'),
                          SelectionChips(
                            options: AppConstants.experienceLevels,
                            selected: state.experienceLevel,
                            onSelected: cubit.selectLevel,
                            labelBuilder: (v) =>
                            v[0].toUpperCase() + v.substring(1),
                          ),
                          const SizedBox(height: 32),

                          const _SectionLabel('How many questions?'),
                          SelectionChips(
                            options: AppConstants.questionCountOptions,
                            selected: '${state.totalQuestions}',
                            onSelected: (v) {
                              final parsed = int.tryParse(v);
                              if (parsed != null) cubit.setQuestionCount(parsed);
                            },
                            labelBuilder: (v) => '$v questions',
                          ),
                          const SizedBox(height: 28),

                          const _TipCard(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                ScreenPadding(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20, top: 8),
                    child: PrimaryButton(
                      label: 'Start Interview',
                      icon: Icons.play_arrow_rounded,
                      onPressed:
                      state.isValid ? () => _start(context, state) : null,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _start(BuildContext context, SetupState state) {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;

    final args = SessionArgs(
      userId: user.uid,
      role: state.finalRole,
      experienceLevel: state.experienceLevel,
      totalQuestions: state.totalQuestions,
    );

    debugPrint('🎯 Setup -> $args');

    Navigator.pushNamed(context, AppRoutes.session, arguments: args);
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: AppColors.primary, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Speak for at least 20–30 seconds per answer. Find a quiet spot — background noise affects transcription.',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}