import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';

class ProfileService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ----------------------------------------
  // 1) جلب بيانات المستخدم الحالي - معدل
  // ----------------------------------------
  Future<UserData?> getCurrentUserProfile(String id) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', id)
          .maybeSingle(); // ✅ تغيير لـ maybeSingle

      return response != null ? UserData.fromMap(response) : null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // ----------------------------------------
  // 2) تحديث بيانات المستخدم - معدل
  // ----------------------------------------
  Future<void> updateProfile({
    required String uid,
    String? firstName,
    String? secondName,
    String? phone,
    String? bloodType,
    String? governorate,
    String? center,
    String? village,
    String? lastDonate,
  }) async {
    try {
      final updateData = {
        if (firstName != null) 'first_name': firstName,
        if (secondName != null) 'second_name': secondName,
        if (phone != null) 'phone': phone,
        if (bloodType != null) 'blood_type': bloodType,
        if (governorate != null) 'governorate': governorate,
        if (center != null) 'center': center,
        if (village != null) 'village': village,
        if (lastDonate != null) 'last_donate': lastDonate,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase
          .from('users')
          .update(updateData)
          .eq('id', uid);

      print('✅ Profile updated successfully for: $uid');
    } catch (e) {
      print('❌ Profile update error: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 3) جلب بروفايل يوزر معين (للاستخدام في الـ Cards)
  // ----------------------------------------
  Future<UserData?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();

      return response != null ? UserData.fromMap(response) : null;
    } catch (e) {
      print('❌ Error getting user profile: $e');
      return null;
    }
  }

  // ----------------------------------------
  // 4) حذف حساب المستخدم - زي ما كان
  // ----------------------------------------
  Future<void> deleteUser(String id) async {
    await _supabase.from('users').delete().eq('id', id);
    await _supabase.auth.signOut();
  }

  // ----------------------------------------
  // 5) الحصول على كل المستخدمين - زي ما كان
  // ----------------------------------------
  Future<List<UserData>> getAllUsers() async {
    final response = await _supabase.from('users').select();
    return (response as List).map((e) => UserData.fromMap(e)).toList();
  }

  // ----------------------------------------
  // 6) متابعة تغييرات المستخدم في الوقت الفعلي - زي ما كان
  // ----------------------------------------
  Stream<UserData?> listenToUserChanges(String id) {
    return _supabase
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) {
      if (rows.isEmpty) return null;
      return UserData.fromMap(rows.first);
    });
  }
}