import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/router/router.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginSignInPage extends ConsumerStatefulWidget {
  const LoginSignInPage({super.key});

  static void push(BuildContext context) =>
      const LoginSignInPageRoute().go(context);
  static void go(BuildContext context) =>
      const LoginSignInPageRoute().go(context);

  @override
  ConsumerState<LoginSignInPage> createState() => _LoginSignInPageState();
}

class _LoginSignInPageState extends ConsumerState<LoginSignInPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _login = false;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final client = ref.read(supabaseClientProvider);
      if (_login) {
        await client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await client.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {'user_name': _name.text.trim()},
        );
      }
      if (!mounted) return;
      if (client.auth.currentSession == null) {
        setState(() {
          _login = true;
          _message = '確認メールを送信しました。メールのリンクで認証後、ログインしてください。';
        });
        return;
      }
      const StampRallyEventListPageRoute().go(context);
    } on AuthException catch (e) {
      if (mounted) setState(() => _message = '登録・ログインできませんでした。${e.message}');
    } catch (_) {
      if (mounted) setState(() => _message = '通信に失敗しました。接続を確認して再試行してください。');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_login ? 'ログイン' : 'ユーザー登録'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Meguru めぐる旅',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      if (!_login)
                        TextFormField(
                          controller: _name,
                          enabled: !_busy,
                          decoration: const InputDecoration(labelText: 'お名前'),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'お名前を入力してください'
                              : null,
                        ),
                      TextFormField(
                        controller: _email,
                        enabled: !_busy,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'メールアドレス'),
                        validator: (v) => v == null ||
                                !RegExp(
                                  r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                ).hasMatch(v.trim())
                            ? 'メールアドレスを確認してください'
                            : null,
                      ),
                      TextFormField(
                        controller: _password,
                        enabled: !_busy,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'パスワード',
                          helperText: _login ? null : '6文字以上',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty || (!_login && v.length < 6)
                                ? 'パスワードを確認してください'
                                : null,
                        onFieldSubmitted: (_) {
                          if (!_busy) _submit();
                        },
                      ),
                      const SizedBox(height: 24),
                      if (_message != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(_message!, semanticsLabel: _message),
                        ),
                      if (_busy) const CircularProgressIndicator(),
                      ElevatedButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_login ? 'ログイン' : '登録してはじめる'),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                  _login = !_login;
                                  _message = null;
                                }),
                        child: Text(_login ? '新しくユーザー登録する' : '登録済みの方はこちら'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
