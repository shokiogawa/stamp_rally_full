import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/router/router.dart';
import 'package:stamp_rally_v2_fvm/feature/startup/pages/start_up_page.dart';
import 'package:stamp_rally_v2_fvm/main.dart';

void main() {
  testWidgets('起動後にイベント一覧へ遷移する', (tester) async {
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const StartUpPage()),
      GoRoute(
        path: '/stamp_rally_event_list_page',
        builder: (_, __) => const Scaffold(body: Text('イベント一覧のテスト画面')),
      ),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [goRouterProvider.overrideWith((ref) => router)],
      child: const MyApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('イベント一覧のテスト画面'), findsOneWidget);
    expect(find.byType(StartUpPage), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });
}
