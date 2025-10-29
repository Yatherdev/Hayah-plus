import 'package:supabase_flutter/supabase_flutter.dart';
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

      print('📦 Adding request: $safeData');
      await _supabase.from('requests').insert(safeData);
      print('✅ Request added successfully');
    } catch (e) {
      print('❌ Error adding request: $e');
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
      print('🔄 Updating request $requestId to status: $status');

      await _supabase
          .from('requests')
          .update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      })
          .eq('id', requestId);

      print('✅ Request status updated successfully');
    } catch (e) {
      print('❌ Error updating request status: $e');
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
        print('⚠ لم يتم العثور على الطلب لحذفه');
      } else {
        print('✅ تم حذف الطلب بنجاح من قاعدة البيانات');
      }
    } catch (e) {
      print('❌ خطأ أثناء حذف الطلب: $e');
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
      print('❌ Error getting all requests: $e');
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
      print('❌ Error getting requests by blood type: $e');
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
      print('📡 Received ${rows.length} requests in real-time');
      return rows
          .map((e) {
        try {
          return RequestModel.fromMap(e);
        } catch (error) {
          print('❌ Error parsing request in stream: $error');
          return null;
        }
      })
          .where((r) => r != null)
          .cast<RequestModel>()
          .toList();
    })
        .handleError((error) {
      print('❌ Stream error in listenToRequests: $error');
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
          .single();
      return UserData.fromMap(response);
    } catch (e) {
      print('❌ Error getting user by ID: $e');
      return null;
    }
  }
}