import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';

abstract class EventProgressStore {
  Future<void> join(String owner, String eventCode);
  Future<void> complete(String owner, String eventCode);
}

class ParticipationService {
  const ParticipationService(this.store);
  final EventProgressStore store;

  Future<void> save(String owner, StampRallyEventLocalModel event) async {
    final code = event.code;
    if (code == null || code.trim().isEmpty) {
      throw ArgumentError('イベントコードが必要です');
    }
    if (event.status == StampRallyEventStatus.notStarted || event.status == null) return;
    await store.join(owner, code);
    if (event.status == StampRallyEventStatus.completed) {
      await store.complete(owner, code);
    }
  }
}
