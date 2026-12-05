import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stamp_rally_v2_fvm/feature/member_registration/pages/member_registration_page.dart';

void main() {
  Widget buildSubject() {
    return const MaterialApp(home: MemberRegistrationPage());
  }

  testWidgets('名前と規約同意がない場合は登録できない', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tester.ensureVisible(find.byKey(const Key('member-submit-button')));
    await tester.tap(find.byKey(const Key('member-submit-button')));
    await tester.pump();

    expect(find.text('お名前を入力してください'), findsOneWidget);
    expect(find.text('登録には同意が必要です'), findsOneWidget);
    expect(
      find.byKey(const Key('member-registration-completed')),
      findsNothing,
    );
  });

  testWidgets('不正なメールアドレスを検証する', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tester.enterText(
      find.byKey(const Key('member-display-name')),
      '山田 太郎',
    );
    await tester.enterText(
      find.byKey(const Key('member-email')),
      'invalid-email',
    );
    await tester.ensureVisible(find.byKey(const Key('member-submit-button')));
    await tester.tap(find.byKey(const Key('member-submit-button')));
    await tester.pump();

    expect(find.text('正しいメールアドレスを入力してください'), findsOneWidget);
  });

  testWidgets('有効な入力でモック登録が完了する', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tester.enterText(
      find.byKey(const Key('member-display-name')),
      '山田 太郎',
    );
    await tester.enterText(
      find.byKey(const Key('member-email')),
      'taro@example.com',
    );
    await tester.ensureVisible(
      find.byKey(const Key('member-terms-checkbox')),
    );
    await tester.tap(find.byKey(const Key('member-terms-checkbox')));
    await tester.ensureVisible(find.byKey(const Key('member-submit-button')));
    await tester.tap(find.byKey(const Key('member-submit-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(
      find.byKey(const Key('member-registration-completed')),
      findsOneWidget,
    );
    expect(find.text('山田 太郎さん、ようこそ'), findsOneWidget);
  });
}
