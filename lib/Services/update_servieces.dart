import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/app_version_model.dart';
import '../Utils/app_logger.dart';

class UpdateService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const int currentVersionCode = 1; // غير هذا الرقم مع كل تحديث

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

  bool isUpdateMandatory(AppVersion latestVersion) {
    return latestVersion.isMandatory &&
        currentVersionCode < latestVersion.versionCode;
  }

  bool isUpdateAvailable(AppVersion latestVersion) {
    return currentVersionCode < latestVersion.versionCode;
  }
}