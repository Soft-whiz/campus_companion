import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'gpa_screen.dart';
import 'timetable_screen.dart';
import 'chatbot_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);
    final reminders = appState.smartReminders;

    return Scaffold(
      appBar: AppBar(
        title: Text('${_greeting()}, ${appState.profile.name.split(' ').first} 👋'),
        actions: [
          IconButton(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.amber,
              child: Text(appState.profile.initials, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => Future.delayed(const Duration(milliseconds: 600)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (reminders.isNotEmpty) ...[
              _ReminderBanner(reminder: reminders.first),
              const SizedBox(height: 18),
            ],
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                StatCard(
                  label: 'Attendance',
                  value: '${appState.overallAttendancePercent.toStringAsFixed(0)}%',
                  icon: Icons.event_available_outlined,
                  accent: AppColors.sage,
                ),
                StatCard(
                  label: 'Tasks due',
                  value: '${appState.pendingTasks.length}',
                  icon: Icons.checklist_outlined,
                  accent: AppColors.amber,
                ),
                StatCard(
                  label: 'GPA',
                  value: appState.gpa.toStringAsFixed(2),
                  icon: Icons.school_outlined,
                  accent: theme.colorScheme.primary,
                ),
                StatCard(
                  label: 'Announcements',
                  value: '${appState.announcements.length}',
                  icon: Icons.campaign_outlined,
                  accent: AppColors.coral,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(title: 'Quick actions'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _QuickAction(icon: Icons.smart_toy_outlined, label: 'AI Assistant', color: AppColors.ink, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatbotScreen())))),
                const SizedBox(width: 12),
                Expanded(child: _QuickAction(icon: Icons.calendar_view_week_outlined, label: 'Timetable', color: AppColors.sage, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TimetableScreen())))),
                const SizedBox(width: 12),
                Expanded(child: _QuickAction(icon: Icons.calculate_outlined, label: 'GPA Calc', color: AppColors.amber, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GpaScreen())))),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeader(title: 'Today\'s classes'),
            const SizedBox(height: 12),
            _TodayTimetable(appState: appState),
            const SizedBox(height: 24),
            SectionHeader(title: 'Up next'),
            const SizedBox(height: 12),
            if (appState.pendingTasks.isEmpty)
              const EmptyState(icon: Icons.celebration_outlined, title: 'All caught up', subtitle: 'No pending tasks right now.')
            else
              ...appState.pendingTasks.take(3).map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _MiniTaskRow(title: t.title, subject: t.subject, overdue: t.isOverdue),
                  )),
          ],
        ),
      ),
    );
  }
}

class _ReminderBanner extends StatelessWidget {
  final String reminder;
  const _ReminderBanner({required this.reminder});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amber.withOpacity(0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: AppColors.amber, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(reminder, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: theme.cardTheme.color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: theme.textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _MiniTaskRow extends StatelessWidget {
  final String title;
  final String subject;
  final bool overdue;

  const _MiniTaskRow({required this.title, required this.subject, required this.overdue});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          SubjectTab(color: overdue ? AppColors.coral : AppColors.amber, height: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(subject, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
              ],
            ),
          ),
          if (overdue) const TagChip(label: 'OVERDUE', color: AppColors.coral),
        ],
      ),
    );
  }
}

class _TodayTimetable extends StatelessWidget {
  final AppState appState;
  const _TodayTimetable({required this.appState});

  @override
  Widget build(BuildContext context) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = names[DateTime.now().weekday - 1];
    final classes = appState.timetable.where((t) => t.day == today).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final theme = Theme.of(context);

    if (classes.isEmpty) {
      return const EmptyState(icon: Icons.beach_access_outlined, title: 'No classes today', subtitle: 'Enjoy the free time or get ahead on tasks.');
    }

    return Column(
      children: classes
          .map((c) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    SubjectTab(color: AppColors.subjectTags[c.colorIndex % AppColors.subjectTags.length]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.course, style: theme.textTheme.titleMedium),
                          Text('${c.room}', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                        ],
                      ),
                    ),
                    Text('${c.startTime} – ${c.endTime}', style: theme.textTheme.labelLarge),
                  ],
                ),
              ))
          .toList(),
    );
  }
}
