import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';
import '../Utils/app_logger.dart';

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
      AppLogger.d('Received ${rows.length} incoming requests');
      return rows.map((e) {
        try {
          return RequestModel.fromMap(e);
        } catch (error) {
          AppLogger.e('Error parsing incoming request: $error');
          return null;
        }
      }).where((r) => r != null).cast<RequestModel>().toList();
    }).handleError((error) {
      AppLogger.e('Stream error in getRequestsToUser: $error');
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
      AppLogger.d('Received ${rows.length} outgoing requests');
      return rows.map((e) {
        try {
          return RequestModel.fromMap(e);
        } catch (error) {
          AppLogger.e('Error parsing outgoing request: $error');
          return null;
        }
      }).where((r) => r != null).cast<RequestModel>().toList();
    }).handleError((error) {
      AppLogger.e('Stream error in getRequestsFromUser: $error');
      return <RequestModel>[];
    });
  }
}