/// Stored in the `gpa_entries` table in Supabase.
class GpaEntry {
  final String id;
  String course;
  double creditUnits;
  String grade; // A, B, C, D, E, F

  GpaEntry({
    required this.id,
    required this.course,
    required this.creditUnits,
    required this.grade,
  });

  double get gradePoint {
    switch (grade) {
      case 'A':
        return 5.0;
      case 'B':
        return 4.0;
      case 'C':
        return 3.0;
      case 'D':
        return 2.0;
      case 'E':
        return 1.0;
      default:
        return 0.0;
    }
  }

  double get qualityPoints => gradePoint * creditUnits;

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'course': course,
        'credit_units': creditUnits,
        'grade': grade,
      };

  factory GpaEntry.fromMap(Map<String, dynamic> map) => GpaEntry(
        id: map['id'].toString(),
        course: map['course'] ?? '',
        creditUnits: (map['credit_units'] ?? 0).toDouble(),
        grade: map['grade'] ?? 'A',
      );
}
