import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/router/router.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/selected_event_provider.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/fetch_stamp_rally_event_list_provider.dart';
import 'package:stamp_rally_v2_fvm/core/participation/participation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingPage extends ConsumerStatefulWidget {
  const SettingPage({super.key});

  @override
  ConsumerState<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends ConsumerState<SettingPage> {
  bool _busy = false;

  Future<void> _logout() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ログアウト'),
        content: const Text('ログアウトしますか？端末内のスタンプ履歴は削除されません。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('ログアウト')),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      await ref.read(supabaseClientProvider).auth.signOut(scope: SignOutScope.local);
      if (!mounted) return;
      ref.invalidate(selectedEventProvider);
      ref.invalidate(fetchStampRallyEventList2Provider);
      ref.invalidate(eventCountsProvider);
      ref.invalidate(stampCountsProvider);
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.go(const LoginSignInPageRoute().location);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ログアウトできませんでした。再試行してください。')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(supabaseClientProvider).auth;
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: StreamBuilder<AuthState>(
        stream: auth.onAuthStateChange,
        builder: (context, snapshot) {
          final user = auth.currentUser;
          final loggedIn = user != null && !user.isAnonymous;
          final name = user?.userMetadata?['user_name']?.toString();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('アカウント情報', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('ログイン状態'),
                      subtitle: Text(loggedIn ? 'ログイン済み' : '未ログイン'),
                    ),
                    if (loggedIn) ...[
                      const Divider(height: 1),
                      ListTile(title: const Text('お名前'), subtitle: Text(name == null || name.isEmpty ? '未設定' : name)),
                      const Divider(height: 1),
                      ListTile(title: const Text('メールアドレス'), subtitle: Text(user?.email ?? '未設定')),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (_busy) const Center(child: CircularProgressIndicator()),
              if (loggedIn)
                OutlinedButton.icon(
                  onPressed: _busy ? null : _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('ログアウト'),
                )
              else
                FilledButton.icon(
                  onPressed: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context).pop();
                    router.go(const LoginSignInPageRoute().location);
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('ログイン'),
                ),
            ],
          );
        },
      ),
    );
  }
}
