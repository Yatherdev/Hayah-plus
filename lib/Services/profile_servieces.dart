
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';

class ProfileService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ----------------------------------------
  // 1) جلب بيانات المستخدم الحالي - مصحح
  // ----------------------------------------
  Future<UserData?> getCurrentUserProfile(String id) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', id)
          .single();

      // التصحيح هنا - مش بنحتاج نcheck empty
      return UserData.fromMap(response);
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // ----------------------------------------
  // 2) تحديث بيانات المستخدم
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
    await _supabase
        .from('users')
        .update({
      if (firstName != null) 'first_name': firstName,
      if (secondName != null) 'second_name': secondName,
      if (phone != null) 'phone': phone,
      if (bloodType != null) 'blood_type': bloodType,
      if (governorate != null) 'governorate': governorate,
      if (center != null) 'center': center,
      if (village != null) 'village': village,
      if (lastDonate != null) 'last_donate': lastDonate,
    })
        .eq('id', uid);
  }

  // ----------------------------------------
  // 3) حذف حساب المستخدم
  // ----------------------------------------
  Future<void> deleteUser(String id) async {
    await _supabase.from('users').delete().eq('id', id);
    await _supabase.auth.signOut();
  }

  // ----------------------------------------
  // 4) الحصول على كل المستخدمين
  // ----------------------------------------
  Future<List<UserData>> getAllUsers() async {
    final response = await _supabase.from('users').select();
    return (response as List).map((e) => UserData.fromMap(e)).toList();
  }

  // ----------------------------------------
  // 5) متابعة تغييرات المستخدم في الوقت الفعلي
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