import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stamp_rally_v2_fvm/core/@module/complete_card/model/complete_card_local_model.dart';

part 'complete_card_repository.g.dart';

@riverpod
CompleteCardRepository completeCardRepository(Ref ref) => CompleteCardRepository(ref);

class CompleteCardRepository {
  final Ref ref;
  const CompleteCardRepository(this.ref);

  String get userId => ref.read(supabaseClientProvider).auth.currentUser?.id ??
      (throw StateError('ログインが必要です'));

  Future<void> register(CompleteCardLocalModel dto, {String? owner}) async {
    final user = owner ?? userId;
    if (user != userId) throw StateError('アカウントが変更されました');
    await ref.read(supabaseClientProvider).from('company_complete_cards').upsert({
      'user_id': user, 'event_code': dto.eventCode, 'payload': dto.toJson(),
    }, onConflict: 'user_id,event_code', ignoreDuplicates: true);
  }

  Future<bool> isExist(String eventCode) async => await fetch(eventCode) != null;

  Future<CompleteCardLocalModel?> fetch(String eventCode) async {
    final owner = userId;
    final row = await ref.read(supabaseClientProvider).from('company_complete_cards')
        .select('payload').eq('user_id', owner).eq('event_code', eventCode).maybeSingle();
    if (owner != userId) throw StateError('アカウントが変更されました');
    return row == null ? null : CompleteCardLocalModel.fromJson(
      Map<String,dynamic>.from(row['payload'] as Map));
  }
}
