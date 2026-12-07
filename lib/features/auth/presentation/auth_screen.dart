import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_sabel/features/onbording/presentetion/main_tab_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  /// Поставь в false, когда захочешь скрыть/отключить экран логина
  static const bool isLoginEnabled = true;

  /// Универсальный захардкоженный тестовый пароль
  static const String universalTestPassword = '111111';

  /// Ключ для пользовательского пароля в SharedPreferences (UserDefaults на iOS)
  static const String customPasswordPrefsKey = 'user_custom_password';

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _passwordController = TextEditingController();
  String? _errorText;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (!AuthScreen.isLoginEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enterApp());
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _enterApp() {
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MainTabScreen()));
  }

  Future<void> _handleAppleSignIn() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      debugPrint('Apple ID userIdentifier: ${credential.userIdentifier}');
      if (!mounted) return;
      setState(() => _isLoading = false);
      _enterApp();
    } on SignInWithAppleAuthorizationException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = e.code == AuthorizationErrorCode.canceled
            ? 'Вход через Apple ID отменён'
            : 'Ошибка Apple ID [${e.code.name}]: ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = 'Ошибка Apple ID: $e';
      });
    }
  }

  Future<void> _handlePasswordLogin() async {
    if (_isLoading) return;

    final input = _passwordController.text;
    if (input == AuthScreen.universalTestPassword) {
      setState(() => _errorText = null);
      _enterApp();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedCustomPassword = prefs.getString(
      AuthScreen.customPasswordPrefsKey,
    );

    if (!mounted) return;

    if (savedCustomPassword != null &&
        savedCustomPassword.isNotEmpty &&
        input == savedCustomPassword) {
      setState(() => _errorText = null);
      _enterApp();
    } else {
      setState(() => _errorText = 'Неверный пароль');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthScreen.isLoginEnabled) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Вход в аккаунт',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: SignInWithAppleButton(
                  onPressed: _handleAppleSignIn,
                  style: SignInWithAppleButtonStyle.white,
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ],
              const SizedBox(height: 28),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Ваш пароль',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white12,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _handlePasswordLogin(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handlePasswordLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white24,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Войти по паролю'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
