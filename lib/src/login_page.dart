import 'package:flutter/material.dart';

import 'models.dart';
import 'seed_data.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});

  final ValueChanged<AppUser> onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _idController = TextEditingController(text: 'admin');
  final _passwordController = TextEditingController(text: 'admin');
  bool _obscure = true;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    final id = _idController.text.trim();
    final password = _passwordController.text;
    final matches = users.where(
      (user) => user.id == id && user.password == password,
    );

    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID atau password tidak sesuai.')),
      );
      return;
    }

    widget.onLogin(matches.first);
  }

  void _fillCredential(String id, String password) {
    setState(() {
      _idController.text = id;
      _passwordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF115E59), Color(0xFFF8FAFC)],
            stops: [0, 0.48, 1],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 760;
                    final form = _LoginForm(
                      idController: _idController,
                      passwordController: _passwordController,
                      obscure: _obscure,
                      onToggleObscure: () =>
                          setState(() => _obscure = !_obscure),
                      onLogin: _login,
                      onFillCredential: _fillCredential,
                    );
                    final intro = const _LoginIntro();

                    return wide
                        ? Row(
                            children: [
                              Expanded(child: intro),
                              const SizedBox(width: 24),
                              Expanded(child: form),
                            ],
                          )
                        : Column(
                            children: [intro, const SizedBox(height: 20), form],
                          );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginIntro extends StatelessWidget {
  const _LoginIntro();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF14B8A6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.business_center, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text(
              'KaryaHR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        const Text(
          'HRM modern untuk absensi, cuti, payroll, dan data karyawan.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w900,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Prototype ini sudah memiliki role akses administrator dan employee self-service.',
          style: TextStyle(color: Color(0xFFCCFBF1), fontSize: 16),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const [
            _IntroChip(icon: Icons.verified_user, label: 'Role access'),
            _IntroChip(icon: Icons.fact_check, label: 'Absensi'),
            _IntroChip(icon: Icons.payments, label: 'Payroll'),
          ],
        ),
      ],
    );
  }
}

class _IntroChip extends StatelessWidget {
  const _IntroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 7),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.idController,
    required this.passwordController,
    required this.obscure,
    required this.onToggleObscure,
    required this.onLogin,
    required this.onFillCredential,
  });

  final TextEditingController idController;
  final TextEditingController passwordController;
  final bool obscure;
  final VoidCallback onToggleObscure;
  final VoidCallback onLogin;
  final void Function(String id, String password) onFillCredential;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Masuk HRM',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const Text(
              'Gunakan akun template yang tersedia.',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: idController,
              decoration: const InputDecoration(
                labelText: 'User ID',
                prefixIcon: Icon(Icons.account_circle_outlined),
              ),
              onSubmitted: (_) => onLogin(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: onToggleObscure,
                  icon: Icon(
                    obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  tooltip: 'Tampilkan password',
                ),
              ),
              onSubmitted: (_) => onLogin(),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login),
              label: const Text('Masuk'),
            ),
            const SizedBox(height: 18),
            const Text(
              'Akun demo',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CredentialButton(
                  label: 'admin / admin',
                  onTap: () => onFillCredential('admin', 'admin'),
                ),
                _CredentialButton(
                  label: 'user1 / 123',
                  onTap: () => onFillCredential('user1', '123'),
                ),
                _CredentialButton(
                  label: 'user2 / 123',
                  onTap: () => onFillCredential('user2', '123'),
                ),
                _CredentialButton(
                  label: 'user3 / 123',
                  onTap: () => onFillCredential('user3', '123'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CredentialButton extends StatelessWidget {
  const _CredentialButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.key, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
