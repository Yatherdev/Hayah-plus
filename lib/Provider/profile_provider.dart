import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/user_model.dart';
import '../../Services/auth_services.dart';
import '../../Utils/custom_toast.dart';

class ProfileProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SupabaseClient _supabase = Supabase.instance.client;

  bool loading = true;
  bool editMode = false;
  UserData? userData;

  // عشان نوصلها من الواجهة ومانكسرش الـ UI بتاعك الحالي
  final Map<String, TextEditingController> controllers = {
    'phone': TextEditingController(),
    'governorate': TextEditingController(),
    'center': TextEditingController(),
    'village': TextEditingController(),
    'bloodType': TextEditingController(),
    'lastDonate': TextEditingController(),
  };

  ProfileProvider() {
    loadProfile();
  }

  // نفس الدالة اللي كانت عندك بس اتنقلت هنا
  Future<void> loadProfile({BuildContext? context, bool showToast = false}) async {
    loading = true;
    notifyListeners();

    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser != null) {
        userData = await _authService.getCurrentUserProfile();
        _updateControllersFromUser();
        if (showToast && context != null) {
          AnimatedToast.show(
            context,
            message: 'تم التحديث بنجاح 🔄',
            type: ToastType.success,
          );
        }
      } else {
        _clearControllers();
      }
    } catch (e) {
      _clearControllers();
      if (context != null) {
        AnimatedToast.show(
          context,
          message: 'حصل خطأ أثناء التحديث: $e',
          type: ToastType.error,
        );
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // دالة خاصة لتحديث الـ TextEditingControllers
  void _updateControllersFromUser() {
    if (userData == null) {
      _clearControllers();
    } else {
      controllers['phone']?.text = userData!.phone;
      controllers['governorate']?.text = userData!.governorate;
      controllers['center']?.text = userData!.center;
      controllers['village']?.text = userData!.village;
      controllers['bloodType']?.text = userData!.bloodType;
      controllers['lastDonate']?.text = _formatLastDonate(userData!.lastDonate);
    }
  }

  void _clearControllers() {
    controllers.forEach((key, c) => c.clear());
  }

  // === نفس الدوال المساعدة اللي عندك (من غير ما نكسر أسماء حقول ال DB ولا الUI) ===

  String _formatLastDonate(String? lastDonate) {
    if (lastDonate == null || lastDonate.isEmpty) return '';

    final date = DateTime.tryParse(lastDonate);
    if (date == null) return lastDonate;

    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays < 1) return 'مؤخراً';
    if (diff.inDays < 30) {
      final days = diff.inDays;
      if (days == 1) return 'منذ يوم';
      if (days == 2) return 'منذ يومين';
      if (days <= 10) return 'منذ $days أيام';
      return 'منذ $days يوماً';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      if (months == 1) return 'منذ شهر';
      if (months == 2) return 'منذ شهرين';
      if (months <= 10) return 'منذ $months أشهر';
      return 'منذ $months شهراً';
    }

    final years = (diff.inDays / 365).floor();
    if (years == 1) return 'منذ سنة';
    if (years == 2) return 'منذ سنتين';
    return 'منذ $years سنوات';
  }

  String? _parseLastDonateText(String text, DateTime now) {
    try {
      if (text == 'مؤخراً') {
        return now.toIso8601String();
      }
      if (text == 'منذ أسبوع') {
        return now.subtract(const Duration(days: 7)).toIso8601String();
      }
      if (text == 'منذ أسبوعين') {
        return now.subtract(const Duration(days: 14)).toIso8601String();
      }
      if (text.contains('أسبوع')) {
        final weeks = int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return now.subtract(Duration(days: weeks * 7)).toIso8601String();
      }
      if (text.contains('أيام') || text.contains('يوماً') || text.contains('يوم')) {
        final days = int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return now.subtract(Duration(days: days)).toIso8601String();
      }
      if (text.contains('شهر')) {
        final months = int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return DateTime(now.year, now.month - months, now.day).toIso8601String();
      }
      if (text.contains('سنة') || text.contains('سنوات') || text.contains('سنتين')) {
        final years = int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return DateTime(now.year - years, now.month, now.day).toIso8601String();
      }
    } catch (e) {
      debugPrint('❌ Error parsing last donate text: $e');
    }
    return null;
  }

  // نداء من زر "حفظ التعديلات"
  Future<void> saveProfile(BuildContext context) async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) return;

    loading = true;
    notifyListeners();

    try {
      // تجهيز lastDonate زي ما كنت عامل
      String? lastDonateString;
      final lastDonateText = controllers['lastDonate']?.text ?? '';
      if (lastDonateText.isNotEmpty) {
        lastDonateString = _parseLastDonateText(lastDonateText, DateTime.now());
      }

      await _authService.updateProfile(
        uid: currentUser.id,
        phone: controllers['phone']?.text.isNotEmpty == true ? controllers['phone']!.text : null,
        bloodType: controllers['bloodType']?.text.isNotEmpty == true ? controllers['bloodType']!.text : null,
        governorate: controllers['governorate']?.text.isNotEmpty == true ? controllers['governorate']!.text : null,
        center: controllers['center']?.text.isNotEmpty == true ? controllers['center']!.text : null,
        village: controllers['village']?.text.isNotEmpty == true ? controllers['village']!.text : null,
        lastDonate: lastDonateString,
      );

      editMode = false;

      // بعد الحفظ رجع جيب أحدث داتا من السيرفر
      await loadProfile();

      AnimatedToast.show(
        context,
        message: 'تم حفظ التعديلات بنجاح ✅',
        type: ToastType.success,
      );
    } catch (e) {
      AnimatedToast.show(
        context,
        message: 'خطأ في الحفظ: $e',
        type: ToastType.error,
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // flip editMode
  void enableEditMode() {
    editMode = true;
    notifyListeners();
  }

  Future<void> refreshProfile(BuildContext context) async {
    // دي اللي هنناديها من الـ pull to refresh
    await loadProfile(context: context, showToast: true);
  }

  // مهم جداً: نمسح الكنترولرز لما الـ provider يتقفل
  void disposeControllers() {
    controllers.forEach((key, c) => c.dispose());
  }

  @override
  void dispose() {
    disposeControllers();
    super.dispose();
  }
}