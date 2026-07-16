import 'package:edu_link/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/role_selection_screen.dart';
import '../../features/auth/presentation/teacher_profile_setup_screen.dart';
import '../../features/auth/presentation/student_join_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/student/presentation/student_home_screen.dart';
import '../../features/student/presentation/qr_scanner_screen.dart';
import '../../features/admin/presentation/teacher_attendance_screen.dart';
import '../../features/admin/presentation/payment_dashboard_screen.dart';
import '../../features/admin/presentation/log_payment_screen.dart';
import '../../features/admin/presentation/attendance_calendar_screen.dart';
import '../../features/admin/presentation/mark_attendance_screen.dart';
import '../../features/admin/presentation/session_rate_screen.dart';
import '../../features/academic/presentation/assignments_list_screen.dart';
import '../../features/academic/presentation/create_assignment_screen.dart';
import '../../features/academic/presentation/assignment_detail_screen.dart';
import '../../features/academic/presentation/submissions_review_screen.dart';
import '../../features/academic/presentation/grading_screen.dart';
import '../../features/academic/presentation/submit_assignment_screen.dart';
import '../../features/academic/presentation/grade_view_screen.dart';
import '../../features/community/presentation/feed_screen.dart';
import '../../features/community/presentation/create_post_screen.dart';
import '../../features/community/presentation/post_detail_screen.dart';
import '../../features/community/presentation/teacher_verification_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/auth/presentation/profile_settings_screen.dart';
import '../../features/auth/presentation/edit_profile_screen.dart';
import '../../features/groups/presentation/create_group_screen.dart';
import '../../features/groups/presentation/group_detail_screen.dart';
import '../../features/groups/presentation/share_invite_code_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final session = authState.value;
      final isLoggedIn = session != null;
      final location = state.matchedLocation;

      final publicRoutes = [
        '/splash',
        '/role-selection',
        '/login',
        '/register',
        '/student-join',
        '/forgot-password',
      ];

      final isPublicRoute = publicRoutes.contains(location);

      if (!isLoggedIn && !isPublicRoute) return '/splash';
      if (isLoggedIn && isPublicRoute) return '/home';

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const _SplashScreen()),
      GoRoute(path: '/role-selection', builder: (c, s) => const RoleSelectionScreen()),
      GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
      GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
      GoRoute(path: '/student-join', builder: (c, s) => const StudentJoinScreen()),
      GoRoute(path: '/forgot-password', builder: (c, s) => const _ForgotPasswordPlaceholder()),
      GoRoute(path: '/teacher-setup', builder: (c, s) => const TeacherProfileSetupScreen()),
      GoRoute(path: '/profile-settings', builder: (c, s) => const ProfileSettingsScreen()),
      GoRoute(path: '/edit-profile', builder: (c, s) => const EditProfileScreen()),
      GoRoute(path: '/notifications', builder: (c, s) => const NotificationsScreen()),
      GoRoute(path: '/create-group', builder: (c, s) => const CreateGroupScreen()),
      GoRoute(path: '/group/:id', builder: (c, s) => GroupDetailScreen(groupId: s.pathParameters['id']!)),
      GoRoute(path: '/group/:id/invite', builder: (c, s) => ShareInviteCodeScreen(groupId: s.pathParameters['id']!)),
      GoRoute(path: '/group/:id/rates', builder: (c, s) => SessionRateScreen(groupId: s.pathParameters['id']!)),
      GoRoute(path: '/payments', builder: (c, s) => const PaymentDashboardScreen()),
      GoRoute(path: '/log-payment', builder: (c, s) => const LogPaymentScreen()),
      GoRoute(path: '/attendance', builder: (c, s) => const AttendanceCalendarScreen()),
      GoRoute(path: '/mark-attendance/:sessionId', builder: (c, s) => MarkAttendanceScreen(sessionId: s.pathParameters['sessionId']!)),
      GoRoute(path: '/qr-scanner', builder: (c, s) => const QrScannerScreen()),
      GoRoute(path: '/assignments', builder: (c, s) => const AssignmentsListScreen()),
      GoRoute(path: '/create-assignment', builder: (c, s) => const CreateAssignmentScreen()),
      GoRoute(path: '/assignment/:id', builder: (c, s) => AssignmentDetailScreen(assignmentId: s.pathParameters['id']!)),
      GoRoute(path: '/submissions/:assignmentId', builder: (c, s) => SubmissionsReviewScreen(assignmentId: s.pathParameters['assignmentId']!)),
      GoRoute(path: '/grading/:submissionId', builder: (c, s) => GradingScreen(submissionId: s.pathParameters['submissionId']!)),
      GoRoute(path: '/submit-assignment/:assignmentId', builder: (c, s) => SubmitAssignmentScreen(assignmentId: s.pathParameters['assignmentId']!)),
      GoRoute(path: '/grade/:submissionId', builder: (c, s) => GradeViewScreen(submissionId: s.pathParameters['submissionId']!)),
      GoRoute(path: '/feed', builder: (c, s) => const FeedScreen()),
      GoRoute(path: '/create-post', builder: (c, s) => const CreatePostScreen()),
      GoRoute(path: '/post/:id', builder: (c, s) => PostDetailScreen(postId: s.pathParameters['id']!)),
      GoRoute(path: '/teacher-verification', builder: (c, s) => const TeacherVerificationScreen()),
      ShellRoute(
        builder: (c, s, child) => HomeShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (c, s) => const _HomePlaceholder()),
          GoRoute(path: '/attendance-tab', builder: (c, s) => const TeacherAttendanceScreen()),
          GoRoute(path: '/community', builder: (c, s) => const FeedScreen()),
          GoRoute(path: '/profile', builder: (c, s) => const ProfileSettingsScreen()),
        ],
      ),
    ],
  );
});

