import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';
import '../Utils/app_logger.dart';

/// Service مخصص لعمليات البحث في قاعدة البيانات
class SearchService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// الحصول على ID المستخدم الحالي
  String? get _currentUserId => _supabase.auth.currentUser?.id;

  /// البحث عن المتبرعين حسب فصيلة الدم والموقع
  Stream<List<UserData>> searchDonors({
    required String bloodType,
    String? locationQuery,
  }) {
    return Stream.fromFuture(_fetchDonors(
      bloodType: bloodType,
      locationQuery: locationQuery,
    ));
  }

  /// البحث المتقدم مع فلاتر متعددة
  Stream<List<UserData>> advancedSearch({
    required String bloodType,
    String? governorate,
    String? center,
    String? village,
    String? locationQuery,
  }) {
    return Stream.fromFuture(_fetchDonors(
      bloodType: bloodType,
      governorate: governorate,
      center: center,
      village: village,
      locationQuery: locationQuery,
    ));
  }

  /// دالة مساعدة للتحقق من وجود المستخدم الحالي في النتائج
  bool isCurrentUserInResults(List<UserData> users) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;

    return users.any((user) => user.id == currentUserId);
  }

  Future<List<UserData>> _fetchDonors({
    required String bloodType,
    String? governorate,
    String? center,
    String? village,
    String? locationQuery,
  }) async {
    try {
      final response = await _supabase.rpc('search_donors', params: {
        'p_blood_type': bloodType,
        'p_governorate': _emptyToNull(governorate),
        'p_center': _emptyToNull(center),
        'p_village': _emptyToNull(village),
        'p_location_query': _emptyToNull(locationQuery),
        'p_exclude_id': _currentUserId,
      }).limit(100);

      final users = (response as List)
          .map((row) => UserData.fromMap(Map<String, dynamic>.from(row as Map)))
          .toList();
      AppLogger.d('SearchService: ${users.length} donors for blood type $bloodType');
      return users;
    } catch (e) {
      AppLogger.e('SearchService: donor search failed: $e');
      return <UserData>[];
    }
  }

  String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
