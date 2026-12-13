import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:stamp_rally_v2_fvm/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('未登録の初回起動ではログイン画面から登録に進める', (tester) async {
    final client = _SignedOutClient();
    await tester.pumpWidget(ProviderScope(
      overrides: [supabaseClientProvider.overrideWithValue(client)],
      child: const MyApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('ログイン'), findsNWidgets(2));
    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.tap(find.text('新しくユーザー登録する'));
    await tester.pumpAndSettle();
    expect(find.text('ユーザー登録'), findsOneWidget);
    expect(find.text('登録してはじめる'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _SignedOutClient extends Fake implements SupabaseClient {
  @override
  GoTrueClient get auth => _SignedOutAuth();
}

class _SignedOutAuth extends Fake implements GoTrueClient {
  @override
  User? get currentUser => null;
}
