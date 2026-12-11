import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../state/auth_notifier.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;
  String? _error;

  bool _hasLength = false;
  bool _hasDigit = false;
  bool _hasSpecial = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(_validatePassword);
  }

  void _validatePassword() {
    final v = _password.text;
    setState(() {
      _hasLength = v.length >= 8;
      _hasDigit = RegExp(r'\d').hasMatch(v);
      _hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=]').hasMatch(v);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasLength || !_hasDigit || !_hasSpecial) {
      setState(() => _error = 'Пароль не соответствует требованиям');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await context.read<AuthNotifier>().register(
            username: _username.text.trim(),
            password: _password.text,
            email: _email.text.trim(),
            fullName: _fullName.text.trim(),
          );
      if (!mounted) return;
      context.go('/');
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Widget _rule(String text, bool ok) {
    return Row(
      children: [
        Icon(ok ? Icons.check : Icons.close,
            size: 16, color: ok ? Colors.green : AppTheme.textMuted),
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(
                color: ok ? AppTheme.textPrimary : AppTheme.textMuted,
                fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: GlassCard(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Регистрация',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _username,
                    decoration: const InputDecoration(labelText: 'Логин'),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Логин не короче трёх символов'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _fullName,
                    decoration: const InputDecoration(labelText: 'ФИО'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Введите ФИО'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Почта'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Введите почту';
                      final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
                      if (!re.hasMatch(v.trim())) return 'Некорректная почта';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Пароль'),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _rule('Не короче 8 символов', _hasLength),
                        _rule('Содержит цифру', _hasDigit),
                        _rule('Содержит специальный символ', _hasSpecial),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(color: AppTheme.danger)),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: const Text('Зарегистрироваться'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Уже есть аккаунт? Войти'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}