class _SplashScreen extends ConsumerWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      auth.whenData((session) {
        if (session != null) {
          context.go('/home');
        } else {
          context.go('/role-selection');
        }
      });
    });
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _HomePlaceholder extends ConsumerWidget {
  const _HomePlaceholder();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTeacher = ref.watch(isTeacherProvider);
    if (isTeacher) {
      return const _TeacherDashboardPlaceholder();
    }
    return const StudentHomeScreen();
  }
}

class _TeacherDashboardPlaceholder extends StatelessWidget {
  const _TeacherDashboardPlaceholder();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text('Edu-Link', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text(
              'Your teaching command center',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                _QuickAction(
                  icon: Icons.group_add_rounded,
                  label: 'Groups',
                  color: AppColors.primary,
                  onTap: () => context.push('/create-group'),
                ),
                const SizedBox(width: 12),
                _QuickAction(
                  icon: Icons.payment_rounded,
                  label: 'Payments',
                  color: AppColors.success,
                  onTap: () => context.push('/payments'),
                ),
                const SizedBox(width: 12),
                _QuickAction(
                  icon: Icons.assignment_rounded,
                  label: 'Assignments',
                  color: AppColors.secondary,
                  onTap: () => context.push('/assignments'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _QuickAction(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan QR',
                  color: AppColors.tertiary,
                  onTap: () => context.push('/qr-scanner'),
                ),
                const SizedBox(width: 12),
                _QuickAction(
                  icon: Icons.calendar_month_rounded,
                  label: 'Attendance',
                  color: AppColors.warning,
                  onTap: () => context.push('/attendance-tab'),
                ),
                const SizedBox(width: 12),
                _QuickAction(
                  icon: Icons.forum_rounded,
                  label: 'Community',
                  color: AppColors.primary,
                  onTap: () => context.push('/community'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'NunitoSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForgotPasswordPlaceholder extends StatelessWidget {
  const _ForgotPasswordPlaceholder();
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Text('Forgot Password - Coming Soon')),
  );
}
