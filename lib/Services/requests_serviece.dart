import 'package:supabase_flutter/supabase_flutter.dart';
import '../Utils/app_logger.dart';
import '../Model/requests_model.dart';
import '../Model/user_model.dart';

class RequestsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ----------------------------------------
  // 1) إنشاء طلب جديد (Add Request)
  //    ✅ نضمن وجود updated_at مع timestamp
  // ----------------------------------------
  Future<void> addRequest(RequestModel request) async {
    try {
      final data = request.toMap();

      // لو حد نسي يمرر updated_at من برة، نضيفه هنا احتياطي
      final safeData = {
        ...data,
        'updated_at': (data['updated_at'] ??
            DateTime.now().toIso8601String())
            .toString(),
      };

      AppLogger.d('📦 Adding request: $safeData');
      await _supabase.from('requests').insert(safeData);
      AppLogger.d('✅ Request added successfully');
    } catch (e) {
      AppLogger.e('❌ Error adding request: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 2) تحديث حالة الطلب (Update Request Status)
  //    ✅ لازم نحدّث updated_at علشان واجهة الطلبات تعرض آخر تعديل
  // ----------------------------------------
  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
  }) async {
    try {
      AppLogger.d('🔄 Updating request $requestId to status: $status');

      // القبول/الرفض مسموح بس من حالة pending — منع قلب حالة طلب منتهي
      final updated = await _supabase
          .from('requests')
          .update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      })
          .eq('id', requestId)
          .eq('status', 'pending')
          .select('id');

      if ((updated as List).isEmpty) {
        throw Exception('لا يمكن تحديث حالة طلب لم يعد في انتظار الرد');
      }

      AppLogger.d('✅ Request status updated successfully');
    } catch (e) {
      AppLogger.e('❌ Error updating request status: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 3) حذف طلب (Delete Request)
  // ----------------------------------------
  Future<void> deleteRequest(String requestId) async {
    try {
      final response = await _supabase
          .from('requests')
          .delete()
          .eq('id', requestId);

      if (response == null) {
        AppLogger.d('⚠ لم يتم العثور على الطلب لحذفه');
      } else {
        AppLogger.d('✅ تم حذف الطلب بنجاح من قاعدة البيانات');
      }
    } catch (e) {
      AppLogger.e('❌ خطأ أثناء حذف الطلب: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 4) جلب كل الطلبات
  // ----------------------------------------
  Future<List<RequestModel>> getAllRequests() async {
    try {
      final response = await _supabase.from('requests').select();
      return (response as List).map((e) => RequestModel.fromMap(e)).toList();
    } catch (e) {
      AppLogger.e('❌ Error getting all requests: $e');
      return [];
    }
  }

  // ----------------------------------------
  // 5) جلب الطلبات حسب فصيلة الدم
  // ----------------------------------------
  Future<List<RequestModel>> getRequestsByBloodType(String bloodType) async {
    try {
      final response = await _supabase
          .from('requests')
          .select()
          .eq('blood_type', bloodType);
      return (response as List).map((e) => RequestModel.fromMap(e)).toList();
    } catch (e) {
      AppLogger.e('❌ Error getting requests by blood type: $e');
      return [];
    }
  }

  // ----------------------------------------
  // 7) متابعة الطلبات في الوقت الحقيقي (Realtime)
  //    ✅ ما بنغيّرش الاسم/السلوك، بس ده حيقرأ updated_at
  // ----------------------------------------
  Stream<List<RequestModel>> listenToRequests() {
    return _supabase
        .from('requests')
        .stream(primaryKey: ['id'])
        .map((rows) {
      AppLogger.d('Received ${rows.length} requests in real-time');
      return rows
          .map((e) {
        try {
          return RequestModel.fromMap(e);
        } catch (error) {
          AppLogger.e('Error parsing request in stream: $error');
          return null;
        }
      })
          .where((r) => r != null)
          .cast<RequestModel>()
          .toList();
    })
        .handleError((error) {
      AppLogger.e('Stream error in listenToRequests: $error');
      return <RequestModel>[];
    });
  }

  // ----------------------------------------
  // 8) جلب بيانات مستخدم واحد
  //    (مهمة لعرض lastDonate وغيره على الكروت)
  // ----------------------------------------
  Future<UserData?> getUserById(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      
      if (response == null) {
        return null;
      }
      return UserData.fromMap(response);
    } catch (e) {
      AppLogger.e('❌ Error getting user by ID: $e');
      return null;
    }
  }
}