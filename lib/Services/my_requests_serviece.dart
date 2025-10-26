import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';

class MyRequestsService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ----------------------------------------
  // 1) جلب طلبات المستخدم الحالي (Incoming)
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
  // 2) جلب طلبات المستخدم الحالي (Outgoing)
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
}