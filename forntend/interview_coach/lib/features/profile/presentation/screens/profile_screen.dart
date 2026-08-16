import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/layout/screen_padding.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../widgets/profile_header.dart';
import '../widgets/settings_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (p, c) => c.status == AuthStatus.unauthenticated,
        listener: (context, state) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
                (r) => false,
          );
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final user = state.user;
            if (user == null) return const SizedBox.shrink();

            return SafeArea(
              child: SingleChildScrollView(
                child: ScreenPadding(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      ProfileHeader(
                        name: user.displayName ?? 'User',
                        email: user.email ?? '',
                        initials: user.initials,
                        photoUrl: user.photoUrl,
                      ),
                      const SizedBox(height: 36),

                      const _SectionLabel('About'),
                      SettingsTile(
                        icon: Icons.bolt_rounded,
                        title: 'Powered by Groq',
                        subtitle: 'Whisper · Llama 3.3 · Orpheus TTS',
                        onTap: null,
                      ),
                      SettingsTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Your recordings',
                        subtitle:
                        'Audio is transcribed and deleted immediately. Only text is stored.',
                        onTap: null,
                      ),
                      SettingsTile(
                        icon: Icons.info_outline_rounded,
                        title: 'Version',
                        subtitle: '1.0.0',
                        onTap: null,
                      ),
                      const SizedBox(height: 28),

                      const _SectionLabel('Account'),
                      SettingsTile(
                        icon: Icons.logout_rounded,
                        title: 'Sign out',
                        color: AppColors.danger,
                        onTap: () => _confirmSignOut(context),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    final bloc = context.read<AuthBloc>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Sign out?'),
        content: const Text('Your interview history will stay saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              bloc.add(AuthSignOutRequested());
            },
            child: const Text(
              'Sign out',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}