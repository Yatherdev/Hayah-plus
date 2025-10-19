import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';
import '../Model/user_model.dart';
import '../Services/supabase_services.dart';

class RequestProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final SupabaseClient _supabase = Supabase.instance.client;

  List<RequestModel> _myRequests = [];
  List<RequestModel> _requestsToMe = [];
  bool isLoading = false;
  String? errorMessage;

  List<RequestModel> get myRequests => _myRequests;
  List<RequestModel> get requestsToMe => _requestsToMe;

  // ✅ دالة مساعدة للحصول على ID المستخدم الحالي
  String? get _currentUserId => _supabase.auth.currentUser?.id;

  // ✅ Get requests sent TO me (incoming requests)
  Stream<List<RequestModel>> getRequestsToMeStream() {
    final currentUserId = _currentUserId;
    if (currentUserId == null) {
      print('❌ No current user for getRequestsToMeStream');
      return Stream.value([]);
    }

    print('🔍 Getting requests TO me (uid: $currentUserId)');
    return _supabaseService.getRequestsToUser(currentUserId);
  }

  // ✅ Get requests sent BY me (outgoing requests)
  Stream<List<RequestModel>> getMyRequestsStream() {
    final currentUserId = _currentUserId;
    if (currentUserId == null) {
      print('❌ No current user for getMyRequestsStream');
      return Stream.value([]);
    }

    print('🔍 Getting requests FROM me (uid: $currentUserId)');
    return _supabaseService.getRequestsFromUser(currentUserId);
  }

  // ✅ Send request with complete user data
  Future<void> sendRequest({
    required String toUid,
    required String bloodType,
    String? message,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final fromUid = _currentUserId;
      if (fromUid == null) throw Exception('يجب تسجيل الدخول لإرسال الطلب');

      print('📤 Sending request from $fromUid to $toUid');

      // ✅ Get sender's data
      final fromUser = await _supabaseService.getUserById(fromUid);
      if (fromUser == null) throw Exception('لم يتم العثور على بيانات المرسل');

      // ✅ Get receiver's data
      final toUser = await _supabaseService.getUserById(toUid);
      if (toUser == null) throw Exception('لم يتم العثور على بيانات المستقبل');

      // ✅ Create request model باستخدام الموديل الموجود
      final request = RequestModel(
        id: '', // سيتم توليده تلقائياً من Supabase
        fromUid: fromUid,
        toUid: toUid,
        bloodType: bloodType,
        message: message ?? 'طلب تبرع بفصيلة دم $bloodType',
        status: 'pending',
        timestamp: DateTime.now(),
        fromName: '${fromUser.firstName} ${fromUser.secondName}',
        fromPhone: fromUser.phone,
        fromGovernorate: fromUser.governorate,
        fromCenter: fromUser.center,
        fromVillage: fromUser.village,
        toName: '${toUser.firstName} ${toUser.secondName}',
        toPhone: toUser.phone,
        toGovernorate: toUser.governorate,
        toCenter: toUser.center,
        toVillage: toUser.village,
      );

      await _supabaseService.addRequest(request);
      print('✅ تم إرسال الطلب بنجاح');

    } catch (e) {
      print('❌ خطأ في إرسال الطلب: $e');
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Update request status - نفس الحقول تماماً
  Future<void> updateStatus({
    required String requestId,
    required String status,
    required String fromUid,
    required String bloodType,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final currentUserId = _currentUserId;
      if (currentUserId == null) throw Exception('يجب تسجيل الدخول لتحديث الحالة');

      print('🔄 Updating request $requestId to status: $status');
      print('📝 From UID: $fromUid, Blood Type: $bloodType');

      // استخدام الـ Service الموجود
      await _supabaseService.updateRequestStatus(
        requestId: requestId,
        status: status,
      );

      print('✅ تم تحديث حالة الطلب إلى: $status');

    } catch (e) {
      print('❌ خطأ في تحديث الحالة: $e');
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Delete request
  Future<void> deleteRequest(String requestId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _supabaseService.deleteRequest(requestId);
      print('✅ تم حذف الطلب بنجاح: $requestId');
    } catch (e) {
      print('❌ خطأ في حذف الطلب: $e');
      errorMessage = e.toString();
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Get all requests
  Future<void> loadAllRequests() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final requests = await _supabaseService.getAllRequests();
      final currentUserId = _currentUserId;

      if (currentUserId != null) {
        _myRequests = requests.where((req) => req.fromUid == currentUserId).toList();
        _requestsToMe = requests.where((req) => req.toUid == currentUserId).toList();
      }

      print('📊 Loaded ${_myRequests.length} my requests, ${_requestsToMe.length} requests to me');
    } catch (e) {
      print('❌ خطأ في جلب الطلبات: $e');
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ✅ Get requests by blood type
  Future<List<RequestModel>> getRequestsByBloodType(String bloodType) async {
    try {
      final requests = await _supabaseService.getRequestsByBloodType(bloodType);
      print('🔍 Found ${requests.length} requests for blood type: $bloodType');
      return requests;
    } catch (e) {
      print('❌ خطأ في جلب الطلبات حسب فصيلة الدم: $e');
      return [];
    }
  }

  // ✅ Search donors
  Future<List<UserData>> searchDonors({
    required String bloodType,
    String? governorate,
    String? center,
    String? village,
    String? locationQuery,
  }) async {
    try {
      final donors = await _supabaseService.searchDonors(
        bloodType: bloodType,
        governorate: governorate,
        center: center,
        village: village,
        locationQuery: locationQuery,
      );

      // استبعاد المستخدم الحالي من النتائج
      final currentUserId = _currentUserId;
      final filteredDonors = donors.where((donor) => donor.id != currentUserId).toList();

      print('🔍 Found ${filteredDonors.length} donors (excluding current user)');
      return filteredDonors;
    } catch (e) {
      print('❌ خطأ في البحث عن متبرعين: $e');
      return [];
    }
  }

  // ✅ Listen to all requests in real-time
  Stream<List<RequestModel>> listenToAllRequests() {
    return _supabaseService.listenToRequests();
  }

  // ✅ دالة مساعدة لتحديث الـ UI
  void refreshRequests() {
    notifyListeners();
  }

  // ✅ دالة لمسح الأخطاء
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
}