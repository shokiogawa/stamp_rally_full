import 'package:stamp_rally_v2_fvm/core/@module/stamp/model/stamp_local_model.dart';

abstract class StampHistoryStore {
  Future<void> record(String userId, String eventCode, String spotCode,
      String placeName, DateTime? acquiredAt);
}

class StampService {
  const StampService(this.store);
  final StampHistoryStore store;

  Future<void> acquire({
    required String userId,
    required StampLocalModel stamp,
    required Future<void> Function() validate,
  }) async {
    await validate();
    await store.record(userId, stamp.eventCode, stamp.historicSpotId,
        stamp.placeName, null);
  }

  Future<void> migrate(String userId, Iterable<StampLocalModel> stamps) async {
    for (final stamp in stamps) {
      for (final date in stamp.stampedDateTimeList.toSet()) {
        await store.record(userId, stamp.eventCode, stamp.historicSpotId,
            stamp.placeName, date.toUtc());
      }
    }
  }

  static List<DateTime> latestThree(Iterable<DateTime> dates) {
    final sorted = dates.toSet().toList()..sort((a,b) => b.compareTo(a));
    return sorted.take(3).toList();
  }
}
