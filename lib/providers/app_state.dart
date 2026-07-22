import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/course.dart';
import '../models/task_item.dart';
import '../models/announcement.dart';
import '../models/gpa_entry.dart';
import '../models/timetable_entry.dart';
import '../models/chat_message.dart';
import '../models/user_profile.dart';

/// Client-side gate for creating a lecturer/admin account during sign-up.
/// Fine for a class prototype, but not a real security boundary on its own —
/// the actual enforcement is the Row Level Security policy in schema.sql,
/// which only lets a genuinely-admin/lecturer profile write to
/// `announcements`. A real deployment should verify this server-side
/// (a Supabase Edge Function) before setting role on the profile row.
const String kAdminInviteCode = 'CAMPUS-ADMIN-2026';

/// Single source of truth for the app, backed by Supabase:
/// - Supabase Auth for real login/sign-up (session persists automatically)
/// - Postgres tables (via Supabase) for per-user data (courses, tasks, GPA,
///   timetable), each row scoped to its owner by Row Level Security
/// - A shared `announcements` table, readable by every signed-in user but
///   writable only by accounts with role `admin`/`lecturer` — enforced by
///   Postgres policies in schema.sql, not just the client.
class AppState extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  AppState() {
    _supabase.auth.onAuthStateChange.listen(_onAuthChanged);
    // onAuthStateChange doesn't always fire immediately with the persisted
    // session on startup on every platform, so check directly too.
    final existing = _supabase.auth.currentSession;
    if (existing != null) {
      _onAuthChanged(AuthState(AuthChangeEvent.initialSession, existing));
    } else {
      authReady = true;
    }
  }

  // ---------------------------------------------------------------------
  // Auth state
  // ---------------------------------------------------------------------
  bool isLoggedIn = false;
  bool authReady = false; // true once the initial auth check completes
  UserProfile profile = UserProfile(name: '', email: '');

  final List<StreamSubscription> _subs = [];

  Future<void> _onAuthChanged(AuthState state) async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();

    final user = state.session?.user;
    if (user == null) {
      isLoggedIn = false;
      authReady = true;
      courses.clear();
      tasks.clear();
      gpaEntries.clear();
      timetable.clear();
      announcements.clear();
      notifyListeners();
      return;
    }

    final row = await _supabase.from('profiles').select().eq('id', user.id).maybeSingle();
    if (row != null) {
      profile = UserProfile.fromMap(row);
    } else {
      // Guards against a partially-created account.
      profile = UserProfile(name: user.email?.split('@').first ?? 'Student', email: user.email ?? '');
      await _supabase.from('profiles').insert(profile.toMap(user.id));
    }

    isLoggedIn = true;
    authReady = true;
    _listenToUserData(user.id);
    _listenToAnnouncements();
    notifyListeners();
  }

  String get _uid => _supabase.auth.currentUser?.id ?? '';

  Future<String?> login(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(email: email.trim(), password: password);
      return null;
    } on AuthException catch (e) {
      return _friendlyAuthError(e);
    }
  }

  Future<String?> signUp(
    String name,
    String email,
    String password, {
    bool asLecturer = false,
    String inviteCode = '',
  }) async {
    if (name.trim().isEmpty) return 'Enter your full name.';
    if (asLecturer && inviteCode.trim() != kAdminInviteCode) {
      return 'Invalid lecturer/admin invite code.';
    }
    try {
      final response = await _supabase.auth.signUp(email: email.trim(), password: password);
      final user = response.user;
      if (user == null) return 'Something went wrong. Try again.';
      final newProfile = UserProfile(
        name: name.trim(),
        email: email.trim(),
        role: asLecturer ? 'lecturer' : 'student',
      );
      await _supabase.from('profiles').insert(newProfile.toMap(user.id));
      profile = newProfile;
      return null;
    } on AuthException catch (e) {
      return _friendlyAuthError(e);
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  Future<void> updateProfile({String? name, String? course, String? level}) async {
    if (name != null && name.trim().isNotEmpty) profile.name = name.trim();
    if (course != null && course.trim().isNotEmpty) profile.course = course.trim();
    if (level != null && level.trim().isNotEmpty) profile.level = level.trim();
    notifyListeners();
    await _supabase.from('profiles').update(profile.toMap(_uid)).eq('id', _uid);
  }

  String _friendlyAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('invalid login credentials')) return 'Incorrect email or password.';
    if (msg.contains('already registered') || msg.contains('already exists')) return 'An account already exists for that email.';
    if (msg.contains('password') && msg.contains('6')) return 'Password must be at least 6 characters.';
    if (msg.contains('email') && msg.contains('invalid')) return 'Enter a valid email address.';
    return e.message;
  }

  // ---------------------------------------------------------------------
  // Settings (local-only — device preference, not synced)
  // ---------------------------------------------------------------------
  ThemeMode themeMode = ThemeMode.light;
  bool notificationsEnabled = true;
  double textScale = 1.0;

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void toggleNotifications(bool value) {
    notificationsEnabled = value;
    notifyListeners();
  }

  void setTextScale(double value) {
    textScale = value;
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Supabase-synced collections (realtime via .stream())
  // ---------------------------------------------------------------------
  final List<Course> courses = [];
  final List<TaskItem> tasks = [];
  final List<GpaEntry> gpaEntries = [];
  final List<TimetableEntry> timetable = [];
  final List<Announcement> announcements = [];

  void _listenToUserData(String uid) {
    _subs.add(
      _supabase.from('courses').stream(primaryKey: ['id']).eq('user_id', uid).listen((rows) {
        courses
          ..clear()
          ..addAll(rows.map(Course.fromMap));
        notifyListeners();
      }),
    );

    _subs.add(
      _supabase.from('tasks').stream(primaryKey: ['id']).eq('user_id', uid).listen((rows) {
        tasks
          ..clear()
          ..addAll(rows.map(TaskItem.fromMap));
        notifyListeners();
      }),
    );

    _subs.add(
      _supabase.from('gpa_entries').stream(primaryKey: ['id']).eq('user_id', uid).listen((rows) {
        gpaEntries
          ..clear()
          ..addAll(rows.map(GpaEntry.fromMap));
        notifyListeners();
      }),
    );

    _subs.add(
      _supabase.from('timetable').stream(primaryKey: ['id']).eq('user_id', uid).listen((rows) {
        timetable
          ..clear()
          ..addAll(rows.map(TimetableEntry.fromMap));
        notifyListeners();
      }),
    );
  }

  void _listenToAnnouncements() {
    _subs.add(
      _supabase.from('announcements').stream(primaryKey: ['id']).order('posted_at', ascending: false).listen((rows) {
        announcements
          ..clear()
          ..addAll(rows.map(Announcement.fromMap));
        notifyListeners();
      }),
    );
  }

  // ---------------------------------------------------------------------
  // Courses / Attendance
  // ---------------------------------------------------------------------
  double get overallAttendancePercent {
    final totalAttended = courses.fold<int>(0, (sum, c) => sum + c.attended);
    final totalClasses = courses.fold<int>(0, (sum, c) => sum + c.total);
    if (totalClasses == 0) return 0;
    return (totalAttended / totalClasses) * 100;
  }

  List<Course> get atRiskCourses => courses.where((c) => c.isAtRisk).toList();

  Future<void> markAttendance(String courseId, {required bool present}) async {
    final course = courses.firstWhere((c) => c.id == courseId);
    final newTotal = course.total + 1;
    final newAttended = course.attended + (present ? 1 : 0);
    await _supabase.from('courses').update({'total': newTotal, 'attended': newAttended}).eq('id', courseId);
  }

  Future<void> addCourse(String name, String code, int colorIndex) async {
    await _supabase.from('courses').insert(Course(id: '', name: name, code: code, colorIndex: colorIndex).toMap(_uid));
  }

  Future<void> editCourse(String id, {String? name, String? code, int? colorIndex}) async {
    final update = <String, dynamic>{};
    if (name != null && name.trim().isNotEmpty) update['name'] = name.trim();
    if (code != null && code.trim().isNotEmpty) update['code'] = code.trim();
    if (colorIndex != null) update['color_index'] = colorIndex;
    if (update.isEmpty) return;
    await _supabase.from('courses').update(update).eq('id', id);
  }

  Future<void> deleteCourse(String id) async {
    await _supabase.from('courses').delete().eq('id', id);
  }

  // ---------------------------------------------------------------------
  // Tasks / Assignments
  // ---------------------------------------------------------------------
  List<TaskItem> get pendingTasks => tasks.where((t) => !t.completed).toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<TaskItem> get completedTasks => tasks.where((t) => t.completed).toList();

  double get taskCompletionRate => tasks.isEmpty ? 0 : completedTasks.length / tasks.length;

  Future<void> addTask(String title, String subject, DateTime dueDate, Priority priority) async {
    await _supabase.from('tasks').insert(
          TaskItem(id: '', title: title, subject: subject, dueDate: dueDate, priority: priority).toMap(_uid),
        );
  }

  Future<void> toggleTask(String id) async {
    final task = tasks.firstWhere((t) => t.id == id);
    await _supabase.from('tasks').update({'completed': !task.completed}).eq('id', id);
  }

  Future<void> deleteTask(String id) async {
    await _supabase.from('tasks').delete().eq('id', id);
  }

  // ---------------------------------------------------------------------
  // GPA
  // ---------------------------------------------------------------------
  double get gpa {
    if (gpaEntries.isEmpty) return 0;
    final totalQuality = gpaEntries.fold<double>(0, (sum, e) => sum + e.qualityPoints);
    final totalUnits = gpaEntries.fold<double>(0, (sum, e) => sum + e.creditUnits);
    if (totalUnits == 0) return 0;
    return totalQuality / totalUnits;
  }

  Future<void> addGpaEntry(String course, double units, String grade) async {
    await _supabase.from('gpa_entries').insert(
          GpaEntry(id: '', course: course, creditUnits: units, grade: grade).toMap(_uid),
        );
  }

  Future<void> removeGpaEntry(String id) async {
    await _supabase.from('gpa_entries').delete().eq('id', id);
  }

  // ---------------------------------------------------------------------
  // Timetable
  // ---------------------------------------------------------------------
  Future<void> addTimetableEntry(TimetableEntry entry) async {
    await _supabase.from('timetable').insert(entry.toMap(_uid));
  }

  Future<void> removeTimetableEntry(String id) async {
    await _supabase.from('timetable').delete().eq('id', id);
  }

  // ---------------------------------------------------------------------
  // Announcements (admin/lecturer only can write — see schema.sql)
  // ---------------------------------------------------------------------
  Future<void> postAnnouncement(String title, String body, String category) async {
    await _supabase.from('announcements').insert(
          Announcement(id: '', title: title, body: body, category: category, postedAt: DateTime.now(), postedBy: profile.name).toMap(),
        );
  }

  Future<void> deleteAnnouncement(String id) async {
    await _supabase.from('announcements').delete().eq('id', id);
  }

  // ---------------------------------------------------------------------
  // AI Assistant (rule-based, local — no network call needed)
  // ---------------------------------------------------------------------
  final List<ChatMessage> chatMessages = [
    ChatMessage(text: "Hey! I'm your Campus Assistant 🎓 Ask me about your attendance, assignments, GPA, or today's timetable.", isUser: false, time: DateTime.now()),
  ];

  void sendChatMessage(String text) {
    if (text.trim().isEmpty) return;
    chatMessages.add(ChatMessage(text: text.trim(), isUser: true, time: DateTime.now()));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 500), () {
      chatMessages.add(ChatMessage(text: _generateReply(text.trim()), isUser: false, time: DateTime.now()));
      notifyListeners();
    });
  }

  String _generateReply(String input) {
    final q = input.toLowerCase();
    if (q.contains('attendance')) {
      return "Your overall attendance is ${overallAttendancePercent.toStringAsFixed(1)}%. "
          "${atRiskCourses.isEmpty ? 'You\'re above the 75% mark on every course — keep it up!' : 'Watch out for ${atRiskCourses.map((c) => c.code).join(', ')} — you\'re below 75% there.'}";
    }
    if (q.contains('assignment') || q.contains('task') || q.contains('deadline') || q.contains('due')) {
      final next = pendingTasks.isNotEmpty ? pendingTasks.first : null;
      if (next == null) return "You're all caught up — no pending tasks! 🎉";
      return "Your next deadline is \"${next.title}\" for ${next.subject}, due ${_friendlyDate(next.dueDate)}.";
    }
    if (q.contains('gpa') || q.contains('grade')) {
      return "Your current GPA is ${gpa.toStringAsFixed(2)} across ${gpaEntries.length} course(s).";
    }
    if (q.contains('timetable') || q.contains('class') || q.contains('schedule')) {
      final today = _weekdayShort(DateTime.now().weekday);
      final todays = timetable.where((t) => t.day == today).toList();
      if (todays.isEmpty) return "You have no classes on the timetable for today. Enjoy the free time!";
      return "Today you have: ${todays.map((t) => '${t.course} at ${t.startTime}').join(', ')}.";
    }
    if (q.contains('library')) {
      return "The main library is open 24/7 during exam periods, and 8am–10pm otherwise.";
    }
    if (q.contains('hello') || q.contains('hi') || q.contains('hey')) {
      return "Hey there! What can I help you sort out today — attendance, assignments, GPA, or your timetable?";
    }
    return "I can help with attendance, assignments, GPA, and your timetable. Try asking \"what's my attendance?\" or \"what's due next?\"";
  }

  String _friendlyDate(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'today';
    if (diff == 1) return 'tomorrow';
    if (diff < 0) return '${-diff} day(s) ago (overdue)';
    return 'in $diff day(s)';
  }

  String _weekdayShort(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[weekday - 1];
  }

  // ---------------------------------------------------------------------
  // Smart reminders — computed banners surfaced on the dashboard
  // ---------------------------------------------------------------------
  List<String> get smartReminders {
    final reminders = <String>[];
    for (final c in atRiskCourses) {
      reminders.add('⚠️ ${c.code} attendance is at ${c.percentage.toStringAsFixed(0)}% — below the 75% cutoff.');
    }
    for (final t in pendingTasks) {
      if (t.isOverdue) {
        reminders.add('⏰ "${t.title}" is overdue.');
      } else if (t.isDueSoon) {
        reminders.add('📌 "${t.title}" is due ${_friendlyDate(t.dueDate)}.');
      }
    }
    return reminders;
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
