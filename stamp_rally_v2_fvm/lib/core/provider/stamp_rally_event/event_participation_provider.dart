import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/repository/stamp_rally_event_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final eventParticipationRepositoryProvider = Provider(
    (ref) => EventParticipationRepository(ref.watch(supabaseClientProvider)));

class EventParticipationRepository {
  const EventParticipationRepository(this.client);
  final SupabaseClient client;

  Future<void> join(String code) async {
    await client.rpc('join_stamp_rally_event', params: {'event_code': code});
  }

  Future<int> count(String code) async {
    final result = await client
        .rpc('stamp_rally_participant_count', params: {'event_code': code});
    if (result is! int || result < 0) {
      throw const FormatException('Invalid participant count');
    }
    return result;
  }
}

final eventParticipantCountProvider =
    FutureProvider.autoDispose.family<int, String>((ref, code) async {
  if (code.isEmpty) throw ArgumentError('Event code is required');
  final repository = ref.watch(eventParticipationRepositoryProvider);
  final local =
      await ref.watch(stampRallyEventRepositoryProvider).fetchDetail(code);
  // 既存の端末内の参加記録も、詳細画面を開いた時点で同期する。
  if (local?.status == StampRallyEventStatus.inProgress ||
      local?.status == StampRallyEventStatus.completed) {
    await repository.join(code);
  }
  return repository.count(code);
});
