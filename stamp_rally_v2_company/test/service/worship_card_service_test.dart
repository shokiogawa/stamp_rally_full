import 'package:flutter_test/flutter_test.dart';
import 'package:stamp_rally_v2_fvm/core/service/worship_card_service.dart';

void main() {
  test('local image is saved before metadata', () async {
    final calls = <String>[];
    final date = DateTime.utc(2025,1,1);
    await const WorshipCardService().save(
      validate: () async { calls.add('validate'); },
      saveImage: (_) async { calls.add('image'); return true; },
      saveMetadata: (value) async { expect(value,date); calls.add('metadata'); },
      acquiredAt: date,
    );
    expect(calls,['validate','image','metadata']);
  });
  test('failed local image does not create metadata', () async {
    var written = false;
    await expectLater(const WorshipCardService().save(
      validate: () async {},
      saveImage: (_) async => false,
      saveMetadata: (_) async { written = true; },
      acquiredAt: DateTime.utc(2025,1,1),
    ), throwsStateError);
    expect(written,isFalse);
  });
}
