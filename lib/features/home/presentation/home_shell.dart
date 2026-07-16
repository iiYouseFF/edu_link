import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/core/supabase/supabase_client.dart';
import 'package:edu_link/features/auth/presentation/auth_provider.dart';

class HomeShell extends ConsumerWidget {
  final Widget child;

  const HomeShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTeacher = ref.watch(isTeacherProvider);
    final location = GoRouterState.of(context).matchedLocation;

    final teacherTabs = [
      _NavItem(Icons.dashboard_rounded, 'Home', '/home'),
      _NavItem(Icons.qr_code_scanner_rounded, 'Scan', '/qr-scanner'),
      _NavItem(Icons.calendar_month_rounded, 'Sessions', '/attendance-tab'),
      _NavItem(Icons.forum_rounded, 'Community', '/community'),
      _NavItem(Icons.person_rounded, 'Profile', '/profile'),
    ];

    final studentTabs = [
      _NavItem(Icons.home_rounded, 'Home', '/home'),
      _NavItem(Icons.menu_book_rounded, 'Groups', '/assignments'),
      _NavItem(Icons.forum_rounded, 'Community', '/community'),
      _NavItem(Icons.person_rounded, 'Profile', '/profile'),
    ];

    final tabs = isTeacher ? teacherTabs : studentTabs;

    final currentIndex = tabs.indexWhere((t) => location.startsWith(t.route));
    final effectiveIndex = currentIndex == -1 ? 0 : currentIndex;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.outlineVariant, width: 0.5),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: tabs.asMap().entries.map((entry) {
                final i = entry.key;
                final nav = entry.value;
                final isActive = i == currentIndex;

                if (nav.route == '/qr-scanner') {
                  return GestureDetector(
                    onTap: () => context.push('/qr-scanner'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        boxShadow: [AppColors.glowShadow],
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.surface,
                        size: 24,
                      ),
                    ),
                  );
                }

                return GestureDetector(
                  onTap: () {
                    if (!isActive) context.go(nav.route);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 64,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          nav.icon,
                          color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          nav.label,
                          style: TextStyle(
                            fontFamily: 'NunitoSans',
                            fontSize: 10,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(height: 4),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              boxShadow: [AppColors.glowShadow],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;

  _NavItem(this.icon, this.label, this.route);
}
