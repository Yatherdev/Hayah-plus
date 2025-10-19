import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';
import '../Model/user_model.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ----------------------------------------
  // 1) إنشاء طلب جديد (Add Request)
  // ----------------------------------------
  Future<void> addRequest(RequestModel request) async {
    try {
      final data = request.toMap();
      print('📦 Adding request: $data');
      await _supabase.from('requests').insert(data);
      print('✅ Request added successfully');
    } catch (e) {
      print('❌ Error adding request: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 2) تحديث حالة الطلب (Update Request Status)
  // ----------------------------------------
  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
  }) async {
    try {
      print('🔄 Updating request $requestId to status: $status');
      await _supabase
          .from('requests')
          .update({'status': status})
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
      print('🗑️ Deleting request: $requestId');
      await _supabase.from('requests').delete().eq('id', requestId);
      print('✅ Request deleted successfully');
    } catch (e) {
      print('❌ Error deleting request: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // 4) جلب كل الطلبات
  // ----------------------------------------
  Future<List<RequestModel>> getAllRequests() async {
    try {
      final response = await _supabase.from('requests').select();
      return (response as List)
          .map((e) => RequestModel.fromMap(e))
          .toList();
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
      return (response as List)
          .map((e) => RequestModel.fromMap(e))
          .toList();
    } catch (e) {
      print('❌ Error getting requests by blood type: $e');
      return [];
    }
  }

  // ----------------------------------------
  // 6) البحث عن متبرعين (Enhanced Search)
  // ----------------------------------------
  Future<List<UserData>> searchDonors({
    required String bloodType,
    String? governorate,
    String? center,
    String? village,
    String? locationQuery,
  }) async {
    try {
      print('🔍 Searching donors: bloodType=$bloodType, locationQuery=$locationQuery');
      
      var query = _supabase
          .from('users')
          .select()
          .eq('blood_type', bloodType);

      // ✅ Add location filters if provided
      if (governorate != null && governorate.isNotEmpty) {
        query = query.eq('governorate', governorate);
      }
      if (center != null && center.isNotEmpty) {
        query = query.eq('center', center);
      }
      if (village != null && village.isNotEmpty) {
        query = query.eq('village', village);
      }

      final response = await query;
      final users = (response as List)
          .map((e) => UserData.fromMap(e))
          .toList();

      // ✅ Client-side filtering for location query
      if (locationQuery != null && locationQuery.isNotEmpty) {
        final queryLower = locationQuery.toLowerCase();
        return users.where((user) {
          return user.governorate.toLowerCase().contains(queryLower) ||
              user.center.toLowerCase().contains(queryLower) ||
              user.village.toLowerCase().contains(queryLower);
        }).toList();
      }

      print('✅ Found ${users.length} donors');
      return users;
    } catch (e) {
      print('❌ Error searching donors: $e');
      return [];
    }
  }

  // ----------------------------------------
  // 7) متابعة الطلبات في الوقت الحقيقي (Realtime)
  // ----------------------------------------
  Stream<List<RequestModel>> listenToRequests() {
    return _supabase
        .from('requests')
        .stream(primaryKey: ['id'])
        .map((rows) {
          print('📡 Received ${rows.length} requests in real-time');
          return rows.map((e) {
            try {
              return RequestModel.fromMap(e);
            } catch (error) {
              print('❌ Error parsing request in stream: $error');
              return null;
            }
          }).where((r) => r != null).cast<RequestModel>().toList();
        }).handleError((error) {
          print('❌ Stream error in listenToRequests: $error');
          return <RequestModel>[];
        });
  }

  // ----------------------------------------
  // 8) جلب طلبات المستخدم الحالي (Incoming)
  // ----------------------------------------
  Stream<List<RequestModel>> getRequestsToUser(String userId) {
    return _supabase
        .from('requests')
        .stream(primaryKey: ['id'])
        .eq('to_uid', userId)
        .order('timestamp', ascending: false)
        .map((rows) {
          print('📥 Received ${rows.length} incoming requests for user $userId');
          return rows.map((e) {
            try {
              return RequestModel.fromMap(e);
            } catch (error) {
              print('❌ Error parsing incoming request: $error');
              return null;
            }
          }).where((r) => r != null).cast<RequestModel>().toList();
        }).handleError((error) {
          print('❌ Stream error in getRequestsToUser: $error');
          return <RequestModel>[];
        });
  }

  // ----------------------------------------
  // 9) جلب طلبات المستخدم الحالي (Outgoing)
  // ----------------------------------------
  Stream<List<RequestModel>> getRequestsFromUser(String userId) {
    return _supabase
        .from('requests')
        .stream(primaryKey: ['id'])
        .eq('from_uid', userId)
        .order('timestamp', ascending: false)
        .map((rows) {
          print('📤 Received ${rows.length} outgoing requests for user $userId');
          return rows.map((e) {
            try {
              return RequestModel.fromMap(e);
            } catch (error) {
              print('❌ Error parsing outgoing request: $error');
              return null;
            }
          }).where((r) => r != null).cast<RequestModel>().toList();
        }).handleError((error) {
          print('❌ Stream error in getRequestsFromUser: $error');
          return <RequestModel>[];
        });
  }

  // ----------------------------------------
  // 10) جلب بيانات مستخدم واحد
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