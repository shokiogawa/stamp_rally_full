import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:stamp_rally_v2_fvm/core/service/legacy_image_service.dart';

void main() {
  late Directory root;
  late Directory account;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('legacy_card_test');
    account = Directory('${root.path}/accounts/a');
  });
  tearDown(() async { await root.delete(recursive: true); });
  test('old reversed path restored only after ownership claim; original retained', () async {
    final old = File('${root.path}/spot/event/worship_card/2025-01-01 12:00:00.000_worship_card.png');
    await old.parent.create(recursive: true);
    await old.writeAsBytes([1,2,3]);
    const service = LegacyImageService();
    Future<List<File>> restore(bool allowed) => service.restoreWorship(
      root:root,account:account,event:'event',spot:'spot',allowUnowned:allowed);
    expect(await restore(false),isEmpty);
    final files = await restore(true);
    expect(files,hasLength(1));
    expect(await files.single.readAsBytes(),[1,2,3]);
    expect(await old.exists(),isTrue);
    expect(await restore(true),hasLength(1));
  });
  test('complete card restored only to authorized account', () async {
    final old = File('${root.path}/event/complete_card/complete_card.png');
    await old.parent.create(recursive:true);
    await old.writeAsBytes([4]);
    const service = LegacyImageService();
    expect(await service.restoreComplete(root:root,account:account,event:'event',allowUnowned:false),isNull);
    final file = await service.restoreComplete(root:root,account:account,event:'event',allowUnowned:true);
    expect(await file!.readAsBytes(),[4]);
    expect(await old.exists(),isTrue);
  });
  test('invalid directory segments rejected', () {
    expect(LegacyImageService.safeSegment('..'),isFalse);
    expect(LegacyImageService.safeSegment('a/b'),isFalse);
    expect(LegacyImageService.safeSegment('event'),isTrue);
  });
}
