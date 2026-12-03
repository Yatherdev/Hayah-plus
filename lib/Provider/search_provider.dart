import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../Model/user_model.dart';
import '../Services/search_service.dart';
import '../Services/communication_service.dart';
import '../Utils/custom_toast.dart';

class SearchProvider with ChangeNotifier {
  final SearchService _searchService = SearchService();
  final CommunicationService _communicationService = CommunicationService();

  // الحالة الحالية للبحث
  String? _selectedBloodType;
  String _locationQuery = '';
  Stream<List<UserData>>? _resultsStream;
  bool _isSearching = false;
  String? _errorMessage;

  // بيانات طلب البحث
  String? _patientName;
  String? _hospitalName;
  int? _bagsCount;
  String? _currentRequestId; // ID الطلب الحالي (للتحقق من حالة المتبرعين)
  String? _needId; // معرّف الاحتياج — يجمّع كل طلبات نفس عملية البحث

  // Getters
  String? get selectedBloodType => _selectedBloodType;
  String get locationQuery => _locationQuery;
  Stream<List<UserData>>? get resultsStream => _resultsStream;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  String? get patientName => _patientName;
  String? get hospitalName => _hospitalName;
  int? get bagsCount => _bagsCount;
  String? get currentRequestId => _currentRequestId;
  String? get needId => _needId;

  // Blood types constants
  static const List<String> bloodTypes = [
    "-A", "+A", "-B", "+B", "-AB", "+AB", "-O", "+O"
  ];

  /// تعيين فصيلة الدم المختارة
  void setBloodType(String? bloodType) {
    if (_selectedBloodType != bloodType) {
      _selectedBloodType = bloodType;
      _clearError();
      notifyListeners();
    }
  }

  /// تعيين استعلام الموقع
  void setLocationQuery(String query) {
    if (_locationQuery != query) {
      _locationQuery = query.trim();
      _clearError();
      notifyListeners();
    }
  }

  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// التحقق من صلاحية البحث
  bool get canSearch => _selectedBloodType != null;

  String? get validationError {
    if (_selectedBloodType == null) {
      return 'من فضلك اختر فصيلة الدم';
    }
    return null;
  }

