import 'dart:async';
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

  // 🔽 تعديل: تعريف الـ Controllers والـ Subscriptions كمتغيرات في الكلاس
  final StreamController<List<RequestModel>> _requestsToMeController;
  final StreamController<List<RequestModel>> _myRequestsController;

  StreamSubscription? _requestsToMeSubscription;
  StreamSubscription? _myRequestsSubscription;

  List<RequestModel> get myRequests => _myRequests;
  List<RequestModel> get requestsToMe => _requestsToMe;

  String? get _currentUserId => _supabase.auth.currentUser?.id;

  // 🔽 تعديل: إنشاء الـ Controllers مرة واحدة في الـ Constructor
  RequestProvider()
      : _requestsToMeController = StreamController<List<RequestModel>>.broadcast(),
        _myRequestsController = StreamController<List<RequestModel>>.broadcast() {
    print('🚀 RequestProvider Initialized. Setting up auth listener...');
    // 🔽 إضافة: الاستماع لحالات تسجيل الدخول والخروج
    _supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        print('🔑 Auth change: User logged in. Initializing streams for ${session.user.id}');
        _initializeStreams(session.user.id);
      } else {
        print('🔑 Auth change: User logged out. Stopping streams.');
        _stopStreams();
      }
    });

    // 🔽 إضافة: التحقق مما إذا كان المستخدم مسجلاً دخوله بالفعل عند إنشاء الـ Provider
    final currentUserId = _currentUserId;
    if (currentUserId != null) {
      print('🚀 RequestProvider: User $currentUserId found on init. Initializing streams.');
      _initializeStreams(currentUserId);
    }
  }

  // 🔽 إضافة: دالة لبدء الاستماع للـ Streams (مرة واحدة)
  void _initializeStreams(String userId) {
    // إيقاف أي streams قديمة أولاً (احتياطي)
    _stopStreams();

    print('🔍 Starting to listen for requests TO me (uid: $userId)');
    _requestsToMeSubscription = _supabaseService.getRequestsToUser(userId).listen(
          (requests) {
        _requestsToMe = requests;
        _requestsToMeController.add(requests); // إرسال البيانات للـ StreamBuilder
      },
      onError: (error) {
        print('❌ Stream error in _requestsToMeSubscription: $error');
        _requestsToMeController.addError(error);
      },
    );

    print('🔍 Starting to listen for requests FROM me (uid: $userId)');
    _myRequestsSubscription = _supabaseService.getRequestsFromUser(userId).listen(
          (requests) {
        _myRequests = requests;
        _myRequestsController.add(requests); // إرسال البيانات للـ StreamBuilder
      },
      onError: (error) {
        print('❌ Stream error in _myRequestsSubscription: $error');
        _myRequestsController.addError(error);
      },
    );
  }

  // 🔽 إضافة: دالة لإيقاف وإلغاء الـ Subscriptions
  void _stopStreams() {
    print('🛑 Stopping all request streams...');
    _requestsToMeSubscription?.cancel();
    _myRequestsSubscription?.cancel();
    _requestsToMeSubscription = null;
    _myRequestsSubscription = null;
  }

  // 🔽 تعديل: الدالة الآن فقط تُرجع الـ stream الموجود
  Stream<List<RequestModel>> getRequestsToMeStream() {
    if (_currentUserId == null) {
      print('❌ No current user for getRequestsToMeStream');
      return Stream.value([]);
    }
    // احتياطي: لو الـ subscription مش شغال لسبب ما، شغله
    if (_requestsToMeSubscription == null) {
      print('⚠ getRequestsToMeStream: Subscription was null. Re-initializing.');
      _initializeStreams(_currentUserId!);
    }
    return _requestsToMeController.stream;
  }

  // 🔽 تعديل: الدالة الآن فقط تُرجع الـ stream الموجود
  Stream<List<RequestModel>> getMyRequestsStream() {
    if (_currentUserId == null) {
      print('❌ No current user for getMyRequestsStream');
      return Stream.value([]);
    }
    // احتياطي: لو الـ subscription مش شغال لسبب ما، شغله
    if (_myRequestsSubscription == null) {
      print('⚠ getMyRequestsStream: Subscription was null. Re-initializing.');
      _initializeStreams(_currentUserId!);
    }
    return _myRequestsController.stream;
  }

  // ... (باقي الدوال: sendRequest, updateStatus... تبقى كما هي) ...

  // في RequestProvider أضف هذه الدالة
  Future<UserData?> getUserData(String userId) async {
    try {
      return await _supabaseService.getUserById(userId);
    } catch (e) {
      print('❌ خطأ في جلب بيانات اليوزر: $e');
      return null;
    }
  }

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
      final fromUser = await _supabaseService.getUserById(fromUid);
      if (fromUser == null) throw Exception('لم يتم العثور على بيانات المرسل');
      final toUser = await _supabaseService.getUserById(toUid);
      if (toUser == null) throw Exception('لم يتم العثور على بيانات المستقبل');
      final request = RequestModel(
        id: '',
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
        updatedAt: DateTime.now(),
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

  Future<void> deleteRequest(String requestId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final existingRequestList = await _supabase
          .from('requests')
          .select('status')
          .eq('id', requestId);

      if (existingRequestList.isEmpty) {
        throw Exception('الطلب غير موجود للحذف');
      }

      await _supabaseService.deleteRequest(requestId);
      print('✅ تم حذف الطلب من قاعدة البيانات');

      // 🔽 تعديل بسيط: تأكد أن الـ Controllers موجودة قبل الإضافة إليها
      _myRequests.removeWhere((r) => r.id == requestId);
      if (!_myRequestsController.isClosed) {
        _myRequestsController.add(_myRequests);
      }

      _requestsToMe.removeWhere((r) => r.id == requestId);
      if (!_requestsToMeController.isClosed) {
        _requestsToMeController.add(_requestsToMe);
      }

      notifyListeners();
      print('✅ تم تحديث القوائم بعد الحذف');
    } catch (e) {
      errorMessage = e.toString();
      print('❌ خطأ أثناء حذف الطلب: $e');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ... (باقي الدوال: loadAllRequests, getRequestsByBloodType... تبقى كما هي) ...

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
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<List<RequestModel>> getRequestsByBloodType(String bloodType) async {
    try {
      final requests = await _supabaseService.getRequestsByBloodType(bloodType);
      return requests;
    } catch (e) {
      return [];
    }
  }

  Stream<List<RequestModel>> listenToAllRequests() {
    return _supabaseService.listenToRequests();
  }

  void refreshRequests() {
    notifyListeners();
  }

  // 🔽 تعديل: الدالة دي ممكن نخليها تعيد تشغيل الـ Streams فعلاً لو احتجت
  void forceRefreshStreams() {
    print('🔄 Forcing stream refresh...');
    final currentUserId = _currentUserId;
    if (currentUserId != null) {
      _initializeStreams(currentUserId); // إعادة تشغيل الـ Streams
    } else {
      print('⚠ Cannot force refresh, no user logged in.');
    }
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  // 🔽 تعديل: التأكد من إغلاق كل شيء عند إغلاق الـ Provider
  @override
  void dispose() {
    print('🗑 Disposing RequestProvider...');
    _stopStreams(); // 1. إيقاف الـ Subscriptions
    _requestsToMeController.close(); // 2. إغلاق الـ Controllers
    _myRequestsController.close();
    super.dispose();
  }
}