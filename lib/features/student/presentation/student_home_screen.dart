import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/core/utils/date_utils.dart';
import 'package:edu_link/shared/widgets/glass_card.dart';
import 'package:edu_link/shared/widgets/status_chip.dart';
import 'package:edu_link/shared/widgets/empty_state.dart';
import 'package:edu_link/features/auth/presentation/auth_provider.dart';
import '../data/student_repository.dart';

final studentRepoProvider = Provider((_) => StudentRepository());

final studentGroupsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return ref.read(studentRepoProvider).getStudentGroups(userId);
});

final studentAssignmentsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return ref.read(studentRepoProvider).getUpcomingAssignments(userId);
});

final currentSessionProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  return ref.read(studentRepoProvider).getCurrentSessionForStudent(userId);
});

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final groupsAsync = ref.watch(studentGroupsProvider);
    final assignmentsAsync = ref.watch(studentAssignmentsProvider);
    final sessionAsync = ref.watch(currentSessionProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(studentGroupsProvider);
            ref.invalidate(studentAssignmentsProvider);
            ref.invalidate(currentSessionProvider);
          },
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: CustomScrollView(
            slivers: [
              // ── Header ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: profileAsync.when(
                    loading: () => const SizedBox(height: 60),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (profile) => profile == null
                        ? const SizedBox.shrink()
                        : Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back,',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: AppColors.onSurfaceVariant),
                                  ),
                                  Text(
                                    profile.fullName.split(' ').first,
                                    style: Theme.of(context).textTheme.displaySmall,
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: IconButton(
                                  onPressed: () => context.push('/notifications'),
                                  icon: const Icon(Icons.notifications_outlined),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              // ── My QR Code ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: profileAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (profile) {
                      if (profile == null) return const SizedBox.shrink();
                      return _QrCodeCard(studentId: profile.id, studentName: profile.fullName);
                    },
                  ),
                ),
              ),

              // ── Active Session Alert ──
              SliverToBoxAdapter(
                child: sessionAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (session) {
                    if (session == null) return const SizedBox.shrink();
                    return _ActiveSessionBanner(session: session);
                  },
                ),
              ),

              // ── Upcoming Assignments ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    children: [
                      Text('Upcoming Assignments',
                          style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      TextButton(
                        onPressed: () {},
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                ),
              ),
              assignmentsAsync.when(
                loading: () => const SliverToBoxAdapter(
                    child: Center(child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ))),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                data: (assignments) {
                  if (assignments.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.assignment_outlined,
                        title: 'No upcoming assignments',
                        subtitle: 'You\'re all caught up!',
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _AssignmentTile(assignment: assignments[i]),
                      childCount: assignments.length,
                    ),
                  );
                },
              ),

              // ── My Groups ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Text('My Groups', style: Theme.of(context).textTheme.titleMedium),
                ),
              ),
              groupsAsync.when(
                loading: () => const SliverToBoxAdapter(
                    child: Center(child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ))),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                data: (groups) {
                  if (groups.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.group_outlined,
                        title: 'No groups yet',
                        subtitle: 'Ask your teacher for an invite code',
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _GroupTile(group: groups[i]),
                      childCount: groups.length,
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// QR CODE CARD
// ═══════════════════════════════════════════════

class _QrCodeCard extends StatelessWidget {
  final String studentId;
  final String studentName;

  const _QrCodeCard({required this.studentId, required this.studentName});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.qr_code_2_rounded,
                    color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My Attendance QR',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      'Show this to your teacher to check in',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: QrImageView(
              data: studentId,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.circle,
                color: AppColors.surface,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.circle,
                color: AppColors.surface,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            studentName,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Text(
              'Scan to attend',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// ACTIVE SESSION BANNER
// ═══════════════════════════════════════════════

class _ActiveSessionBanner extends StatelessWidget {
  final Map<String, dynamic> session;

  const _ActiveSessionBanner({required this.session});

  @override
  Widget build(BuildContext context) {
    final group = session['class_groups'];
    final startTime = session['start_time']?.toString().substring(0, 5) ?? '';
    final endTime = session['end_time']?.toString().substring(0, 5) ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.success.withValues(alpha: 0.15),
              AppColors.success.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.live_tv_rounded,
                  color: AppColors.success, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Session',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.success,
                        ),
                  ),
                  Text(
                    group?['name'] ?? 'Unknown Group',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '$startTime - $endTime',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            StatusChip(label: 'LIVE', type: StatusType.success),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// ASSIGNMENT TILE
// ═══════════════════════════════════════════════

class _AssignmentTile extends StatelessWidget {
  final Map<String, dynamic> assignment;

  const _AssignmentTile({required this.assignment});

  @override
  Widget build(BuildContext context) {
    final dueAt = DateTime.parse(assignment['due_at']);
    final isOverdue = AppDateUtils.isOverdue(dueAt);
    final group = assignment['class_groups'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: GlassCard(
        onTap: () => context.push('/assignment/${assignment['id']}'),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isOverdue
                    ? AppColors.error.withValues(alpha: 0.1)
                    : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.assignment_outlined,
                color: isOverdue ? AppColors.error : AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment['title'],
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    group?['name'] ?? '',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(
                  label: AppDateUtils.countdown(dueAt),
                  type: isOverdue ? StatusType.error : StatusType.warning,
                  small: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// GROUP TILE
// ═══════════════════════════════════════════════

class _GroupTile extends StatelessWidget {
  final Map<String, dynamic> group;

  const _GroupTile({required this.group});

  @override
  Widget build(BuildContext context) {
    final groupData = group['class_groups'];
    final teacher = groupData?['profiles'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: GlassCard(
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.group_rounded,
                  color: AppColors.secondary, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    groupData?['name'] ?? 'Unknown Group',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                  ),
                  Text(
                    teacher?['full_name'] ?? '',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                groupData?['subject'] ?? '',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

