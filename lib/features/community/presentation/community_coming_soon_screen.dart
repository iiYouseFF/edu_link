import 'package:flutter/material.dart';
import 'package:edu_link/core/theme/app_theme.dart';

class CommunityComingSoonScreen extends StatelessWidget {
  const CommunityComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [AppColors.glowShadow],
                  ),
                  child: const Icon(
                    Icons.forum_rounded,
                    color: AppColors.surface,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Community',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    'COMING SOON',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.secondary,
                          letterSpacing: 1.2,
                        ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Connect with fellow educators, share teaching strategies, and grow together.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        height: 1.6,
                      ),
                ),
                const SizedBox(height: 32),
                _FeaturePreview(
                  icon: Icons.article_rounded,
                  label: 'Professional Posts',
                ),
                const SizedBox(height: 12),
                _FeaturePreview(
                  icon: Icons.forum_rounded,
                  label: 'Topic Channels',
                ),
                const SizedBox(height: 12),
                _FeaturePreview(
                  icon: Icons.videocam_rounded,
                  label: 'Video Sharing',
                ),
                const SizedBox(height: 12),
                _FeaturePreview(
                  icon: Icons.verified_rounded,
                  label: 'Teacher Verification',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturePreview extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePreview({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
        const SizedBox(width: 10),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.6),
              ),
        ),
      ],
    );
  }
}

