import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final participationRepositoryProvider = Provider<ParticipationRepository>(
  (ref) => ParticipationRepository(ref.watch(supabaseClientProvider)),
);

final eventCountsProvider = FutureProvider.autoDispose<Map<String, int>>((
  ref,
) async {
  final rows = await ref
      .watch(supabaseClientProvider)
      .rpc('event_participant_counts');
  return {
    for (final row in rows as List)
      row['event_code'] as String: (row['total'] as num).toInt(),
  };
});

final stampCountsProvider = FutureProvider.autoDispose
    .family<Map<String, int>, String>((ref, code) async {
      final rows = await ref
          .watch(supabaseClientProvider)
          .rpc('stamp_holder_counts', params: {'target_event': code});
      return {
        for (final row in rows as List)
          row['spot_code'] as String: (row['total'] as num).toInt(),
      };
    });

class ParticipationRepository {
  ParticipationRepository(this.client);
  final SupabaseClient client;

  String get userId =>
      client.auth.currentUser?.id ?? (throw StateError('ユーザー登録が必要です'));

  Future<void> join(String eventCode) async {
    await client
        .from('event_participants')
        .upsert(
          {'user_id': userId, 'event_code': eventCode},
          onConflict: 'user_id,event_code',
          ignoreDuplicates: true,
        );
  }

  Future<void> acquire(String eventCode, String spotCode) async {
    await join(eventCode);
    await client
        .from('stamp_holders')
        .upsert(
          {'user_id': userId, 'event_code': eventCode, 'spot_code': spotCode},
          onConflict: 'user_id,event_code,spot_code',
          ignoreDuplicates: true,
        );
  }
}

class PeopleCount extends ConsumerWidget {
  const PeopleCount({super.key, required this.eventCode, this.spotCode});
  final String eventCode;
  final String? spotCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = spotCode == null ? '参加者' : '取得者';
    const style = TextStyle(fontSize: 12);
    if (eventCode.trim().isEmpty) {
      return Text('$label：取得できません', style: style);
    }

    final provider =
        spotCode == null ? eventCountsProvider : stampCountsProvider(eventCode);
    final counts = ref.watch(provider);
    final text = counts.when(
      skipLoadingOnRefresh: false,
      data: (totals) => '$label ${totals[spotCode ?? eventCode] ?? 0}人',
      loading: () => '$label：取得中…',
      error: (_, __) => '$label：取得できません',
    );
    return Text(text, style: style);
  }
}
