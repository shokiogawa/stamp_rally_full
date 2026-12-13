import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/model/stamp_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:stamp_rally_v2_fvm/core/service/stamp_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'stamp_repository.g.dart';

@riverpod
StampRepository stampRepository(Ref ref) =>
    StampRepository(ref.watch(supabaseClientProvider));

class StampRepository implements StampHistoryStore {
  const StampRepository(this.client);
  final SupabaseClient client;
  String get userId => client.auth.currentUser?.id ??
      (throw StateError('ログインが必要です'));

  @override
  Future<void> record(String userId, String eventCode, String spotCode,
      String placeName, DateTime? acquiredAt) async {
    if (this.userId != userId) throw StateError('アカウントが変更されました');
    await client.rpc('company_record_stamp', params: {
      'p_user': userId, 'p_event': eventCode, 'p_spot': spotCode,
      'p_name': placeName, 'p_at': acquiredAt?.toUtc().toIso8601String(),
    });
  }

  Future<List<StampLocalModel>> fetchList(String eventCode) async {
    final owner = userId;
    final grouped = <String, List<DateTime>>{};
    final names = <String, String>{};
    const pageSize = 500;
    for (var offset = 0; ; offset += pageSize) {
      final rows = await client.from('company_stamp_histories')
          .select('spot_code,place_name,acquired_at')
          .eq('user_id', owner).eq('event_code', eventCode)
          .order('spot_code').order('acquired_at', ascending: false)
          .range(offset, offset + pageSize - 1);
      if (userId != owner) throw StateError('アカウントが変更されました');
      for (final row in rows) {
        final code = row['spot_code'] as String;
        final name = row['place_name'] as String;
        if (name.isNotEmpty) names.putIfAbsent(code, () => name);
        (grouped[code] ??= []).add(DateTime.parse(row['acquired_at'] as String).toLocal());
      }
      if (rows.length < pageSize) break;
    }
    return grouped.entries.map((entry) => StampLocalModel(
      eventCode: eventCode, historicSpotId: entry.key,
      placeName: names[entry.key] ?? '',
      stampedDateTimeList: StampService.latestThree(entry.value),
    )).toList();
  }

  Future<StampLocalModel?> fetchDetail(String historicSpotId, String eventCode) async {
    for (final stamp in await fetchList(eventCode)) {
      if (stamp.historicSpotId == historicSpotId) return stamp;
    }
    return null;
  }

  Future<void> register(StampLocalModel stampData) =>
      StampService(this).migrate(userId, [stampData]);

  Future<void> update(StampLocalModel stampData) => register(stampData);

  Future<bool> isStamped(String historicSpotId, String eventCode) async =>
      await fetchDetail(historicSpotId, eventCode) != null;
}
