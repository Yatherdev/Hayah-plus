import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';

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
    try {
      var query = _supabase
          .from('users')
          .stream(primaryKey: ['id'])
          .eq('blood_type', bloodType);

      return query.map((rows) {
        print('📊 SearchService: Received ${rows.length} users from database');

        // فلتر الأول على الـ client side علشان نستبعد المستخدم الحالي
        final filteredRows = rows.where((row) => row['id'] != _currentUserId).toList();
        print('👤 After filtering current user: ${filteredRows.length} users');

        final allUsers = filteredRows.map((r) {
          try {
            return UserData.fromMap(r);
          } catch (e) {
            print('❌ SearchService: Error parsing user data: $e');
            print('❌ SearchService: Problematic data: $r');
            return null;
          }
        }).where((user) => user != null).cast<UserData>().toList();

        // Apply location filter if provided
        if (locationQuery != null && locationQuery.isNotEmpty) {
          final queryLower = locationQuery.toLowerCase();
          print('🔍 SearchService: Applying location filter: $queryLower');

          final filteredUsers = allUsers.where((user) {
            return user.governorate.toLowerCase().contains(queryLower) ||
                user.center.toLowerCase().contains(queryLower) ||
                user.village.toLowerCase().contains(queryLower);
          }).toList();

          print('✅ SearchService: Filtered to ${filteredUsers.length} users by location');
          return filteredUsers;
        }

        print('✅ SearchService: Returning ${allUsers.length} users (no location filter)');
        return allUsers;
      }).handleError((error) {
        print('❌ SearchService: Stream error: $error');
        return <UserData>[];
      });
    } catch (e) {
      print('❌ SearchService: Error in searchDonors: $e');
      return Stream.value(<UserData>[]);
    }
  }

  /// البحث المتقدم مع فلاتر متعددة
  Stream<List<UserData>> advancedSearch({
    required String bloodType,
    String? governorate,
    String? center,
    String? village,
    String? locationQuery,
  }) {
    try {
      print('🔍 SearchService: Advanced search - bloodType: $bloodType, governorate: $governorate, center: $center, village: $village, locationQuery: $locationQuery');

      var query = _supabase
          .from('users')
          .stream(primaryKey: ['id'])
          .eq('blood_type', bloodType);

      return query.map((rows) {
        print('📊 SearchService: Advanced search received ${rows.length} users');

        // فلتر الأول على الـ client side علشان نستبعد المستخدم الحالي
        final filteredRows = rows.where((row) => row['id'] != _currentUserId).toList();
        print('👤 After filtering current user: ${filteredRows.length} users');

        final allUsers = filteredRows.map((r) {
          try {
            return UserData.fromMap(r);
          } catch (e) {
            print('❌ SearchService: Error parsing user data: $e');
            return null;
          }
        }).where((user) => user != null).cast<UserData>().toList();

        // Apply additional location query filter if provided
        if (locationQuery != null && locationQuery.isNotEmpty) {
          final queryLower = locationQuery.toLowerCase();
          final filteredUsers = allUsers.where((user) {
            return user.governorate.toLowerCase().contains(queryLower) ||
                user.center.toLowerCase().contains(queryLower) ||
                user.village.toLowerCase().contains(queryLower);
          }).toList();

          print('✅ SearchService: Advanced search filtered to ${filteredUsers.length} users');
          return filteredUsers;
        }

        print('✅ SearchService: Advanced search returning ${allUsers.length} users');
        return allUsers;
      }).handleError((error) {
        print('❌ SearchService: Advanced search stream error: $error');
        return <UserData>[];
      });
    } catch (e) {
      print('❌ SearchService: Error in advancedSearch: $e');
      return Stream.value(<UserData>[]);
    }
  }

  /// دالة مساعدة للتحقق من وجود المستخدم الحالي في النتائج
  bool isCurrentUserInResults(List<UserData> users) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;

    return users.any((user) => user.id == currentUserId);
  }
}