import 'dart:convert';
import 'package:flutter/services.dart';
import '../Utils/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';

class AppProvider with ChangeNotifier {
  final supabase = Supabase.instance.client;

  // Navigation
  int _currentIndex = 2;
  int get currentIndex => _currentIndex;
  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Governorates data
  Map<String, dynamic>? govJson;
  List<String> governorates = [];
  List<String> centers = [];
  List<String> villages = [];

  // Search filters
  String? selectedBloodType;
  String? selectedGovernorate;
  String? selectedCenter;
  String? selectedVillage;

  // Results stream
  Stream<List<UserData>>? resultsStream;

  // Load governorates from assets
  Future<void> loadGovernoratesFromAsset() async {
    try {
      final rawJson = await rootBundle.loadString('assets/data/governorates.json');
      govJson = json.decode(rawJson) as Map<String, dynamic>;
      governorates =
          (govJson!['المحافظات'] as List).map((e) => e['المحافظة'] as String).toList();
      notifyListeners();
    } catch (e) {
      govJson = null;
    }
  }

  void onGovernorateSelected(String? gov) {
    selectedGovernorate = gov;
    selectedCenter = null;
    selectedVillage = null;
    centers = [];
    villages = [];
    if (govJson != null && gov != null) {
      final govList = govJson!['المحافظات'] as List;
      final govItem = govList.firstWhere(
            (e) => e['المحافظة'] == gov,
        orElse: () => <String, dynamic>{},
      );
      if (govItem.isNotEmpty) {
        centers = (govItem['المراكز'] as List)
            .map((c) => c['name'] as String)
            .toList();
      }
    }
    notifyListeners();
  }

  void onCenterSelected(String? cen) {
    selectedCenter = cen;
    selectedVillage = null;
    villages = [];
    if (govJson != null && selectedGovernorate != null && cen != null) {
      final govList = govJson!['المحافظات'] as List;
      final govItem = govList.firstWhere(
            (e) => e['المحافظة'] == selectedGovernorate,
        orElse: () => <String, dynamic>{},
      );
      if (govItem.isNotEmpty) {
        final centerObj = (govItem['المراكز'] as List).firstWhere(
              (c) => c['name'] == cen,
          orElse: () => <String, dynamic>{},
        );
        if (centerObj.isNotEmpty) {
          villages = List<String>.from(centerObj['القرى'] ?? []);
        }
      }
    }
    notifyListeners();
  }

  void onVillageSelected(String? vil) {
    selectedVillage = vil;
    notifyListeners();
  }

  void setBloodType(String? type) {
    selectedBloodType = type;
    notifyListeners();
  }

  // Set results stream based on blood type and location query (client-side filter)
  void setResultsStreamByQuery(String bloodType, String locationQuery) {
    try {
      AppLogger.d('🔍 Searching for blood type: $bloodType, location: $locationQuery');
      
      selectedBloodType = bloodType;
      
      // ✅ Build query step by step
      var query = Supabase.instance.client
          .from('users')
          .stream(primaryKey: ['id'])
          .eq('blood_type', bloodType);

      resultsStream = query.map((rows) {
        AppLogger.d('📊 Received ${rows.length} users from database');
        
        final allUsers = rows.map((r) {
          try {
            return UserData.fromMap(r);
          } catch (e) {
            AppLogger.e('❌ Error parsing user data: $e');
            AppLogger.e('❌ Problematic data: $r');
            return null;
          }
        }).where((user) => user != null).cast<UserData>().toList();

        // ✅ Apply location filter on client side if provided
        if (locationQuery.isNotEmpty) {
          final queryLower = locationQuery.toLowerCase().trim();
          AppLogger.d('🔍 Applying client-side location filter: $queryLower');
          
          final filteredUsers = allUsers.where((user) {
            return user.governorate.toLowerCase().contains(queryLower) ||
                user.center.toLowerCase().contains(queryLower) ||
                user.village.toLowerCase().contains(queryLower);
          }).toList();
          
          AppLogger.d('✅ Filtered to ${filteredUsers.length} users by location');
          return filteredUsers;
        }

        AppLogger.d('✅ Returning ${allUsers.length} users (no location filter)');
        return allUsers;
      }).handleError((error) {
        AppLogger.e('❌ Stream error: $error');
        return <UserData>[];
      });

      notifyListeners();
    } catch (e) {
      AppLogger.e('❌ Error in setResultsStreamByQuery: $e');
      resultsStream = Stream.value(<UserData>[]);
      notifyListeners();
    }
  }}