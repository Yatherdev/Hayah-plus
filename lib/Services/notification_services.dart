// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
//
// class NotificationService {
//   Future<void> saveFcmToken(String userId) async {
//     try {
//       String? token = await FirebaseMessaging.instance.getToken();
//       if (token != null) {
//         await FirebaseFirestore.instance.collection('users').doc(userId).set(
//           {'fcmToken': token},
//           SetOptions(merge: true), // استخدام merge لتحديث الحقل فقط
//         );
//         print('🔑 FCM Token saved: $token');
//       }
//     } catch (e) {
//       print('❌ Error saving FCM Token: $e');
//     }
//   }
// }