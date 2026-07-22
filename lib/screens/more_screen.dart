import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'gpa_screen.dart';
import 'timetable_screen.dart';
import 'chatbot_screen.dart';
import 'settings_screen.dart';

/// A hub for secondary and bonus features — keeps the bottom nav to five
/// clear, core destinations while still surfacing everything else in one
/// predictable place.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    final items = [
      _MoreItem('AI Assistant', 'Ask about attendance, tasks & GPA', Icons.smart_toy_outlined, AppColors.ink, const ChatbotScreen()),
      _MoreItem('Timetable', 'Build your weekly class schedule', Icons.calendar_view_week_outlined, AppColors.sage, const TimetableScreen()),
      _MoreItem('GPA Calculator', 'Track grades & credit units', Icons.calculate_outlined, AppColors.amber, const GpaScreen()),
      _MoreItem('Settings', 'Theme, notifications & profile', Icons.settings_outlined, AppColors.coral, const SettingsScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.amber,
                  child: Text(appState.profile.initials, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appState.profile.name, style: theme.textTheme.titleMedium),
                      Text(appState.profile.email, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ...items.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: item.color.withOpacity(0.14), borderRadius: BorderRadius.circular(12)),
                    child: Icon(item.icon, color: item.color, size: 20),
                  ),
                  title: Text(item.title, style: theme.textTheme.titleMedium),
                  subtitle: Text(item.subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.slate),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => item.screen)),
                ),
              )),
        ],
      ),
    );
  }
}

class _MoreItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Widget screen;

  _MoreItem(this.title, this.subtitle, this.icon, this.color, this.screen);
}
