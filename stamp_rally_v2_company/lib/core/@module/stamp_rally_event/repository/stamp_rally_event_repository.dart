import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/service/participation_service.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:collection/collection.dart';

part 'stamp_rally_event_repository.g.dart';

@riverpod
StampRallyEventRepository stampRallyEventRepository(Ref ref) =>
    StampRallyEventRepository(ref.watch(supabaseClientProvider));

class StampRallyEventRepository implements EventProgressStore {
  const StampRallyEventRepository(this.client);
  final SupabaseClient client;
  String get userId => client.auth.currentUser?.id ??
      (throw StateError('ログインが必要です'));

  void checkOwner(String owner) {
    if (owner != userId) throw StateError('アカウントが変更されました');
  }

  Future<List<dynamic>> _codes(String table, String owner) async {
    final result = <dynamic>[];
    const size = 500;
    for (var offset = 0; ; offset += size) {
      final rows = await client.from(table).select('event_code')
          .eq('user_id', owner).order('event_code')
          .range(offset, offset + size - 1);
      checkOwner(owner);
      result.addAll(rows);
      if (rows.length < size) break;
    }
    return result;
  }

  Future<List<StampRallyEventLocalModel>> fetchList() async {
    final owner = userId;
    final joined = await _codes('event_participants', owner);
    final completed = await _codes('company_event_progress', owner);
    final completeCodes = completed.map((r) => r['event_code'] as String).toSet();
    return joined.map((r) {
      final code = r['event_code'] as String;
      return StampRallyEventLocalModel(code: code,
        status: completeCodes.contains(code)
          ? StampRallyEventStatus.completed : StampRallyEventStatus.inProgress);
    }).toList();
  }

  Future<StampRallyEventLocalModel?> fetchDetail(String eventCode) async =>
      (await fetchList()).firstWhereOrNull((e) => e.code == eventCode);

  @override
  Future<void> join(String owner, String eventCode) async {
    checkOwner(owner);
    await client.from('event_participants').upsert(
      {'user_id': owner, 'event_code': eventCode},
      onConflict: 'user_id,event_code', ignoreDuplicates: true);
  }

  @override
  Future<void> complete(String owner, String eventCode) async {
    checkOwner(owner);
    await client.from('company_event_progress').upsert(
      {'user_id': owner, 'event_code': eventCode},
      onConflict: 'user_id,event_code', ignoreDuplicates: true);
  }

  Future<void> register(StampRallyEventLocalModel event) =>
      ParticipationService(this).save(userId, event);
  Future<void> update(StampRallyEventLocalModel event) => register(event);
  Future<bool> isExistEvent(String? eventCode) async =>
      eventCode != null && await fetchDetail(eventCode) != null;
}
