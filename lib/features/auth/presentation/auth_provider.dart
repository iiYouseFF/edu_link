import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../data/auth_repository.dart';
import '../domain/app_user.dart';

final authRepositoryProvider = Provider((_) => AuthRepository());

final authStateProvider = StreamProvider<Session?>((ref) {
  return supabase.auth.onAuthStateChange.map((event) => event.session);
});

final currentUserProfileProvider =
    FutureProvider.autoDispose<AppUser?>((ref) async {
  final session = ref.watch(authStateProvider).value;
  if (session == null) return null;
  return ref.read(authRepositoryProvider).getProfile(session.user.id);
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.user.id;
});

final isTeacherProvider = Provider<bool>((ref) {
  final profile = ref.watch(currentUserProfileProvider).value;
  return profile?.isTeacher ?? false;
});
