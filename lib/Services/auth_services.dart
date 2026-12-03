import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_services.dart';
import '../Model/user_model.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ProfileService _profileService = ProfileService();

  // ----------------------------------------
  // 1) تسجيل حساب جديد - زي ما كان
  // ----------------------------------------
  Future<User> signUpAuth({
    required String email,
    required String password,
  }) async {
    final res = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (res.user == null) {
      throw Exception('فشل إنشاء المستخدم');
    }
    return res.user!;
  }

  // ----------------------------------------
  // 2) إنشاء بروفايل جديد في Supabase - معدل
  // ----------------------------------------
  Future<UserData> createProfile({
    required String uid,
    required String email,
    required String firstName,
    required String secondName,
    required String bloodType,
    required String governorate,
    required String center,
    required String village,
    String? lastDonate,
  }) async {
    try {
      print('🔥 Creating profile for UID: $uid');

      // ✅ UUID validation
      final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
      if (!uuidRegex.hasMatch(uid)) {
        throw Exception('Invalid UUID format: $uid');
      }

      final data = {
        'id': uid,
        'email': email,
        'first_name': firstName,
        'second_name': secondName,
        'blood_type': bloodType,
        'governorate': governorate,
        'center': center,
        'village': village,
        'last_donate': lastDonate,
        'fcm_token': '',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      print('📦 Inserting profile data with ID: $uid');

      final response = await _supabase
          .from('users')
          .insert(data)
          .select()
          .maybeSingle();

      if (response == null) {
        throw Exception('فشل إنشاء البروفايل: لم يتم إرجاع بيانات');
      }

      print('✅ Profile created successfully for user: $uid');
      return UserData.fromMap(response);
    } catch (e) {
      print('❌ Error creating profile: $e');
      print('❌ UID that caused error: $uid');
      rethrow;
    }
  }

  // ----------------------------------------
  // 3) تسجيل الدخول (Sign In) - معدل مع try-catch
  // ----------------------------------------
  Future<UserData?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (res.user == null) return null;
      final uid = res.user!.id;

      final profile = await _supabase
          .from('users')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (profile == null) return null;

      return UserData.fromMap(profile);
    } catch (e) {
      print('❌ Error signing in: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 4) تسجيل الخروج - زي ما كان
  // ----------------------------------------
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // ----------------------------------------
  // 5) إعادة تعيين كلمة المرور - معدل
  // ----------------------------------------
  Future<void> resetPassword({required String email, String? redirectTo}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: redirectTo ?? 'hayah://auth-callback',
      );
    } catch (e) {
      print('❌ Error resetting password: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 6) المستخدم الحالي - زي ما كان
  // ----------------------------------------
  User? get currentUser => _supabase.auth.currentUser;

  Stream<User?> authStateChanges() {
    return _supabase.auth.onAuthStateChange.map((event) => event.session?.user);
  }

  // ----------------------------------------
  // 7) جلب بروفايل المستخدم الحالي - معدل
  // ----------------------------------------
  Future<UserData?> getCurrentUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final profile = await _supabase
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (profile == null) return null;
    return UserData.fromMap(profile);
  }

  // ----------------------------------------
  // 8) تحديث بيانات البروفايل - معدل
  // ----------------------------------------
  Future<void> updateProfile({
    required String uid,
    String? firstName,
    String? secondName,
    String? bloodType,
    String? governorate,
    String? center,
    String? village,
    String? lastDonate,
  }) async {
    try {
      print('🔄 Updating profile for: $uid');
      final updateData = {
        if (firstName != null) 'first_name': firstName,
        if (secondName != null) 'second_name': secondName,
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
  // 9) حذف الحساب - معدل
  // ----------------------------------------

  Future<void> deleteAccount() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // حذف بيانات المستخدم من جدول users
      await _supabase.from('users').delete().eq('id', user.id);
      
      // تسجيل الخروج (لا يمكن حذف المستخدم من client side بدون admin privileges)
      await _supabase.auth.signOut();
      
      print('✅ Account deleted successfully');
    } catch (e) {
      print('❌ Error deleting account: $e');
      rethrow;
    }
  }
}