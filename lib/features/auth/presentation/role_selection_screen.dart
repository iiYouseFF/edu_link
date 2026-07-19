import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:edu_link/core/theme/app_theme.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [AppColors.glowShadow],
                ),
                child: const Icon(Icons.school_rounded, size: 40, color: AppColors.surface),
              ),
              const SizedBox(height: 24),
              Text('Welcome to Edu-Link', style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(height: 8),
              Text(
                'Your teaching command center',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
              const Spacer(flex: 2),
              Text(
                'How will you use Edu-Link?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              _RoleCard(
                icon: Icons.dashboard_rounded,
                title: "I'm a Teacher",
                subtitle: 'Manage students, payments & assignments',
                onTap: () => context.go('/register?role=teacher'),
              ),
              const SizedBox(height: 12),
              _RoleCard(
                icon: Icons.menu_book_rounded,
                title: "I'm a Student",
                subtitle: 'Join a class and submit homework',
                onTap: () => context.go('/student-join'),
              ),
              const SizedBox(height: 12),
              _RoleCard(
                icon: Icons.family_restroom_rounded,
                title: "I'm a Parent",
                subtitle: 'Track your child\'s progress',
                onTap: () => context.go('/student-join?role=parent'),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.go('/login'),
                child: Text(
                  'I already have an account',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontFamily: 'NunitoSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: AppColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
