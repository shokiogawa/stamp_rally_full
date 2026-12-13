import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stamp_rally_v2_fvm/core/service/legacy_image_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:stamp_rally_v2_fvm/core/utility/logger.dart';

class DownloadService {
  static Future<Directory> _accountDirectory() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) throw StateError('ログインが必要です');
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/accounts/${user.id}');
  }

  // 参拝カード保存
  static Future<File?> saveWorshipCardImage(
      Uint8List imageBytes, String eventCode, String historicSpotId, {DateTime? acquiredAt}) async {
    try {
      // Get the temporary directory of the device
      final directory = await _accountDirectory();

      // Create the directory path
      final dirPath =
          '${directory.path}/$eventCode/$historicSpotId/worship_card';
      final dir = Directory(dirPath);

      // Ensure the directory exists
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      // Create the file path
      final filePath = '$dirPath/${(acquiredAt ?? DateTime.now()).toLocal()}_worship_card.png';

      // Write the image bytes to the file
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);
      return file;
    } catch (e) {
      logger.e('Error saving image: $e');
      return null;
    }
  }

  // 参拝カード一覧取得
  static Future<List<File>> getWorshipCardImages(
      String eventCode, String historicSpotId) async {
    try {
      logger.i('Retrieving files for historic spot ID: $historicSpotId');
      // Get the application documents directory
      final directory = await _accountDirectory();
      final root = await getApplicationDocumentsDirectory();
      final owner = Supabase.instance.client.auth.currentUser?.id;
      if (owner == null || directory.path != '${root.path}/accounts/$owner') return [];
      final prefs = await SharedPreferences.getInstance();
      final files = await const LegacyImageService().restoreWorship(
        root: root, account: directory, event: eventCode, spot: historicSpotId,
        allowUnowned: prefs.getString('company_legacy_stamp_owner_v1') == owner,
      );
      return Supabase.instance.client.auth.currentUser?.id == owner ? files : [];
    } catch (e) {
      logger.e('Error retrieving files: $e');
      return [];
    }
  }

  // 完了カード保存
  static Future<File?> saveCompleteCardImage(
      Uint8List imageBytes, String eventCode) async {
    try {
      // Get the temporary directory of the device
      final directory = await _accountDirectory();

      // Create the directory path
      final dirPath = '${directory.path}/$eventCode/complete_card';
      final dir = Directory(dirPath);

      // Ensure the directory exists
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      // Create the file path
      final filePath = '$dirPath/complete_card.png';

      // Write the image bytes to the file
      final file = File(filePath);
      await file.writeAsBytes(imageBytes);
      return file;
    } catch (e) {
      logger.e('Error saving image: $e');
      return null;
    }
  }

  // 完了カード取得
  static Future<File?> getCompleteCardImage(String eventCode) async {
    try {
      // Get the application documents directory
      final directory = await _accountDirectory();

      final root = await getApplicationDocumentsDirectory();
      final owner = Supabase.instance.client.auth.currentUser?.id;
      if (owner == null || directory.path != '${root.path}/accounts/$owner') return null;
      final prefs = await SharedPreferences.getInstance();
      final file = await const LegacyImageService().restoreComplete(
        root: root, account: directory, event: eventCode,
        allowUnowned: prefs.getString('company_legacy_stamp_owner_v1') == owner,
      );
      return Supabase.instance.client.auth.currentUser?.id == owner ? file : null;
    } catch (e) {
      return null;
    }
  }

  /// Retrieves a saved image from the device's local storage using the [fileName].
  static Future<File?> getWorshipCardImage(String historicSpotId) async {
    try {
      // Get the application documents directory
      final directory = await _accountDirectory();

      // Create the file path
      final filePath =
          '${directory.path}/$historicSpotId/${DateTime.now()}_worship_card.png';

      // Check if the file exists
      final file = File(filePath);
      if (await file.exists()) {
        return file;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
