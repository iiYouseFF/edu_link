class AppUser {
  final String id;
  final String role;
  final String fullName;
  final String? phone;
  final String? avatarUrl;
  final DateTime createdAt;
  final String? subject;
  final String? bio;
  final bool isVerified;

  const AppUser({
    required this.id,
    required this.role,
    required this.fullName,
    this.phone,
    this.avatarUrl,
    required this.createdAt,
    this.subject,
    this.bio,
    this.isVerified = false,
  });

  bool get isTeacher => role == 'teacher';
  bool get isStudent => role == 'student';
  bool get isParent => role == 'parent';

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final tp = map['teacher_profiles'];
    final teacherProfile = tp is List ? (tp.isNotEmpty ? tp[0] : null) : tp;
    return AppUser(
      id: map['id'],
      role: map['role'],
      fullName: map['full_name'],
      phone: map['phone'],
      avatarUrl: map['avatar_url'],
      createdAt: DateTime.parse(map['created_at']),
      subject: teacherProfile?['subject'],
      bio: teacherProfile?['bio'],
      isVerified: teacherProfile?['is_verified'] ?? false,
    );
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.substring(0, fullName.length.clamp(0, 2)).toUpperCase();
  }
}
