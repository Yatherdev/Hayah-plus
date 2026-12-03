import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Utils/app_logger.dart';
import '../Model/requests_model.dart';
import '../Model/user_model.dart';
import '../Services/supabase_services.dart';

class RequestProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final SupabaseClient _supabase = Supabase.instance.client;

  // ---------------------------------
  // State
  // ---------------------------------
  List<RequestModel> _myRequests = [];
  List<RequestModel> _requestsToMe = [];
  bool isLoading = false;
  String? errorMessage;

  List<RequestModel> get myRequests => _myRequests;
  List<RequestModel> get requestsToMe => _requestsToMe;

  String? get _currentUserId => _supabase.auth.currentUser?.id;

  // ---------------------------------
  // Stream controllers (broadcast so multiple listeners in UI can subscribe)
  // ---------------------------------
  final StreamController<List<RequestModel>> _requestsToMeController =
  StreamController<List<RequestModel>>.broadcast();

  final StreamController<List<RequestModel>> _myRequestsController =
  StreamController<List<RequestModel>>.broadcast();

  // ---------------------------------
  // Subscriptions to Supabase realtime for requests
  // ---------------------------------
  StreamSubscription<List<RequestModel>>? _requestsToMeSubscription;
  StreamSubscription<List<RequestModel>>? _myRequestsSubscription;

  // ---------------------------------
  // Auth state subscription
  // ---------------------------------
  StreamSubscription<AuthState>? _authSubscription;
  Stream<List<RequestModel>>? _incomingView;
  Stream<List<RequestModel>>? _outgoingView;

  // Track which userId we last initialized for
  String? _activeUserId;

  RequestProvider() {
    AppLogger.d('🚀 RequestProvider Initialized. Setting up auth listener...');

    // Listen to auth state changes ONCE
    _authSubscription = _supabase.auth.onAuthStateChange.listen((authState) {
      final session = authState.session;
      if (session != null) {
        final uid = session.user.id;
        AppLogger.d('🔑 Auth change: User logged in. Initializing streams for $uid');
        _initializeStreams(uid);
      } else {
        AppLogger.d('🔑 Auth change: User logged out. Stopping streams.');
        _stopStreams();
        _activeUserId = null;
        _myRequests = [];
        _requestsToMe = [];
        // دفع قوائم فاضية للستريمز علشان الواجهه تتحدث
        if (!_myRequestsController.isClosed) {
          _myRequestsController.add(_myRequests);
        }
        if (!_requestsToMeController.isClosed) {
          _requestsToMeController.add(_requestsToMe);
        }
        notifyListeners();
      }
    });

    // Handle already logged-in user at provider init
    final existingUserId = _currentUserId;
    if (existingUserId != null) {
      AppLogger.d(
          '🚀 RequestProvider: User $existingUserId found on init. Initializing streams.');
      _initializeStreams(existingUserId);
    }
  }

  // ---------------------------------
  // Initialize realtime streams for a given user
  // ---------------------------------
  void _initializeStreams(String userId) {
    // لو احنا بالفعل شغالين على نفس الـ userId ولا فيش Streams موقوفة، متعملش إعادة تهيئة
    final sameUser = (_activeUserId == userId);
    final alreadyActive = _requestsToMeSubscription != null || _myRequestsSubscription != null;

    if (sameUser && alreadyActive) {
      AppLogger.d('ℹ Streams already active for $userId, skipping re-init.');
      return;
    }

    // لو user تغيّر أو الـ streams كانت متوقفة -> نعيد تهيئة
    _stopStreams();
    _activeUserId = userId;

    _refreshRequestSnapshots(userId);

    AppLogger.d('🔍 Starting to listen for requests TO me (uid: $userId)');
    _requestsToMeSubscription = _supabaseService
        .getRequestsToUser(userId)
        .listen((requests) {
      _publishToMe(requests);
    }, onError: (error) {
      AppLogger.e('❌ Stream error in _requestsToMeSubscription: $error');
    });

    AppLogger.d('🔍 Starting to listen for requests FROM me (uid: $userId)');
    _myRequestsSubscription = _supabaseService
        .getRequestsFromUser(userId)
        .listen((requests) {
      _publishFromMe(requests);
    }, onError: (error) {
      AppLogger.e('❌ Stream error in _myRequestsSubscription: $error');
    });
  }

  Future<void> _refreshRequestSnapshots(String userId) async {
    try {
      final incoming = await _fetchRequests(column: 'to_uid', userId: userId);
      final outgoing = await _fetchRequests(column: 'from_uid', userId: userId);
      if (_activeUserId != userId) return;
      _publishToMe(incoming);
      _publishFromMe(outgoing);
    } catch (e) {
      AppLogger.e('❌ Error loading requests snapshot: $e');
      if (_activeUserId != userId) return;
      _publishToMe(_requestsToMe);
      _publishFromMe(_myRequests);
    }
  }

  Future<List<RequestModel>> _fetchRequests({
    required String column,
    required String userId,
  }) async {
    final response = await _supabase
        .from('requests')
        .select()
        .eq(column, userId)
        .order('timestamp', ascending: false);
    final requests = <RequestModel>[];
    for (final row in response as List) {
      try {
        requests.add(RequestModel.fromMap(Map<String, dynamic>.from(row as Map)));
      } catch (e) {
        AppLogger.e('❌ Skip unreadable request: $e');
      }
    }
    return requests;
  }

  void _publishToMe(List<RequestModel> requests) {
    _requestsToMe = requests;
    if (!_requestsToMeController.isClosed) {
      _requestsToMeController.add(List<RequestModel>.from(requests));
    }
    notifyListeners();
  }

  void _publishFromMe(List<RequestModel> requests) {
    _myRequests = requests;
    if (!_myRequestsController.isClosed) {
      _myRequestsController.add(List<RequestModel>.from(requests));
    }
    notifyListeners();
  }

  Stream<List<RequestModel>> _seededStream(
    StreamController<List<RequestModel>> controller,
    List<RequestModel> seed,
  ) async* {
    yield List<RequestModel>.from(seed);
    yield* controller.stream;
  }

  // ---------------------------------
  // Stop / cancel realtime streams (but DON'T close controllers here)
  // ---------------------------------
  void _stopStreams() {
    AppLogger.d('🛑 Stopping all request streams...');

    _requestsToMeSubscription?.cancel();
    _myRequestsSubscription?.cancel();

    _requestsToMeSubscription = null;
    _myRequestsSubscription = null;
  }

  // ---------------------------------
  // Streams exposed to UI
  // ---------------------------------
  Stream<List<RequestModel>> getRequestsToMeStream() {
    final uid = _currentUserId;
    if (uid == null) {
      AppLogger.e('❌ No current user for getRequestsToMeStream');
      return Stream.value(<RequestModel>[]);
    }

    // safety net: لو لسبب ما مفيش subscription شغال رجّع نشّطه
    if (_requestsToMeSubscription == null) {
      AppLogger.d(
          '⚠ getRequestsToMeStream: Subscription was null. Re-initializing.');
      _initializeStreams(uid);
    }

    return _incomingView ??= _seededStream(_requestsToMeController, _requestsToMe);
  }

  Stream<List<RequestModel>> getMyRequestsStream() {
    final uid = _currentUserId;
    if (uid == null) {
      AppLogger.e('❌ No current user for getMyRequestsStream');
      return Stream.value(<RequestModel>[]);
    }

    if (_myRequestsSubscription == null) {
      AppLogger.d(
          '⚠ getMyRequestsStream: Subscription was null. Re-initializing.');
      _initializeStreams(uid);
    }

    return _outgoingView ??= _seededStream(_myRequestsController, _myRequests);
  }

  // ---------------------------------
  // Helpers for UI / business logic
  // ---------------------------------

  Future<UserData?> getUserData(String userId) async {
    try {
      return await _supabaseService.getUserById(userId);
    } catch (e) {
      AppLogger.e('❌ خطأ في جلب بيانات اليوزر: $e');
      return null;
    }
  }

  Future<void> sendRequest({
    required String toUid,
    required String bloodType,
    String? message,
    String? patientName,
    String? hospitalName,
    int bagsCount = 1,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final fromUid = _currentUserId;
      if (fromUid == null) {
        throw Exception('يجب تسجيل الدخول لإرسال الطلب');
      }

      AppLogger.d('📤 Sending request from $fromUid to $toUid');

      final fromUser = await _supabaseService.getUserById(fromUid);
      if (fromUser == null) {
        throw Exception('لم يتم العثور على بيانات المرسل');
      }

      final toUser = await _supabaseService.getUserById(toUid);
      if (toUser == null) {
        throw Exception('لم يتم العثور على بيانات المستقبل');
      }

      final request = RequestModel(
        id: '',
        fromUid: fromUid,
        toUid: toUid,
        bloodType: bloodType,
        message: message ?? 'طلب تبرع بفصيلة دم $bloodType',
        status: 'pending',
        timestamp: DateTime.now(),
        updatedAt: DateTime.now(),
        fromName: '${fromUser.firstName} ${fromUser.secondName}',
        fromGovernorate: fromUser.governorate,
        fromCenter: fromUser.center,
        fromVillage: fromUser.village,
        toName: '${toUser.firstName} ${toUser.secondName}',
        toGovernorate: toUser.governorate,
        toCenter: toUser.center,
        toVillage: toUser.village,
        patientName: patientName,
        hospitalName: hospitalName,
        bagsCount: bagsCount,
        remainingBags: bagsCount,
      );

      await _supabaseService.addRequest(request);
      AppLogger.d('✅ تم إرسال الطلب بنجاح');
    } catch (e) {
      AppLogger.e('❌ خطأ في إرسال الطلب: $e');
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
      if (currentUserId == null) {
        throw Exception('يجب تسجيل الدخول لتحديث الحالة');
      }

      AppLogger.d('🔄 Updating request $requestId to status: $status');
      AppLogger.d('📝 From UID: $fromUid, Blood Type: $bloodType');

      await _supabaseService.updateRequestStatus(
        requestId: requestId,
        status: status,
      );

      AppLogger.d('✅ تم تحديث حالة الطلب إلى: $status');
    } catch (e) {
      AppLogger.e('❌ خطأ في تحديث الحالة: $e');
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
      AppLogger.d('✅ تم حذف الطلب من قاعدة البيانات');

      // Sync local cached lists + push to controllers so UI updates instantly
      _myRequests.removeWhere((r) => r.id == requestId);
      if (!_myRequestsController.isClosed) {
        _myRequestsController.add(_myRequests);
      }

      _requestsToMe.removeWhere((r) => r.id == requestId);
      if (!_requestsToMeController.isClosed) {
        _requestsToMeController.add(_requestsToMe);
      }

      notifyListeners();
      AppLogger.d('✅ تم تحديث القوائم بعد الحذف');
    } catch (e) {
      errorMessage = e.toString();
      AppLogger.e('❌ خطأ أثناء حذف الطلب: $e');
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllRequests() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final all = await _supabaseService.getAllRequests();
      final uid = _currentUserId;

      if (uid != null) {
        _myRequests = all.where((req) => req.fromUid == uid).toList();
        _requestsToMe = all.where((req) => req.toUid == uid).toList();

        // push to stream controllers to keep UI in sync
        if (!_myRequestsController.isClosed) {
          _myRequestsController.add(_myRequests);
        }
        if (!_requestsToMeController.isClosed) {
          _requestsToMeController.add(_requestsToMe);
        }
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
      return await _supabaseService.getRequestsByBloodType(bloodType);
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

  // إعادة تشغيل الـ Streams يدويًا لو احتجت
  void forceRefreshStreams() {
    AppLogger.d('🔄 Forcing stream refresh...');
    final uid = _currentUserId;
    if (uid != null) {
      _initializeStreams(uid);
    } else {
      AppLogger.d('⚠ Cannot force refresh, no user logged in.');
    }
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    AppLogger.d('🗑 Disposing RequestProvider...');

    // أوقف الـ Supabase streams
    _stopStreams();

    // فك الاشتراك من auth
    _authSubscription?.cancel();
    _authSubscription = null;

    // اقفل الكنترولات
    _requestsToMeController.close();
    _myRequestsController.close();

    super.dispose();
  }
}