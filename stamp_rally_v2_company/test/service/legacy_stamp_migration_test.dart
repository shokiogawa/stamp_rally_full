import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stamp_rally_v2_fvm/core/service/legacy_stamp_migration.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('legacy owner and account-specific data remain separated', () async {
    final event = jsonEncode({'code':'legacy','status':'completed'});
    final own = jsonEncode({'code':'own','status':'inProgress'});
    SharedPreferences.setMockInitialValues({
      LegacyStampMigration.ownerKey:'a',
      'stampRallyEvent':[event],
      'b/stampRallyEvent':[own],
    });
    final prefs = await SharedPreferences.getInstance();
    expect(LegacyStampMigration.readSnapshot(prefs,'a').events.single.code,'legacy');
    expect(LegacyStampMigration.readSnapshot(prefs,'b').events.single.code,'own');
    await prefs.setBool('${LegacyStampMigration.donePrefix}a',true);
    expect(LegacyStampMigration.readSnapshot(prefs,'a').length,0);
    expect(prefs.getStringList('stampRallyEvent'),[event]);
  });
}
