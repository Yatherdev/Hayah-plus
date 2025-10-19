import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hayah/Services/profile_servieces.dart';
import '../Model/user_model.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ProfileService _profileService = ProfileService();

  // ----------------------------------------
  // 1) تسجيل حساب جديد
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
  // 2) إنشاء بروفايل جديد في Supabase
  // ----------------------------------------
  Future<UserData> createProfile({
    required String uid,
    required String email,
    required String firstName,
    required String secondName,
    required String phone,
    required String bloodType,
    required String governorate,
    required String center,
    required String village,
    String? lastDonate,
  }) async {
    try {
      print('🔥 Creating profile for UID: $uid');

      // ✅ Enhanced UUID validation
      if (uid.isEmpty || uid == 'uid') {
        throw Exception('Invalid UID: $uid - UID cannot be empty or "uid"');
      }

      // ✅ تأكد من أن الـ ID هو UUID صالح
      final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
      if (!uuidRegex.hasMatch(uid)) {
        throw Exception('Invalid UUID format: $uid');
      }

      // ✅ Double-check current user session
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('No authenticated user found');
      }

      // ✅ Verify the UID matches current user
      if (currentUser.id != uid) {
        print('⚠️ UID mismatch: passed=$uid, current=${currentUser.id}');
        // Use current user ID if it's valid
        if (currentUser.id.isNotEmpty && currentUser.id != 'uid' && uuidRegex.hasMatch(currentUser.id)) {
          uid = currentUser.id;
          print('✅ Using current user ID: $uid');
        } else {
          throw Exception('UID mismatch and current user ID is invalid');
        }
      }

      final data = {
        'id': uid,  // ✅ هذا يجب أن يكون UUID صالح
        'email': email,
        'first_name': firstName,
        'second_name': secondName,
        'phone': phone,
        'blood_type': bloodType,
        'governorate': governorate,
        'center': center,
        'village': village,
        'last_donate': lastDonate,
        'fcm_token': '',
        // ✅ Don't set created_at manually - let Supabase handle it
      };

      print('📦 Inserting profile data with ID: $uid');
      print('📦 Full data: $data');

      // ✅ Final UUID check before insertion
      if (data['id'] == 'uid' || data['id'].toString().isEmpty) {
        throw Exception('UUID corruption detected in final data: ${data['id']}');
      }

      final response = await _supabase
          .from('users')
          .insert(data)
          .select()
          .single();

      print('✅ Profile created successfully for user: $uid');
      return UserData.fromMap(response);
    } catch (e) {
      print('❌ Error creating profile: $e');
      print('❌ UID that caused error: $uid');
      rethrow;
    }
  }

  // ----------------------------------------
  // 3) تسجيل الدخول (Sign In)
  // ----------------------------------------
  Future<UserData?> signIn({
    required String email,
    required String password,
  }) async {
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
  }

  // ----------------------------------------
  // 4) تسجيل الخروج
  // ----------------------------------------
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // ----------------------------------------
  // 5) إعادة تعيين كلمة المرور
  // ----------------------------------------
  Future<void> resetPassword({required String email}) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  // ----------------------------------------
  // 6) المستخدم الحالي
  // ----------------------------------------
  User? get currentUser => _supabase.auth.currentUser;

  Stream<User?> authStateChanges() {
    return _supabase.auth.onAuthStateChange.map((event) => event.session?.user);
  }

  // ----------------------------------------
  // 7) جلب بروفايل المستخدم الحالي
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
  // 8) تحديث بيانات البروفايل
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
    await _profileService.updateProfile(
      uid: uid,
      firstName: firstName,
      secondName: secondName,
      phone: phone,
      bloodType: bloodType,
      governorate: governorate,
      center: center,
      village: village,
      lastDonate: lastDonate,
    );
  }

  // ----------------------------------------
  // 9) حذف الحساب
  // ----------------------------------------
  Future<void> deleteAccount() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    await _supabase.from('users').delete().eq('id', user.id);
    await _supabase.auth.admin.deleteUser(user.id);
  }
}