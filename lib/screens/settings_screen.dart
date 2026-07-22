import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          // Profile card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.amber,
                  child: Text(appState.profile.initials, style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800, fontSize: 20)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appState.profile.name, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text('${appState.profile.course} · ${appState.profile.level}', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _showEditProfileSheet(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Appearance'),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Theme', style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      _themeOption(context, 'Light', Icons.light_mode_outlined, ThemeMode.light, appState),
                      const SizedBox(width: 10),
                      _themeOption(context, 'Dark', Icons.dark_mode_outlined, ThemeMode.dark, appState),
                      const SizedBox(width: 10),
                      _themeOption(context, 'System', Icons.brightness_auto_outlined, ThemeMode.system, appState),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  title: Text('Notifications', style: theme.textTheme.titleMedium),
                  subtitle: Text('Deadline & attendance alerts', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                  value: appState.notificationsEnabled,
                  activeColor: AppColors.amber,
                  onChanged: appState.toggleNotifications,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Text size', style: theme.textTheme.titleMedium),
                          Text('${(appState.textScale * 100).round()}%', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                        ],
                      ),
                      Slider(
                        value: appState.textScale,
                        min: 0.85,
                        max: 1.3,
                        divisions: 9,
                        activeColor: AppColors.amber,
                        onChanged: appState.setTextScale,
                      ),
                      Text('Improves readability across the app (accessibility)', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Account'),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(18)),
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.coral),
              title: Text('Log out', style: theme.textTheme.titleMedium?.copyWith(color: AppColors.coral)),
              onTap: () async {
                await appState.logout();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeOption(BuildContext context, String label, IconData icon, ThemeMode mode, AppState appState) {
    final theme = Theme.of(context);
    final selected = appState.themeMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => appState.setThemeMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : (theme.brightness == Brightness.light ? const Color(0xFFF7F4EC) : AppColors.inkDarkSurfaceAlt),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : AppColors.slate),
              const SizedBox(height: 4),
              Text(label, style: theme.textTheme.labelSmall?.copyWith(color: selected ? Colors.white : AppColors.slate)),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    final appState = context.read<AppState>();
    final nameCtrl = TextEditingController(text: appState.profile.name);
    final courseCtrl = TextEditingController(text: appState.profile.course);
    final levelCtrl = TextEditingController(text: appState.profile.level);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Theme.of(ctx).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit profile', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 18),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full name')),
              const SizedBox(height: 14),
              TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: 'Course of study')),
              const SizedBox(height: 14),
              TextField(controller: levelCtrl, decoration: const InputDecoration(labelText: 'Level')),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    appState.updateProfile(name: nameCtrl.text, course: courseCtrl.text, level: levelCtrl.text);
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
