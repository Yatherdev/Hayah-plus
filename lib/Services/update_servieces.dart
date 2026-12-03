import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/app_version_model.dart';
import '../Utils/app_logger.dart';

class UpdateService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// versionCode الحقيقي من بيانات التطبيق (pubspec version: x.y.z+N)
  static Future<int> get currentVersionCode async {
    try {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber) ?? 1;
    } catch (_) {
      return 1;
    }
  }

  Future<AppVersion?> checkForUpdates() async {
    try {
      final response = await _supabase
          .from('app_versions')
          .select()
          .eq('is_active', true)
          .order('version_code', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        return null;
      }
      return AppVersion.fromMap(response);
    } catch (e) {
      AppLogger.e('Error checking updates: $e');
      return null;
    }
  }

  Future<bool> isUpdateMandatory(AppVersion latestVersion) async {
    final current = await currentVersionCode;
    return latestVersion.isMandatory && current < latestVersion.versionCode;
  }

  Future<bool> isUpdateAvailable(AppVersion latestVersion) async {
    final current = await currentVersionCode;
    return current < latestVersion.versionCode;
  }
}
