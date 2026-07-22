import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Object? startupError;
  try {
    if (SupabaseConfig.url.contains('YOUR-PROJECT-REF') || SupabaseConfig.anonKey.contains('YOUR-ANON-KEY')) {
      throw Exception(
        'lib/supabase_config.dart still has placeholder values. '
        'Fill in your real Supabase URL and anon key — see SUPABASE_SETUP.md.',
      );
    }
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  } catch (e) {
    // Shows a readable error instead of a blank screen if Supabase fails to
    // start — most commonly the config placeholders above not being filled in.
    startupError = e;
  }

  runApp(CampusCompanionApp(startupError: startupError));
}

class CampusCompanionApp extends StatelessWidget {
  final Object? startupError;
  const CampusCompanionApp({super.key, this.startupError});

  @override
  Widget build(BuildContext context) {
    if (startupError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _StartupErrorScreen(error: startupError!),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'Campus Companion',
            debugShowCheckedModeBanner: false,
            themeMode: appState.themeMode,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            builder: (context, child) {
              // Accessibility: honor the in-app text scale slider from Settings.
              final mediaQuery = MediaQuery.of(context);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(appState.textScale),
                ),
                child: child!,
              );
            },
            home: !appState.authReady
                ? const _SplashScreen()
                : (appState.isLoggedIn ? const MainShell() : const AuthScreen()),
          );
        },
      ),
    );
  }
}

/// Shown instead of a blank screen if Supabase fails to start up.
class _StartupErrorScreen extends StatelessWidget {
  final Object error;
  const _StartupErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: AppColors.coral, size: 40),
              const SizedBox(height: 16),
              const Text(
                'Couldn\'t start Supabase',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Check lib/supabase_config.dart has your real project URL and '
                'anon key filled in — see SUPABASE_SETUP.md. Details:',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.inkDarkSurface, borderRadius: BorderRadius.circular(10)),
                child: SelectableText(
                  error.toString(),
                  style: const TextStyle(color: AppColors.amber, fontSize: 12, fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown briefly while Supabase checks whether a session is already active.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: AppColors.amber, borderRadius: BorderRadius.circular(18)),
              child: const Center(
                child: Text('CC', style: TextStyle(color: AppColors.ink, fontSize: 22, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: AppColors.amber),
          ],
        ),
      ),
    );
  }
}
