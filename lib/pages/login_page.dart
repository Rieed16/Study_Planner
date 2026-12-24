import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/account_state.dart';
import '../storage/settings_storage.dart';
import '../utils/validators.dart';
import 'register_page.dart';

/// Halaman Login dengan validasi, pesan error inline, penghitung gagal, & reset form.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSendingReset = false;
  int _failedAttempts = 0;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  Future<void> _loadLastEmail() async {
    try {
      final email = await SettingsStorage().getLastEmail();
      if (!mounted || email == null || email.isEmpty) return;
      if (_emailController.text.isEmpty) {
        _emailController.text = email;
      }
    } catch (_) {
      // Abaikan jika platform storage belum diinisialisasi (mis. pada widget test).
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _errorMessage = '');
      return;
    }

    final accountState = context.read<AccountState>();
    final email = _emailController.text.trim();
    final success = await accountState.signIn(
      email: email,
      password: _passwordController.text,
    );

    if (success) {
      // Simpan SEBELUM cek mounted, karena AuthGate langsung mengganti LoginPage
      // begitu authStateChanges() memancarkan sesi login.
      try {
        await SettingsStorage().setLastEmail(email);
      } catch (_) {}
    }

    if (!mounted) return;
    if (!success) {
      final err = accountState.errorMessage ?? 'Email atau kata sandi salah.';
      setState(() {
        _failedAttempts++;
        _errorMessage = err;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
      return;
    }

    setState(() {
      _errorMessage = '';
      _failedAttempts = 0;
    });
  }

  Future<void> _handleForgotPassword() async {
    final emailError = validateEmailInput(_emailController.text);
    if (emailError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(emailError)),
      );
      return;
    }

    final email = _emailController.text.trim();
    setState(() => _isSendingReset = true);
    final accountState = context.read<AccountState>();
    final sent = await accountState.sendPasswordReset(email);
    if (!mounted) return;
    setState(() => _isSendingReset = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? 'Tautan reset kata sandi telah dikirim ke $email.'
              : (accountState.errorMessage ?? 'Gagal mengirim tautan reset.'),
        ),
      ),
    );
  }

  void _resetLogin() {
    _formKey.currentState?.reset();
    _emailController.clear();
    _passwordController.clear();
    context.read<AccountState>().clearError();
    setState(() {
      _errorMessage = '';
      _failedAttempts = 0;
      _obscurePassword = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primarySoft = theme.colorScheme.primaryContainer;
    final isLoading = context.select<AccountState, bool>((s) => s.isLoading);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Masuk ke StudyPlanner',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kelola catatan kuliah, jadwal, dan tugas dalam satu tempat.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          key: const Key('login_email_field'),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) {
                            // Simpan state field agar _handleForgotPassword dapat memvalidasi email saja.
                            return validateEmailInput(v);
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const Key('login_password_field'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: 'Tampilkan/Sembunyikan Kata Sandi',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          validator: validatePasswordInput,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            key: const Key('forgot_password_button'),
                            onPressed: (isLoading || _isSendingReset)
                                ? null
                                : _handleForgotPassword,
                            child: Text(
                              _isSendingReset
                                  ? 'Mengirim...'
                                  : 'Lupa kata sandi?',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          key: const Key('login_submit_button'),
                          onPressed: isLoading ? null : _submit,
                          child: isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                )
                              : const Text('Masuk'),
                        ),
                        const SizedBox(height: 6),
                        TextButton.icon(
                          key: const Key('login_reset_button'),
                          onPressed: isLoading ? null : _resetLogin,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Reset Login'),
                        ),
                        if (_errorMessage.isNotEmpty)
                          Container(
                            key: const Key('login_error_banner'),
                            margin: const EdgeInsets.only(top: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: theme.colorScheme.error
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _errorMessage,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                                if (_failedAttempts > 0) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Percobaan gagal: $_failedAttempts',
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Belum punya akun?',
                              style: theme.textTheme.bodyMedium,
                            ),
                            TextButton(
                              key: const Key('go_to_register_button'),
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const RegisterPage(),
                                        ),
                                      );
                                    },
                              child: const Text('Daftar'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
