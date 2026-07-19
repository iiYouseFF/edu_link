import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/shared/widgets/glass_card.dart';
import 'package:edu_link/shared/widgets/user_avatar.dart';
import 'package:edu_link/shared/widgets/status_chip.dart';
import 'auth_provider.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (profile) {
          if (profile == null) return const SizedBox.shrink();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GlassCard(
                  child: Column(
                    children: [
                      UserAvatar(
                        url: profile.avatarUrl,
                        radius: 40,
                        initials: profile.initials,
                      ),
                      const SizedBox(height: 16),
                      Text(profile.fullName,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 4),
                      StatusChip(
                        label: profile.role.toUpperCase(),
                        type: profile.isTeacher
                            ? StatusType.info
                            : StatusType.success,
                      ),
                      if (profile.isTeacher && profile.subject != null) ...[
                        const SizedBox(height: 8),
                        Text(profile.subject!,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Icons.edit_rounded,
                  title: 'Edit Profile',
                  onTap: () => context.push('/edit-profile'),
                ),
                _SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  onTap: () => context.push('/notifications'),
                ),
                if (profile.isTeacher) ...[
                  _SettingsTile(
                    icon: Icons.verified_rounded,
                    title: profile.isVerified ? 'Verified Teacher' : 'Teacher Verification',
                    subtitle: profile.isVerified ? 'Your account is verified' : 'Get verified to post in the community',
                    onTap: () => context.push('/teacher-verification'),
                    badge: profile.isVerified ? 'Verified' : null,
                  ),
                ],
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  onTap: () {},
                ),
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {},
                ),
                const SizedBox(height: 16),
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  title: 'Sign Out',
                  color: AppColors.error,
                  onTap: () async {
                    await ref.read(authRepositoryProvider).logout();
                    if (context.mounted) {
                      ref.invalidate(currentUserProfileProvider);
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? color;
  final String? badge;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.color,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.onSurface;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: effectiveColor, size: 22),
        title: Text(title,
            style: TextStyle(color: effectiveColor, fontFamily: 'NunitoSans', fontWeight: FontWeight.w500)),
        subtitle: subtitle != null
            ? Text(subtitle!, style: Theme.of(context).textTheme.bodySmall)
            : null,
        trailing: badge != null
            ? StatusChip(label: badge!, type: StatusType.success, small: true)
            : Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.onSurfaceVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: AppColors.surfaceLight.withValues(alpha: 0.3),
      ),
    );
  }
}
