/// A single enrolled course, tracked for attendance.
/// Stored in the `courses` table in Supabase (Postgres), one row per course,
/// scoped to the owning user via `user_id` + Row Level Security.
class Course {
  final String id;
  String name;
  String code;
  int colorIndex;
  int attended;
  int total;

  Course({
    required this.id,
    required this.name,
    required this.code,
    required this.colorIndex,
    this.attended = 0,
    this.total = 0,
  });

  double get percentage => total == 0 ? 0 : (attended / total) * 100;

  bool get isAtRisk => total > 0 && percentage < 75;

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'name': name,
        'code': code,
        'color_index': colorIndex,
        'attended': attended,
        'total': total,
      };

  factory Course.fromMap(Map<String, dynamic> map) => Course(
        id: map['id'].toString(),
        name: map['name'] ?? '',
        code: map['code'] ?? '',
        colorIndex: map['color_index'] ?? 0,
        attended: map['attended'] ?? 0,
        total: map['total'] ?? 0,
      );
}
