import 'package:flutter_test/flutter_test.dart';
import 'package:stamp_rally_v2_fvm/core/service/participation_service.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';

class FakeProgress implements EventProgressStore {
  final calls = <String>[];
  bool fail = false;
  @override
  Future<void> join(String owner,String eventCode) async {
    if (fail) throw StateError('offline');
    calls.add('join/$owner/$eventCode');
  }
  @override
  Future<void> complete(String owner,String eventCode) async {
    calls.add('complete/$owner/$eventCode');
  }
}
void main() {
  test('not started does not create participation', () async {
    final store = FakeProgress();
    await ParticipationService(store).save('a',StampRallyEventLocalModel.create('e'));
    expect(store.calls,isEmpty);
  });
  test('completion joins before completing', () async {
    final store = FakeProgress();
    await ParticipationService(store).save('a',StampRallyEventLocalModel.create('e').completeStampRally());
    expect(store.calls,['join/a/e','complete/a/e']);
  });
  test('failed join prevents completion', () async {
    final store = FakeProgress()..fail=true;
    await expectLater(ParticipationService(store).save('a',StampRallyEventLocalModel.create('e').completeStampRally()),throwsStateError);
    expect(store.calls,isEmpty);
  });
}
