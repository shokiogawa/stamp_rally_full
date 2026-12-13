import 'dart:io';
import 'package:stamp_rally_v2_fvm/core/supabase_client.dart';
import 'package:stamp_rally_v2_fvm/core/service/worship_card_service.dart';
import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stamp_rally_v2_fvm/core/@module/place/model/place_model.dart';
import 'package:stamp_rally_v2_fvm/core/provider/stamp_rally_event/selected_event_provider.dart';
import 'package:stamp_rally_v2_fvm/core/service/download_image.service.dart';
import 'package:stamp_rally_v2_fvm/feature/stamp_detail/validation/can_get_stamp_worship_card.validation.dart';

part 'worship_card_file_notifier.g.dart';

// 取得済参拝カード画像一覧の状態管理

@riverpod
class WorshipCardFilesNotifier extends _$WorshipCardFilesNotifier {
  // スタンプ取得可能かバリデーション
  CanGetStampWorshipCardValidation get canGetStampWorshipCardValidation =>
      ref.read(canGetStampWorshipCardValidationProvider);
  @override
  FutureOr<List<File>> build(String historicSpotId) async {
    return fetchFiles(historicSpotId);
  }

  // 参拝カードの画像を取得
  Future<List<File>> fetchFiles(String historicSpotId) async {
    final selectedEvent = ref.watch(selectedEventProvider);
    return await DownloadService.getWorshipCardImages(
        selectedEvent?.eventCode ?? '', historicSpotId);
  }

  // 参拝カードの画像を登録
  Future<void> registerWorshipCard(
      Uint8List imageBytes, PlaceModel place) async {
    final selectedEvent = ref.watch(selectedEventProvider);
    final eventCode = selectedEvent?.eventCode ?? '';
    if (eventCode.isEmpty) throw StateError('イベントが選択されていません');
    final client = ref.read(supabaseClientProvider);
    final owner = client.auth.currentUser?.id;
    if (owner == null) throw StateError('ログインが必要です');
    await const WorshipCardService().save(
      validate: () async { await canGetStampWorshipCardValidation.execute(place); },
      acquiredAt: DateTime.now(),
      saveImage: (at) async {
        if (client.auth.currentUser?.id != owner) throw StateError('アカウントが変更されました');
        return await DownloadService.saveWorshipCardImage(
          imageBytes, eventCode, historicSpotId, acquiredAt: at) != null;
      },
      saveMetadata: (at) async {
        if (client.auth.currentUser?.id != owner) throw StateError('アカウントが変更されました');
        await client.from('company_worship_cards').upsert({
          'user_id': owner, 'event_code': eventCode, 'spot_code': historicSpotId,
          'acquired_at': at.toIso8601String(),
        }, onConflict: 'user_id,event_code,spot_code,acquired_at', ignoreDuplicates: true);
      },
    );

    // 画像を保存した後に再度ファイルを取得して更新
    final files = await fetchFiles(historicSpotId);
    state = AsyncValue.data(files);
  }

  // 参拝カード取得可能確認
  Future<void> checkCanGet(PlaceModel place) async {
    await canGetStampWorshipCardValidation.execute(place);
  }
}
