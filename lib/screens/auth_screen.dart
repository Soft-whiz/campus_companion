import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _inviteCtrl = TextEditingController();
  bool _asLecturer = false;
  String? _error;
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _inviteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final appState = context.read<AppState>();
    final error = isLogin
        ? await appState.login(_emailCtrl.text, _passwordCtrl.text)
        : await appState.signUp(
            _nameCtrl.text,
            _emailCtrl.text,
            _passwordCtrl.text,
            asLecturer: _asLecturer,
            inviteCode: _inviteCtrl.text,
          );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Transform.rotate(
                angle: -0.06,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(
                    child: Text('CC', style: TextStyle(color: AppColors.amber, fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text('Campus Companion', style: theme.textTheme.displayLarge),
              const SizedBox(height: 6),
              Text(
                isLogin ? 'Welcome back — let\'s see what\'s due today.' : 'Set up your account to get started.',
                style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.slate),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.light ? Colors.white : AppColors.inkDarkSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE4E0D4).withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    _tabButton('Log In', isLogin, () => setState(() { isLogin = true; _error = null; })),
                    _tabButton('Sign Up', !isLogin, () => setState(() { isLogin = false; _error = null; })),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(isLogin),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isLogin) ...[
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(labelText: 'Full name', hintText: 'e.g. Whiz Adenike'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email', hintText: 'you@campus.edu'),
                        validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 6) ? 'At least 6 characters' : null,
                      ),
                      if (!isLogin) ...[
                        const SizedBox(height: 14),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Signing up as lecturer / admin', style: theme.textTheme.bodyMedium),
                          value: _asLecturer,
                          activeColor: AppColors.amber,
                          onChanged: (v) => setState(() => _asLecturer = v),
                        ),
                        if (_asLecturer) ...[
                          const SizedBox(height: 4),
                          TextFormField(
                            controller: _inviteCtrl,
                            decoration: const InputDecoration(labelText: 'Admin invite code', hintText: 'Provided by your department'),
                            validator: (v) => (_asLecturer && (v == null || v.trim().isEmpty)) ? 'Invite code required' : null,
                          ),
                        ],
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.coral)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isLogin ? 'Log In' : 'Create Account'),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  'Real accounts now — data is stored securely in the cloud.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabButton(String label, bool selected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected ? Colors.white : AppColors.slate,
            ),
          ),
        ),
      ),
    );
  }
}
