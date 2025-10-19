import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';

/// Service مخصص للاتصالات والطلبات
class CommunicationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// إجراء مكالمة هاتفية
  Future<bool> makePhoneCall(String phone) async {
    try {
      final uri = Uri.parse('tel:$phone');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return true;
      }
      return false;
    } catch (e) {
      print('❌ CommunicationService: Error making phone call: $e');
      return false;
    }
  }

  /// إرسال طلب تبرع
  Future<bool> sendDonationRequest({
    required String toUid,
    required String bloodType,
    String? message,
  }) async {
    try {
      final fromUid = _supabase.auth.currentUser?.id ?? '';
      if (fromUid.isEmpty) {
        throw Exception('يجب تسجيل الدخول لإرسال الطلب');
      }

      print('📤 CommunicationService: Sending request from $fromUid to $toUid');

      // Get sender's data
      final fromUserResponse = await _supabase
          .from('users')
          .select()
          .eq('id', fromUid)
          .single();

      final fromUser = UserData.fromMap(fromUserResponse);

      // Get receiver's data
      final toUserResponse = await _supabase
          .from('users')
          .select()
          .eq('id', toUid)
          .single();

      final toUser = UserData.fromMap(toUserResponse);

      // Create request with complete data
      final requestData = {
        'from_uid': fromUid,
        'to_uid': toUid,
        'blood_type': bloodType,
        'message': message ?? 'طلب تبرع بفصيلة دم $bloodType',
        'status': 'pending',
        'timestamp': DateTime.now().toIso8601String(),
        // Sender data
        'from_name': '${fromUser.firstName} ${fromUser.secondName}',
        'from_phone': fromUser.phone,
        'from_governorate': fromUser.governorate,
        'from_center': fromUser.center,
        'from_village': fromUser.village,
        // Receiver data
        'to_name': '${toUser.firstName} ${toUser.secondName}',
        'to_phone': toUser.phone,
        'to_governorate': toUser.governorate,
        'to_center': toUser.center,
        'to_village': toUser.village,
      };

      print('📦 CommunicationService: Request data: $requestData');

      final response = await _supabase
          .from('requests')
          .insert(requestData)
          .select()
          .single();

      print('✅ CommunicationService: Request sent successfully: ${response['id']}');
      return true;
    } catch (e) {
      print('❌ CommunicationService: Error sending request: $e');
      return false;
    }
  }

  /// التحقق من صحة رقم الهاتف
  bool isValidPhoneNumber(String phone) {
    final phoneRegex = RegExp(r'^(?:\+201|01)[0-2,5]{1}[0-9]{8}$');
    return phoneRegex.hasMatch(phone);
  }

  /// تنسيق رقم الهاتف
  String formatPhoneNumber(String phone) {
    // Remove any non-digit characters
    final digits = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    // Format Egyptian phone numbers
    if (digits.startsWith('01') && digits.length == 11) {
      return '+2$digits';
    } else if (digits.startsWith('201') && digits.length == 12) {
      return '+$digits';
    }
    
    return phone; // Return original if can't format
  }

  /// إرسال إشعار (للمستقبل)
  Future<void> sendNotification({
    required String toUid,
    required String title,
    required String body,
  }) async {
    try {
      // TODO: Implement push notification
      print('📱 CommunicationService: Sending notification to $toUid: $title - $body');
    } catch (e) {
      print('❌ CommunicationService: Error sending notification: $e');
    }
  }

  /// الحصول على معلومات المستخدم الحالي
  UserData? getCurrentUser() {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) return null;
    
    // Note: This is a simplified version. In a real app, you'd fetch from database
    return UserData(
      id: currentUser.id,
      firstName: '',
      secondName: '',
      email: currentUser.email ?? '',
      phone: '',
      bloodType: '',
      governorate: '',
      center: '',
      village: '',
      fcmToken: '',
    );
  }

  /// التحقق من تسجيل الدخول
  bool isLoggedIn() {
    return _supabase.auth.currentUser != null;
  }

  /// الحصول على معرف المستخدم الحالي
  String? getCurrentUserId() {
    return _supabase.auth.currentUser?.id;
  }
}
