import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../services/supabase_auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authService,
    required this.isTamil,
    this.onSignedIn,
  });

  final SupabaseAuthService authService;
  final bool isTamil;
  final VoidCallback? onSignedIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isBusy = false;
  String _role = 'senior';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isBusy = true);
    final result = _isSignUp
        ? await widget.authService.signUp(
            email: _emailController.text,
            password: _passwordController.text,
            fullName: _nameController.text,
            role: _role,
          )
        : await widget.authService.signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (result.success) {
      widget.onSignedIn?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? (widget.isTamil ? 'வெற்றிகரமாக உள்நுழைந்தீர்கள்.' : 'Signed in successfully.'),
          ),
        ),
      );
      if (!_isSignUp) Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Authentication failed.')),
      );
    }
  }

  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isTamil
                ? 'முதலில் சரியான மின்னஞ்சலை உள்ளிடவும்.'
                : 'Enter your email address first to reset password.',
          ),
        ),
      );
      return;
    }
    setState(() => _isBusy = true);
    final res = await widget.authService.sendPasswordReset(email);
    if (!mounted) return;
    setState(() => _isBusy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message ?? 'Done.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ta = widget.isTamil;
    final colors = Theme.of(context).colorScheme;
    final configured = widget.authService.isInitialized;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSignUp
              ? (ta ? 'கணக்கு உருவாக்கு' : 'Create Account')
              : (ta ? 'உள்நுழைய' : 'Sign In'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.screenPaddingH),
          children: [
            if (!configured) ...[
              Card(
                color: colors.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    ta
                        ? 'கிளவுட் ஒத்திசைவு இந்த பதிப்பில் அமைக்கப்படவில்லை. உள்ளூர் ஆஃப்லைன் பயன்முறை தொடர்ந்து செயல்படும்.'
                        : 'Supabase cloud sign-in is not configured in this build. Pass SUPABASE_URL and public SUPABASE_ANON_KEY via --dart-define. Offline SQLite mode continues to work.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(ta ? 'உள்நுழை' : 'Sign In')),
                ButtonSegment(value: true, label: Text(ta ? 'பதிவு செய்' : 'Create Account')),
              ],
              selected: {_isSignUp},
              onSelectionChanged: (values) => setState(() => _isSignUp = values.first),
            ),
            const SizedBox(height: 20),
            if (_isSignUp) ...[
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: ta ? 'முழுப் பெயர்' : 'Full name'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? (ta ? 'பெயர் அவசியம்' : 'Name is required')
                    : null,
              ),
              const SizedBox(height: 14),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'senior', label: Text(ta ? 'மூத்த குடிமக்கள்' : 'Senior')),
                  ButtonSegment(value: 'caregiver', label: Text(ta ? 'பராமரிப்பாளர்' : 'Caregiver')),
                ],
                selected: {_role},
                onSelectionChanged: (values) => setState(() => _role = values.first),
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: ta ? 'மின்னஞ்சல்' : 'Email address'),
              validator: (v) {
                final text = (v ?? '').trim();
                if (text.isEmpty || !text.contains('@')) {
                  return ta ? 'சரியான மின்னஞ்சலை உள்ளிடவும்' : 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: ta ? 'கடவுச்சொல்' : 'Password'),
              validator: (v) {
                if (v == null || v.length < 6) {
                  return ta ? 'கடவுச்சொல் குறைந்தது 6 எழுத்துகள்' : 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: (!configured || _isBusy) ? null : _submit,
              icon: Icon(_isSignUp ? Icons.person_add : Icons.login),
              label: Text(
                _isSignUp
                    ? (ta ? 'கணக்கு உருவாக்கு' : 'Create Account')
                    : (ta ? 'உள்நுழைய' : 'Sign In'),
              ),
            ),
            if (!_isSignUp) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: (!configured || _isBusy) ? null : _forgotPassword,
                child: Text(ta ? 'கடவுச்சொல் மறந்துவிட்டதா?' : 'Forgot password?'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
