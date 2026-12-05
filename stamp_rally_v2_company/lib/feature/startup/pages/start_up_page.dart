import 'package:flutter/material.dart';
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
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final user = ref.read(supabaseClientProvider).auth.currentUser;
        if (user != null && !user.isAnonymous) {
          const StampRallyEventListPageRoute().go(context);
        } else {
          const LoginSignInPageRoute().go(context);
        }
      });
      return null;
    }, const []);
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
