import 'package:hayah/Services/requests_serviece.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';
import '../Model/user_model.dart';
import 'my_requests_serviece.dart';


class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ✅ خدمات الطلبات العامة
  final RequestsService _requestsService = RequestsService();

  // ✅ خدمات الطلبات الخاصة بالمستخدم
  final MyRequestsService _myRequestsService = MyRequestsService();

  // ----------------------------------------
  // 1) إنشاء طلب جديد
  // ----------------------------------------
  Future<void> addRequest(RequestModel request) =>
      _requestsService.addRequest(request);

  // ----------------------------------------
  // 2) تحديث حالة الطلب
  // ----------------------------------------
  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
  }) =>
      _requestsService.updateRequestStatus(
        requestId: requestId,
        status: status,
      );

  // ----------------------------------------
  // 3) حذف طلب
  // ----------------------------------------
  Future<void> deleteRequest(String requestId) =>
      _requestsService.deleteRequest(requestId);

  // ----------------------------------------
  // 4) جلب كل الطلبات
  // ----------------------------------------
  Future<List<RequestModel>> getAllRequests() =>
      _requestsService.getAllRequests();

  // ----------------------------------------
  // 5) جلب الطلبات حسب فصيلة الدم
  // ----------------------------------------
  Future<List<RequestModel>> getRequestsByBloodType(String bloodType) =>
      _requestsService.getRequestsByBloodType(bloodType);


  // ----------------------------------------
  // 7) متابعة الطلبات في الوقت الحقيقي
  // ----------------------------------------
  Stream<List<RequestModel>> listenToRequests() =>
      _requestsService.listenToRequests();

  // ----------------------------------------
  // 8) جلب طلبات المستخدم الحالي (Incoming)
  // ----------------------------------------
  Stream<List<RequestModel>> getRequestsToUser(String userId) =>
      _myRequestsService.getRequestsToUser(userId);

  // ----------------------------------------
  // 9) جلب طلبات المستخدم الحالي (Outgoing)
  // ----------------------------------------
  Stream<List<RequestModel>> getRequestsFromUser(String userId) =>
      _myRequestsService.getRequestsFromUser(userId);

  // ----------------------------------------
  // 10) جلب بيانات مستخدم واحد
  // ----------------------------------------
  Future<UserData?> getUserById(String userId) =>
      _requestsService.getUserById(userId);
}