  /// الدالة الأصلية اللي بتجهز الـ Stream من السيرفر
  Future<void> searchDonors() async {
    if (_selectedBloodType == null) {
      _setError('من فضلك اختر فصيلة الدم');
      return;
    }

    _isSearching = true;
    _clearError();
    notifyListeners();

    try {
      _resultsStream = _searchService.searchDonors(
        bloodType: _selectedBloodType!,
        locationQuery: _locationQuery.isNotEmpty ? _locationQuery : null,
      );
      notifyListeners();
    } catch (e) {
      _setError('حدث خطأ أثناء البحث: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// لإعادة البحث (موجودة عندك أصلاً)
  Future<void> refreshSearch() async {
    if (_selectedBloodType != null) {
      await searchDonors();
    }
  }

  /// البحث المتقدم لو بتستخدمه في حتة تانية
  Future<void> advancedSearch({
    String? governorate,
    String? center,
    String? village,
  }) async {
    if (_selectedBloodType == null) {
      _setError('من فضلك اختر فصيلة الدم');
      return;
    }

    _isSearching = true;
    _clearError();
    notifyListeners();

    try {
      _resultsStream = _searchService.advancedSearch(
        bloodType: _selectedBloodType!,
        governorate: governorate,
        center: center,
        village: village,
        locationQuery: _locationQuery.isNotEmpty ? _locationQuery : null,
      );
      notifyListeners();
    } catch (e) {
      _setError('حدث خطأ أثناء البحث المتقدم: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// هل المستخدم الحالي موجود في النتائج
  bool isCurrentUserInResults(List<UserData> users) {
    return _searchService.isCurrentUserInResults(users);
  }

  // -------------------------------------------------
  // 👇 الإضافات الجديدة عشان تبقى زي ProfileProvider 👇
  // -------------------------------------------------

  /// 1) دالة موحدة عشان زر "عرض سجل المتبرعين"
  /// - تتحقق من اختيار الفصيلة
  /// - تعمل البحث الحقيقي
  /// - تعلن للمستخدم بـ Toast (تحذير/نجاح/خطأ)
  /// - ترجع true لو جاهز نروح SearchResultsPage
  Future<bool> runSearch(BuildContext context) async {
    // validation
    if (validationError != null) {
      AnimatedToast.show(
        context,
        message: validationError!,
        type: ToastType.warning,
      );
      return false;
    }

    try {
      await searchDonors();

      if (!context.mounted) return false;
      AnimatedToast.show(
        context,
        message: 'جاري عرض المتبرعين المتاحين ✅',
        type: ToastType.success,
      );

      return true;
    } catch (e) {
      if (!context.mounted) return false;
      AnimatedToast.show(
        context,
        message: 'حدث خطأ أثناء البحث: $e',
        type: ToastType.error,
      );
      return false;
    }
  }

  /// 2) دالة الريفريش اللي تستعملها صفحة النتائج (سحب لتحت أو زر الريفريش)
  Future<void> doRefresh(BuildContext context) async {
    try {
      await refreshSearch();
      if (!context.mounted) return;
      AnimatedToast.show(
        context,
        message: 'تم تحديث النتائج بنجاح 🔄',
        type: ToastType.success,
      );
    } catch (e) {
      if (!context.mounted) return;
      AnimatedToast.show(
        context,
        message: 'تعذر تحديث النتائج، حاول مرة أخرى',
        type: ToastType.error,
      );
    }
  }

  /// إرسال طلب تبرع + Toasts للحالات
  Future<void> requestDonation(UserData donor, BuildContext context) async {
    if (!_communicationService.isLoggedIn()) {
      AnimatedToast.show(
        context,
        message: 'يرجى تسجيل الدخول أولاً',
        type: ToastType.warning,
      );
      return;
    }

    final error = await _communicationService.sendDonationRequest(
      toUid: donor.id,
      bloodType: donor.bloodType,
      message:
      '${donor.firstName} ${donor.secondName}، تم إرسال طلب تبرع بفصيلة دم ${donor.bloodType}',
      patientName: _patientName,
      hospitalName: _hospitalName,
      bagsCount: _bagsCount ?? 1,
      needId: _needId,
    );

    if (!context.mounted) return;

    AnimatedToast.show(
      context,
      message: error ?? '✅ تم إرسال طلب التبرع بنجاح',
      type: error == null ? ToastType.success : ToastType.error,
    );
  }

  /// تعيين بيانات طلب البحث
  void setSearchRequestData({
    required String patientName,
    required String hospitalName,
    required int bagsCount,
    String? requestId,
  }) {
    _patientName = patientName;
    _hospitalName = hospitalName;
    _bagsCount = bagsCount;
    _currentRequestId = requestId;
    // لو جايين من طلب موجود (عرض المتبرعين من طلباتي) بنستخدمه كـ need id
    // عشان الطلبات الجديدة تنضم لنفس مجموعة "المتبقي". غير كده بنولّد id جديد.
    _needId = requestId ?? _generateNeedId();
    notifyListeners();
  }

  String _generateNeedId() {
    final rand = Random();
    final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = rand.nextInt(0xFFFFFFFF).toRadixString(36);
    return 'need-$time-$salt';
  }

  /// 5) Reset لو حبيت تستخدمها تمسح البحث كله (نفس اللي عندك برضه)
  void resetSearch() {
    _selectedBloodType = null;
    _locationQuery = '';
    _resultsStream = null;
    _isSearching = false;
    _errorMessage = null;
    _patientName = null;
    _hospitalName = null;
    _bagsCount = null;
    _currentRequestId = null;
    _needId = null;
    notifyListeners();
  }

  /// مسح النتائج يدويًا لو لزم
  void clearResults() {
    _resultsStream = null;
    _clearError();
    notifyListeners();
  }
}