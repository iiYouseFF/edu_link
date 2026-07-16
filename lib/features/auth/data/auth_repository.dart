import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../domain/app_user.dart';

class AuthRepository {
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'role': role,
      },
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await supabase.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> logout() async => supabase.auth.signOut();

  Future<AppUser> getProfile(String userId) async {
    final data = await supabase
        .from('profiles')
        .select('*, teacher_profiles(*)')
        .eq('id', userId)
        .single();
    return AppUser.fromMap(data);
  }

  Future<void> updateProfile(String userId, Map<String, dynamic> fields) async {
    await supabase.from('profiles').update(fields).eq('id', userId);
  }

  Future<void> updateTeacherProfile(
      String userId, Map<String, dynamic> fields) async {
    await supabase.from('teacher_profiles').update(fields).eq('id', userId);
  }

  Stream<AuthState> get authStateStream => supabase.auth.onAuthStateChange;
}
