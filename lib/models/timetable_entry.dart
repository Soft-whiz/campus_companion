/// Stored in the `timetable` table in Supabase.
class TimetableEntry {
  final String id;
  String day; // Mon, Tue, Wed, Thu, Fri
  String startTime; // "09:00"
  String endTime; // "10:00"
  String course;
  String room;
  int colorIndex;

  TimetableEntry({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.course,
    required this.room,
    this.colorIndex = 0,
  });

  Map<String, dynamic> toMap(String userId) => {
        'user_id': userId,
        'day': day,
        'start_time': startTime,
        'end_time': endTime,
        'course': course,
        'room': room,
        'color_index': colorIndex,
      };

  factory TimetableEntry.fromMap(Map<String, dynamic> map) => TimetableEntry(
        id: map['id'].toString(),
        day: map['day'] ?? 'Mon',
        startTime: map['start_time'] ?? '09:00',
        endTime: map['end_time'] ?? '10:00',
        course: map['course'] ?? '',
        room: map['room'] ?? 'TBA',
        colorIndex: map['color_index'] ?? 0,
      );
}
