import 'dart:io';

class LegacyImageService {
  const LegacyImageService();

  static bool safeSegment(String value) =>
      value.isNotEmpty && value != '.' && value != '..' &&
      !value.contains('/') && !value.contains('\\');

  static DateTime? worshipDate(String filename) {
    const suffix = '_worship_card.png';
    if (!filename.endsWith(suffix)) return null;
    return DateTime.tryParse(filename.substring(0, filename.length - suffix.length));
  }

  // Historical notifier passed spot and event in reverse order.
  Future<List<File>> restoreWorship({
    required Directory root,
    required Directory account,
    required String event,
    required String spot,
    required bool allowUnowned,
  }) async {
    if (!safeSegment(event) || !safeSegment(spot)) return [];
    final destination = Directory('${account.path}/$event/$spot/worship_card');
    final sources = [
      Directory('${account.path}/$spot/$event/worship_card'),
      if (allowUnowned) ...[
        Directory('${root.path}/$event/$spot/worship_card'),
        Directory('${root.path}/$spot/$event/worship_card'),
      ],
    ];
    for (final source in sources) {
      if (source.path == destination.path || !await source.exists()) continue;
      await for (final entity in source.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (worshipDate(name) == null) continue;
        await destination.create(recursive: true);
        final target = File('${destination.path}/$name');
        if (!await target.exists()) await entity.copy(target.path);
      }
    }
    if (!await destination.exists()) return [];
    return destination.listSync(followLinks: false).whereType<File>()
      .where((file) => worshipDate(file.uri.pathSegments.last) != null).toList();
  }

  Future<File?> restoreComplete({
    required Directory root,
    required Directory account,
    required String event,
    required bool allowUnowned,
  }) async {
    if (!safeSegment(event)) return null;
    final target = File('${account.path}/$event/complete_card/complete_card.png');
    if (await target.exists()) return target;
    if (!allowUnowned) return null;
    final source = File('${root.path}/$event/complete_card/complete_card.png');
    if (!await source.exists()) return null;
    await target.parent.create(recursive: true);
    return source.copy(target.path);
  }
}
