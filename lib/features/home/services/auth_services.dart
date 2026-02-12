// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import 'notification_services.dart';
//
// class AuthService {
//   final _auth = FirebaseAuth.instance;
//   final _firestore = FirebaseFirestore.instance;
//   final _notificationService = NotificationService();
//
//   Future<void> register(String email, String password) async {
//     final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
//     await _firestore.collection('users').doc(cred.user!.uid).set({
//       'email': email,
//       'fcmToken': null,
//     });
//     // Save token immediately after registration/login
//     await _notificationService.saveToken();
//   }
//
//   Future<void> login(String email, String password) async {
//     await _auth.signInWithEmailAndPassword(email: email, password: password);
//     // Save token immediately after login
//     await _notificationService.saveToken();
//   }
//
//   Future<void> logout() async {
//     final user = _auth.currentUser;
//     if (user != null) {
//       // CLEAR the token so they don't get notifications while logged out
//       await _firestore.collection('users').doc(user.uid).update({
//         'fcmToken': FieldValue.delete(),
//       });
//     }
//     await _auth.signOut();
//   }
// }