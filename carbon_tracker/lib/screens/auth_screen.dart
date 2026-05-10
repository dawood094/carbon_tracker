import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _showEmail = false;

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<AppState>().userName;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: _showEmail ? _EmailForm(onBack: () => setState(() => _showEmail = false)) : _Step2(
            userName: userName,
            onGoogle: () => _loginAndProceed('user@gmail.com'),
            onEmail: () => setState(() => _showEmail = true),
          ),
        ),
      ),
    );
  }

  void _loginAndProceed(String email) {
    context.read<AppState>().login(email);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _Step2 extends StatelessWidget {
  final String userName;
  final VoidCallback onGoogle;
  final VoidCallback onEmail;

  const _Step2({required this.userName, required this.onGoogle, required this.onEmail});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        _GlobeIcon(),
        const SizedBox(height: 16),
        Text(
          'Almost there, $userName!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
        ),
        const SizedBox(height: 6),
        Text('Sign in to save your carbon footprint progress', style: TextStyle(fontSize: 13, color: AppColors.textMedium)),
        const SizedBox(height: 28),
        _Card(
          child: Column(
            children: [
              _StepIndicator(currentStep: 2),
              const SizedBox(height: 6),
              Text('Step 2 of 3', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
              const SizedBox(height: 24),

              // Google
              OutlinedButton(
                onPressed: onGoogle,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: AppColors.divider),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('G', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red[600])),
                    const SizedBox(width: 10),
                    const Text('Continue with Google', style: TextStyle(fontSize: 15, color: AppColors.textDark)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or', style: TextStyle(color: AppColors.textLight, fontSize: 13)),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 14),

              // Email
              ElevatedButton.icon(
                onPressed: onEmail,
                icon: const Icon(Icons.email_outlined, color: Colors.white, size: 18),
                label: const Text('Continue with Email'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 14),

              GestureDetector(
                onTap: onEmail,
                child: RichText(
                  text: TextSpan(
                    text: 'Already have an account? ',
                    style: TextStyle(color: AppColors.textLight, fontSize: 13),
                    children: [
                      TextSpan(
                        text: 'Log in',
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 14, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Text('Your data stays private and secure', style: TextStyle(fontSize: 12, color: AppColors.textLight)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _EmailForm extends StatefulWidget {
  final VoidCallback onBack;
  const _EmailForm({required this.onBack});

  @override
  State<_EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends State<_EmailForm> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showPass = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (!email.contains('@')) {
      setState(() => _error = 'Please enter a valid email');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    setState(() => _error = null);
    context.read<AppState>().login(email);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        const Text('✉️', style: TextStyle(fontSize: 52)),
        const SizedBox(height: 14),
        const Text('Create your account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
        const SizedBox(height: 4),
        Text('Sign up to start tracking', style: TextStyle(fontSize: 13, color: AppColors.textMedium)),
        const SizedBox(height: 24),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: widget.onBack,
                child: Text('← Back to options', style: TextStyle(color: AppColors.textMedium, fontSize: 14)),
              ),
              const SizedBox(height: 20),

              Text('Email', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMedium)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'your@email.com',
                  prefixIcon: Icon(Icons.email_outlined, color: AppColors.textLight, size: 20),
                ),
              ),
              const SizedBox(height: 16),

              Text('Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMedium)),
              const SizedBox(height: 8),
              TextField(
                controller: _passCtrl,
                obscureText: !_showPass,
                decoration: InputDecoration(
                  hintText: 'At least 6 characters',
                  prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textLight, size: 20),
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() => _showPass = !_showPass),
                    child: Icon(_showPass ? Icons.visibility : Icons.visibility_off, color: AppColors.textLight, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text('Password must be at least 6 characters', style: TextStyle(fontSize: 11, color: AppColors.textLight)),

              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: Colors.red[700], fontSize: 12)),
              ],
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Create Account'),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: GestureDetector(
                  onTap: _submit,
                  child: RichText(
                    text: TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(color: AppColors.textLight, fontSize: 13),
                      children: [
                        TextSpan(
                          text: 'Log in',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────── Shared widgets ──────────────────────────────────────────────────

class _GlobeIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 66, height: 66,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 3),
        gradient: const LinearGradient(colors: [Color(0xFF1976D2), Color(0xFF43A047)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: const Center(child: Text('🌍', style: TextStyle(fontSize: 34))),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(22),
      child: child,
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 1; i <= 3; i++) ...[
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= currentStep ? AppColors.primary : AppColors.primaryLight,
              border: Border.all(color: i <= currentStep ? AppColors.primary : AppColors.primaryMid, width: 1.5),
            ),
            child: Center(
              child: i < currentStep
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : Text('$i', style: TextStyle(color: i == currentStep ? Colors.white : AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),
          if (i < 3)
            Container(width: 44, height: 2, color: i < currentStep ? AppColors.primary : AppColors.primaryMid),
        ],
      ],
    );
  }
}
