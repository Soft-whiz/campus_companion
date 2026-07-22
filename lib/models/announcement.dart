/// Stored in the shared `announcements` table — readable by every signed-in
/// student, but only insertable/deletable by accounts with role `admin` or
/// `lecturer` (enforced by Postgres Row Level Security policies, not just
/// the client — see schema.sql).
class Announcement {
  final String id;
  final String title;
  final String body;
  final String category; // School, Class, Event, Exam
  final DateTime postedAt;
  final String postedBy;

  Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.postedAt,
    this.postedBy = 'Admin',
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'body': body,
        'category': category,
        'posted_by': postedBy,
      };

  factory Announcement.fromMap(Map<String, dynamic> map) => Announcement(
        id: map['id'].toString(),
        title: map['title'] ?? '',
        body: map['body'] ?? '',
        category: map['category'] ?? 'School',
        postedAt: map['posted_at'] != null ? DateTime.parse(map['posted_at']).toLocal() : DateTime.now(),
        postedBy: map['posted_by'] ?? 'Admin',
      );
}
