import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hayah/Model/user_model.dart';
import 'package:hayah/Services/auth_services.dart';
import 'package:hayah/Utils/custom_toast.dart';
import 'package:hayah/Utils/last_donate_util.dart'; // ✅ مهم

class ProfileProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final SupabaseClient _supabase = Supabase.instance.client;

  bool loading = true;
  bool editMode = false;
  UserData? userData;

  final Map<String, TextEditingController> controllers = {
    'governorate': TextEditingController(),
    'center': TextEditingController(),
    'village': TextEditingController(),
    'bloodType': TextEditingController(),
    'lastDonate': TextEditingController(),
  };

  Timer? _midnightOneShot;
  Timer? _dailyTicker;

  ProfileProvider() {
    loadProfile();
    _scheduleDailyRefreshAtMidnight();
  }

  // ========= التحديث والتكويد =========

  Future<void> loadProfile({BuildContext? context, bool showToast = false}) async {
    loading = true;
    notifyListeners();

    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser != null) {
        userData = await _authService.getCurrentUserProfile();
        _updateControllersFromUser();
        if (showToast && context != null && context.mounted) {
          AnimatedToast.show(context, message: 'تم التحديث بنجاح 🔄', type: ToastType.success);
        }
      } else {
        _clearControllers();
      }
    } catch (e) {
      _clearControllers();
      if (context != null && context.mounted) {
        AnimatedToast.show(context, message: 'حصل خطأ أثناء التحديث: $e', type: ToastType.error);
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _updateControllersFromUser() {
    if (userData == null) {
      _clearControllers();
    } else {
      controllers['governorate']?.text = userData!.governorate;
      controllers['center']?.text = userData!.center;
      controllers['village']?.text = userData!.village;
      controllers['bloodType']?.text = userData!.bloodType;

      final iso = userData!.lastDonate;
      if (iso != null && iso.isNotEmpty) {
        final dt = DateTime.tryParse(iso);
        controllers['lastDonate']?.text = dt != null
            ? LastDonateUtil.formatRelativePrecise(dt)
            : iso; // fallback لو قديم كان نص
      } else {
        controllers['lastDonate']?.clear();
      }
    }
  }

  void _clearControllers() {
    controllers.forEach((key, c) => c.clear());
  }

  Future<void> saveProfile(BuildContext context) async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) return;

    loading = true;
    notifyListeners();

    try {
      String? lastDonateIso;
      final lastDonateText = controllers['lastDonate']?.text ?? '';
      if (lastDonateText.isNotEmpty) {
        lastDonateIso = LastDonateUtil.parseRelativeTextToIso(lastDonateText);
      }

      await _authService.updateProfile(
        uid: currentUser.id,
        bloodType: controllers['bloodType']?.text.isNotEmpty == true ? controllers['bloodType']!.text : null,
        governorate: controllers['governorate']?.text.isNotEmpty == true ? controllers['governorate']!.text : null,
        center: controllers['center']?.text.isNotEmpty == true ? controllers['center']!.text : null,
        village: controllers['village']?.text.isNotEmpty == true ? controllers['village']!.text : null,
        lastDonate: lastDonateIso,
      );

      editMode = false;

      await loadProfile();

      if (context.mounted) {
        AnimatedToast.show(context, message: 'تم حفظ التعديلات بنجاح ✅', type: ToastType.success);
      }
    } catch (e) {
      if (context.mounted) {
        AnimatedToast.show(context, message: 'خطأ في الحفظ: $e', type: ToastType.error);
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void enableEditMode() {
    editMode = true;
    notifyListeners();
  }

  Future<void> refreshProfile(BuildContext context) async {
    await loadProfile(context: context, showToast: true);
  }

  // ========= تايمر يومي للتحديث التلقائي للنص النسبي =========

  void _scheduleDailyRefreshAtMidnight() {
    _midnightOneShot?.cancel();
    _dailyTicker?.cancel();
    final now = DateTime.now();
    final tomorrowMidnight = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    final initialDelay = tomorrowMidnight.difference(now) + const Duration(minutes: 1);

    _midnightOneShot = Timer(initialDelay, () {
      _refreshLastDonateText();
      _dailyTicker = Timer.periodic(
        const Duration(days: 1),
            (Timer _) {
          _refreshLastDonateText();
        },
      );
    });
  }


  void _refreshLastDonateText() {
    final iso = userData?.lastDonate;
    if (iso == null || iso.isEmpty) return;

    final dt = DateTime.tryParse(iso);
    if (dt == null) return;

    final newText = LastDonateUtil.formatRelativePrecise(dt);
    if (controllers['lastDonate']?.text != newText) {
      controllers['lastDonate']?.text = newText;
      notifyListeners();
    }
  }

  void disposeControllers() {
    controllers.forEach((key, c) => c.dispose());
  }

  /// Called when a field's value changes outside provider methods
  /// (e.g. last-donate picker) so listening widgets rebuild.
  void notifyFieldChanged() => notifyListeners();

  @override
  void dispose() {
    _midnightOneShot?.cancel();
    _dailyTicker?.cancel();
    disposeControllers();
    super.dispose();
  }
}