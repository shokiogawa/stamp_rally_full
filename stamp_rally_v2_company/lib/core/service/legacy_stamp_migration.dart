import 'dart:convert';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/model/stamp_local_model.dart';
import 'package:stamp_rally_v2_fvm/core/@module/stamp/repository/stamp_repository.dart';
import 'package:stamp_rally_v2_fvm/core/shared_preferences_provider.dart';
import 'package:stamp_rally_v2_fvm/core/service/stamp_service.dart';

final legacyStampMigrationProvider = Provider<LegacyStampMigration>((ref) =>
    LegacyStampMigration(ref));

class LegacyStampMigration {
  LegacyStampMigration(this.ref);
  final Ref ref;
  static const ownerKey = 'company_legacy_stamp_owner_v1';
  static const donePrefix = 'company_stamp_migration_done_v1/';

  Future<List<StampLocalModel>> pending() async {
    final repo = ref.read(stampRepositoryProvider);
    final owner = repo.userId;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (prefs.getBool('$donePrefix$owner') == true) return [];
    final claimed = prefs.getString(ownerKey);
    final legacyPrefix = '${SharedPreferenceKeys.stamp.name}"/"';
    final result = <StampLocalModel>[];
    for (final key in prefs.getKeys()) {
      final legacy = key.startsWith(legacyPrefix);
      final owned = key.startsWith('$owner/$legacyPrefix');
      if (!owned && !(legacy && (claimed == null || claimed == owner))) continue;
      for (final raw in prefs.getStringList(key) ?? <String>[]) {
        final stamp = StampLocalModel.fromJson(jsonDecode(raw) as Map<String,dynamic>);
        if (stamp.stampedDateTimeList.isNotEmpty) result.add(stamp);
      }
    }
    return result;
  }

  Future<void> migrate() async {
    final repo = ref.read(stampRepositoryProvider);
    final owner = repo.userId;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final data = await pending();
    if (repo.userId != owner) throw StateError('アカウントが変更されました');
    if (data.isEmpty) return;
    if (prefs.getString(ownerKey) == null) {
      if (!await prefs.setString(ownerKey, owner)) throw StateError('移行の保存に失敗しました');
    }
    await StampService(repo).migrate(owner, data);
    if (repo.userId != owner) throw StateError('アカウントが変更されました');
    if (!await prefs.setBool('$donePrefix$owner', true)) throw StateError('移行の保存に失敗しました');
  }
}
