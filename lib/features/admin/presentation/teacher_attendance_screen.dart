import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:edu_link/core/theme/app_theme.dart';
import 'package:edu_link/core/supabase/supabase_client.dart';
import 'package:edu_link/core/utils/date_utils.dart';
import 'package:edu_link/shared/widgets/glass_card.dart';
import 'package:edu_link/shared/widgets/status_chip.dart';
import 'package:edu_link/shared/widgets/user_avatar.dart';
import 'package:edu_link/shared/widgets/empty_state.dart';
import 'package:edu_link/features/auth/presentation/auth_provider.dart';
import 'package:edu_link/features/student/presentation/qr_scanner_screen.dart';

final teacherSessionsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return [];
  return _fetchTeacherSessions(userId);
});

Future<List<Map<String, dynamic>>> _fetchTeacherSessions(String teacherId) async {
  final groups = await supabase
      .from('class_groups')
      .select('id')
      .eq('teacher_id', teacherId);

  if (groups.isEmpty) return [];

  final groupIds = groups.map((g) => g['id'] as String).toList();

  return supabase
      .from('class_sessions')
      .select('*, class_groups(name, subject), attendance_records(*, profiles!student_id(full_name, avatar_url))')
      .inFilter('group_id', groupIds)
      .order('session_date', ascending: false)
      .limit(30);
}

class TeacherAttendanceScreen extends ConsumerWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(teacherSessionsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(teacherSessionsProvider),
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Text('Attendance', style: Theme.of(context).textTheme.displaySmall),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: () => context.push('/attendance'),
                          icon: const Icon(Icons.calendar_month_rounded, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Text(
                    'Scan student QR codes to mark attendance',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                ),
              ),
              sessionsAsync.when(
                loading: () => const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('Error: $e')),
                ),
                data: (sessions) {
                  if (sessions.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.event_available_rounded,
                        title: 'No sessions yet',
                        subtitle: 'Create a class session to start marking attendance',
                      ),
                    );
                  }

                  // Group by date
                  final grouped = <String, List<Map<String, dynamic>>>{};
                  for (final s in sessions) {
                    final date = s['session_date'].toString();
                    grouped.putIfAbsent(date, () => []).add(s);
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final date = grouped.keys.elementAt(i);
                        final dateSessions = grouped[date]!;
                        return _SessionDayGroup(
                          date: date,
                          sessions: dateSessions,
                        );
                      },
                      childCount: grouped.length,
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      floatingActionButton: QrScannerFab(
        onPressed: () => context.push('/qr-scanner'),
      ),
    );
  }
}

class _SessionDayGroup extends StatelessWidget {
  final String date;
  final List<Map<String, dynamic>> sessions;

  const _SessionDayGroup({required this.date, required this.sessions});

  @override
  Widget build(BuildContext context) {
    final dateObj = DateTime.parse(date);
    final isToday = DateUtils.isSameDay(dateObj, DateTime.now());

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isToday
                    ? 'Today'
                    : AppDateUtils.dayOfWeek(dateObj),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isToday ? AppColors.primary : AppColors.onSurfaceVariant,
                    ),
              ),
              const SizedBox(width: 8),
              Text(
                AppDateUtils.full(dateObj),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...sessions.map((s) => _SessionCard(session: s)),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final Map<String, dynamic> session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final group = session['class_groups'];
    final attendance = session['attendance_records'] as List? ?? [];
    final presentCount = attendance.where((a) => a['status'] == 'present').length;
    final totalCount = attendance.length;
    final startTime = session['start_time']?.toString().substring(0, 5) ?? '';
    final endTime = session['end_time']?.toString().substring(0, 5) ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        onTap: () => context.push('/mark-attendance/${session['id']}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.tertiary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.class_rounded,
                      color: AppColors.tertiary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group?['name'] ?? 'Session',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '$startTime - $endTime',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (totalCount > 0)
                  StatusChip(
                    label: '$presentCount/$totalCount',
                    type: presentCount == totalCount
                        ? StatusType.success
                        : StatusType.warning,
                    small: true,
                  ),
              ],
            ),
            if (attendance.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: attendance.take(8).map((a) {
                  final student = a['profiles'];
                  return UserAvatar(
                    url: student?['avatar_url'],
                    radius: 14,
                    initials: _getInitials(student?['full_name'] ?? '?'),
                  );
                }).toList(),
              ),
              if (attendance.length > 8)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+${attendance.length - 8} more',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }
}
