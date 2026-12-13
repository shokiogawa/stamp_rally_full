import 'package:flutter_test/flutter_test.dart';
import 'package:stamp_rally_v2_fvm/core/service/stamp_service.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/model/stamp_local_model.dart';

class FakeStore implements StampHistoryStore {
  final records = <String>{};
  bool fail = false;
  @override
  Future<void> record(String userId,String eventCode,String spotCode,String placeName,DateTime? acquiredAt) async {
    if (fail) throw StateError('offline');
    records.add('$userId/$eventCode/$spotCode/$acquiredAt');
  }
}

void main() {
  final date = DateTime.utc(2025,1,1);
  final stamp = StampLocalModel(eventCode:'event', historicSpotId:'spot',
      placeName:'神社', stampedDateTimeList:[date,date]);
  test('validation precedes acquisition', () async {
    final store = FakeStore();
    final service = StampService(store);
    await expectLater(service.acquire(userId:'a', stamp:stamp,
        validate: () async => throw StateError('invalid')), throwsStateError);
    expect(store.records,isEmpty);
    await service.acquire(userId:'a',stamp:stamp,validate: () async {});
    expect(store.records,hasLength(1));
  });
  test('migration preserves dates and retries idempotently', () async {
    final store = FakeStore()..fail = true;
    final service = StampService(store);
    await expectLater(service.migrate('a',[stamp]),throwsStateError);
    store.fail = false;
    await service.migrate('a',[stamp]);
    await service.migrate('a',[stamp]);
    expect(store.records,{'a/event/spot/$date'});
  });
  test('latest three are sorted and deduplicated', () {
    final dates = List.generate(4,(i)=>date.add(Duration(days:i)));
    expect(StampService.latestThree([...dates,date]),dates.reversed.take(3).toList());
  });
}
