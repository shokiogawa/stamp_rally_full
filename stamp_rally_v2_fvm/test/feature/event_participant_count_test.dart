import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/event_participation_provider.dart';
import 'package:stamp_rally_v2_fvm/feature/stamp_rally_event_home/widgets/event_participant_count.dart';

void main() {
  for (final count in [0, 123]) {
    testWidgets('参加人数$count人を表示する', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          eventParticipantCountProvider('event')
              .overrideWith((ref) async => count),
        ],
        child: const MaterialApp(
            home: Scaffold(
          body: EventParticipantCount(eventCode: 'event'),
        )),
      ));
      await tester.pumpAndSettle();
      expect(find.text('参加人数：$count人'), findsOneWidget);
    });
  }
  testWidgets('取得中を表示し、失敗後に再試行できる', (tester) async {
    final pending = Completer<int>();
    var calls = 0;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        eventParticipantCountProvider('event').overrideWith((ref) {
          calls++;
          return calls == 1 ? pending.future : Future.value(2);
        }),
      ],
      child: const MaterialApp(
          home: Scaffold(
        body: EventParticipantCount(eventCode: 'event'),
      )),
    ));
    expect(find.text('参加人数を取得中…'), findsOneWidget);
    pending.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    expect(find.text('参加人数を取得できませんでした'), findsOneWidget);
    expect(find.text('参加人数：0人'), findsNothing);
    await tester.tap(find.text('再試行'));
    await tester.pumpAndSettle();
    expect(find.text('参加人数：2人'), findsOneWidget);
  });
}
