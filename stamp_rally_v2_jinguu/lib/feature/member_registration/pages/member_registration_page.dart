import 'package:flutter/material.dart';

class MemberRegistrationPage extends StatefulWidget {
  const MemberRegistrationPage({super.key});

  @override
  State<MemberRegistrationPage> createState() => _MemberRegistrationPageState();
}

class _MemberRegistrationPageState extends State<MemberRegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _displayNameKanaController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneNumberController = TextEditingController();

  bool _hasAcceptedTerms = false;
  bool _showTermsError = false;
  bool _isSubmitting = false;
  bool _isCompleted = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _displayNameKanaController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_hasAcceptedTerms);
    if (!isFormValid || !_hasAcceptedTerms) {
      return;
    }

    setState(() => _isSubmitting = true);

    // モック登録。Supabaseを含む外部サービスには送信しない。
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
      _isCompleted = true;
    });
  }

  String? _validateDisplayName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'お名前を入力してください';
    }
    if (value.trim().length > 100) {
      return 'お名前は100文字以内で入力してください';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return null;
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(email)) {
      return '正しいメールアドレスを入力してください';
    }
    return null;
  }

  String? _validatePhoneNumber(String? value) {
    final phoneNumber = value?.trim() ?? '';
    if (phoneNumber.isEmpty) {
      return null;
    }
    if (!RegExp(r'^[0-9+\-() ]+$').hasMatch(phoneNumber)) {
      return '電話番号は数字・ハイフンで入力してください';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('会員登録')),
      body: SafeArea(
        child: _isCompleted ? _buildCompletedView() : _buildRegistrationForm(),
      ),
    );
  }

  Widget _buildRegistrationForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '基本情報',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              '現在は画面確認用のモックです。入力内容は外部へ送信されません。',
              style: TextStyle(color: Colors.blueGrey),
            ),
            const SizedBox(height: 24),
            TextFormField(
              key: const Key('member-display-name'),
              controller: _displayNameController,
              decoration: const InputDecoration(
                labelText: 'お名前（必須）',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              maxLength: 100,
              validator: _validateDisplayName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _displayNameKanaController,
              decoration: const InputDecoration(
                labelText: 'フリガナ',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              maxLength: 150,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('member-email'),
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'メールアドレス',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              maxLength: 320,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneNumberController,
              decoration: const InputDecoration(
                labelText: '電話番号',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              maxLength: 30,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: _validatePhoneNumber,
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('member-terms-checkbox'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _hasAcceptedTerms,
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                      setState(() {
                        _hasAcceptedTerms = value ?? false;
                        _showTermsError = false;
                      });
                    },
              title: const Text('利用規約とプライバシーポリシーに同意します'),
            ),
            if (_showTermsError)
              const Padding(
                padding: EdgeInsets.only(left: 12),
                child: Text(
                  '登録には同意が必要です',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('member-submit-button'),
              onPressed: _isSubmitting ? null : _submit,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: _isSubmitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('登録内容を確認して登録'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              key: Key('member-registration-completed'),
              color: Colors.green,
              size: 80,
            ),
            const SizedBox(height: 24),
            Text(
              '会員登録が完了しました',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              '${_displayNameController.text.trim()}さん、ようこそ',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'モック画面のため、入力内容は保存されていません。',
              style: TextStyle(color: Colors.blueGrey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('イベント一覧へ戻る'),
            ),
          ],
        ),
      ),
    );
  }
}
