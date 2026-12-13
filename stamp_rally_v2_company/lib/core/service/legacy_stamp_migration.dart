import 'dart:convert';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/model/stamp_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/repository/stamp_repository.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/model/stamp_rally_event_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp_rally_event/repository/stamp_rally_event_repository.dart';
import 'package:stamp_rally_v2_fvm/core/@module/complete_card/model/complete_card_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/@module/complete_card/repository/complete_card_repository.dart';
import 'package:stamp_rally_v2_fvm/core/shared_preferences_provider.dart';
import 'package:stamp_rally_v2_fvm/core/service/stamp_service.dart';
import 'package:stamp_rally_v2_fvm/core/service/participation_service.dart';

final legacyStampMigrationProvider = Provider<LegacyStampMigration>(
  (ref) => LegacyStampMigration(ref));

class LegacySnapshot {
  final stamps = <StampLocalModel>[];
  final events = <StampRallyEventLocalModel>[];
  final cards = <CompleteCardLocalModel>[];
  int get length => stamps.length + events.length + cards.length;
  bool get isNotEmpty => length > 0;
}

class LegacyStampMigration {
  LegacyStampMigration(this.ref);
  final Ref ref;
  static const ownerKey = 'company_legacy_stamp_owner_v1';
  static const donePrefix = 'company_stamp_migration_done_v2/';

  static LegacySnapshot readSnapshot(SharedPreferences prefs, String owner) {
    final result = LegacySnapshot();
    if (prefs.getBool('$donePrefix$owner') == true) return result;
    final claimed = prefs.getString(ownerKey);
    for (final key in prefs.getKeys()) {
      final String local;
      if (key.startsWith('$owner/')) {
        local = key.substring(owner.length + 1);
      } else if (claimed == null || claimed == owner) {
        local = key;
      } else {
        continue;
      }
      if (local.startsWith('${SharedPreferenceKeys.stamp.name}"/"')) {
        for (final raw in prefs.getStringList(key) ?? <String>[]) {
          final stamp = StampLocalModel.fromJson(jsonDecode(raw) as Map<String,dynamic>);
          if (stamp.stampedDateTimeList.isNotEmpty) result.stamps.add(stamp);
        }
      } else if (local == SharedPreferenceKeys.stampRallyEvent.name) {
        for (final raw in prefs.getStringList(key) ?? <String>[]) {
          final event = StampRallyEventLocalModel.fromJson(jsonDecode(raw) as Map<String,dynamic>);
          if (event.status != null && event.status != StampRallyEventStatus.notStarted) result.events.add(event);
        }
      } else if (local.startsWith(SharedPreferenceKeys.completeCard.name)) {
        final raw = prefs.getString(key);
        if (raw != null) result.cards.add(CompleteCardLocalModel.fromJson(jsonDecode(raw) as Map<String,dynamic>));
      }
    }
    return result;
  }

  Future<LegacySnapshot> pending() async {
    final owner = ref.read(stampRepositoryProvider).userId;
    return readSnapshot(await ref.read(sharedPreferencesProvider.future), owner);
  }

  Future<void> migrate(String owner) async {
    final repo = ref.read(stampRepositoryProvider);
    final events = ref.read(stampRallyEventRepositoryProvider);
    final cards = ref.read(completeCardRepositoryProvider);
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (repo.userId != owner) throw StateError('アカウントが変更されました');
    final data = readSnapshot(prefs, owner);
    if (!data.isNotEmpty) return;
    if (prefs.getString(ownerKey) == null) {
      if (!await prefs.setString(ownerKey, owner)) throw StateError('移行の保存に失敗しました');
    }
    await StampService(repo).migrate(owner, data.stamps);
    for (final event in data.events) {
      await ParticipationService(events).save(owner, event);
    }
    for (final card in data.cards) {
      await cards.register(card, owner: owner);
    }
    if (repo.userId != owner) throw StateError('アカウントが変更されました');
    if (!await prefs.setBool('$donePrefix$owner', true)) throw StateError('移行の保存に失敗しました');
  }
}
