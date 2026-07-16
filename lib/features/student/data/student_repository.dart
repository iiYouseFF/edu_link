import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';

class StudentRepository {
  Future<List<Map<String, dynamic>>> getStudentGroups(String studentId) async {
    return supabase
        .from('group_members')
        .select('*, class_groups(*, profiles!teacher_id(full_name, avatar_url))')
        .eq('student_id', studentId)
        .eq('status', 'active');
  }

  Future<List<Map<String, dynamic>>> getUpcomingAssignments(String studentId) async {
    final memberships = await supabase
        .from('group_members')
        .select('group_id')
        .eq('student_id', studentId)
        .eq('status', 'active');

    if (memberships.isEmpty) return [];

    final groupIds = memberships.map((m) => m['group_id'] as String).toList();

    return supabase
        .from('assignments')
        .select('*, class_groups(name), assignment_attachments(*)')
        .inFilter('group_id', groupIds)
        .gte('due_at', DateTime.now().toIso8601String())
        .order('due_at', ascending: true)
        .limit(10);
  }

  Future<List<Map<String, dynamic>>> getRecentGrades(String studentId) async {
    return supabase
        .from('grades')
        .select('*, submissions!inner(student_id, assignments(title, group_id))')
        .eq('submissions.student_id', studentId)
        .order('graded_at', ascending: false)
        .limit(5);
  }

  Future<Map<String, dynamic>?> getCurrentSessionForStudent(String studentId) async {
    final memberships = await supabase
        .from('group_members')
        .select('group_id')
        .eq('student_id', studentId)
        .eq('status', 'active');

    if (memberships.isEmpty) return null;

    final groupIds = memberships.map((m) => m['group_id'] as String).toList();

    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final sessions = await supabase
        .from('class_sessions')
        .select('*, class_groups(name)')
        .inFilter('group_id', groupIds)
        .eq('session_date', todayStr)
        .limit(1);

    return sessions.isNotEmpty ? sessions.first : null;
  }
}
