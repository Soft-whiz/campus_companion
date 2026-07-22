/// Stored in the `profiles` table in Supabase — one row per user, keyed by
/// the same id as Supabase Auth's user id.
class UserProfile {
  String name;
  String email;
  String course;
  String level; // e.g. "300 Level"
  String role; // 'student' | 'admin' | 'lecturer'

  UserProfile({
    required this.name,
    required this.email,
    this.course = 'Undeclared',
    this.level = '100 Level',
    this.role = 'student',
  });

  bool get canPostAnnouncements => role == 'admin' || role == 'lecturer';

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  Map<String, dynamic> toMap(String id) => {
        'id': id,
        'name': name,
        'email': email,
        'course': course,
        'level': level,
        'role': role,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        name: map['name'] ?? '',
        email: map['email'] ?? '',
        course: map['course'] ?? 'Undeclared',
        level: map['level'] ?? '100 Level',
        role: map['role'] ?? 'student',
      );
}
