import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';
import '../Services/search_service.dart'; // استيراد الـ Service الموجود

/// Provider مخصص لإدارة البحث عن المتبرعين
class SearchProvider with ChangeNotifier {
  final SearchService _searchService = SearchService(); // استخدام الـ Service الموجود

  // Search state
  String? _selectedBloodType;
  String _locationQuery = '';
  Stream<List<UserData>>? _resultsStream;
  bool _isSearching = false;
  String? _errorMessage;

  // Getters
  String? get selectedBloodType => _selectedBloodType;
  String get locationQuery => _locationQuery;
  Stream<List<UserData>>? get resultsStream => _resultsStream;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;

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

  /// مسح رسالة الخطأ
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// تعيين رسالة خطأ
  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  /// البحث عن المتبرعين
  Future<void> searchDonors() async {
    if (_selectedBloodType == null) {
      _setError('من فضلك اختر فصيلة الدم');
      return;
    }

    _isSearching = true;
    _clearError();
    notifyListeners();

    try {
      print('🔍 SearchProvider: Searching for blood type: $_selectedBloodType, location: $_locationQuery');

      // استخدام الـ SearchService الموجود
      _resultsStream = _searchService.searchDonors(
        bloodType: _selectedBloodType!,
        locationQuery: _locationQuery.isNotEmpty ? _locationQuery : null,
      );

      notifyListeners();

    } catch (e) {
      print('❌ SearchProvider: Error in searchDonors: $e');
      _setError('حدث خطأ أثناء البحث: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// البحث المتقدم مع فلاتر إضافية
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
      print('🔍 SearchProvider: Advanced search - bloodType: $_selectedBloodType, governorate: $governorate, center: $center, village: $village');

      // استخدام الـ SearchService الموجود
      _resultsStream = _searchService.advancedSearch(
        bloodType: _selectedBloodType!,
        governorate: governorate,
        center: center,
        village: village,
        locationQuery: _locationQuery.isNotEmpty ? _locationQuery : null,
      );

      notifyListeners();

    } catch (e) {
      print('❌ SearchProvider: Error in advancedSearch: $e');
      _setError('حدث خطأ أثناء البحث المتقدم: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// إعادة البحث
  Future<void> refreshSearch() async {
    if (_selectedBloodType != null) {
      await searchDonors();
    }
  }

  /// مسح النتائج
  void clearResults() {
    _resultsStream = null;
    _clearError();
    notifyListeners();
  }

  /// إعادة تعيين البحث
  void resetSearch() {
    _selectedBloodType = null;
    _locationQuery = '';
    _resultsStream = null;
    _isSearching = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// التحقق من صحة البحث
  bool get canSearch => _selectedBloodType != null;

  /// الحصول على رسالة الخطأ المناسبة
  String? get validationError {
    if (_selectedBloodType == null) {
      return 'من فضلك اختر فصيلة الدم';
    }
    return null;
  }

  /// التحقق من وجود المستخدم الحالي في النتائج
  bool isCurrentUserInResults(List<UserData> users) {
    return _searchService.isCurrentUserInResults(users);
  }
}