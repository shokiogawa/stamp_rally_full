import 'package:flutter/material.dart';
import 'package:stamp_rally_v2_fvm/core/service/legacy_stamp_migration.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/router/router.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';

class StartUpPage extends HookConsumerWidget {
  const StartUpPage({super.key});
  static String get pageName => 'start_up';
  static String get pagePath => '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!context.mounted) return;
        final user = ref.read(supabaseClientProvider).auth.currentUser;
        if (user != null && !user.isAnonymous) {
          try {
            final migration = ref.read(legacyStampMigrationProvider);
            final pending = await migration.pending();
            if (!context.mounted) return;
            if (pending.isNotEmpty) {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('データの引き継ぎ'),
                  content: Text('この端末のスタンプ・参加履歴・達成カード情報を現在のアカウントへ引き継ぎますか？（${pending.length}件）'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('後で')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('引き継ぐ')),
                  ],
                ),
              );
              if (confirmed == true && context.mounted) await migration.migrate(user.id);
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('引き継ぎに失敗しました。次回起動時に再試行できます。'),
              ));
            }
          }
          if (context.mounted) const StampRallyEventListPageRoute().go(context);
        } else {
          const LoginSignInPageRoute().go(context);
        }
      });
      return null;
    }, const []);
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
