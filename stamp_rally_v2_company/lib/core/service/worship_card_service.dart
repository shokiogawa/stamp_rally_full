typedef CardMetadataWriter = Future<void> Function(DateTime acquiredAt);
typedef CardImageWriter = Future<bool> Function(DateTime acquiredAt);

class WorshipCardService {
  const WorshipCardService();

  Future<void> save({
    required Future<void> Function() validate,
    required CardImageWriter saveImage,
    required CardMetadataWriter saveMetadata,
    required DateTime acquiredAt,
  }) async {
    await validate();
    if (!await saveImage(acquiredAt)) {
      throw StateError('画像保存に失敗しました');
    }
    await saveMetadata(acquiredAt.toUtc());
  }
}
