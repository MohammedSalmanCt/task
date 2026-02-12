import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:task/core/type_def.dart';
import 'package:task/model/user_model.dart';
import '../../../core/failure.dart';
import '../../../core/providers/firebase_providers.dart';
import '../../../model/orderModel.dart';
import '../services/notification_services.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    firestore: ref.watch(fireStoreProvider),
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firebaseMessaging: ref.watch(firebaseMessageProvider),
  );
});

class AuthRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;
  final FirebaseMessaging _firebaseMessaging;
  AuthRepository({
    required FirebaseFirestore firestore,
    required FirebaseAuth firebaseAuth,
    required FirebaseMessaging firebaseMessaging,
  }) : _firestore = firestore,
       _firebaseAuth = firebaseAuth,
       _firebaseMessaging = firebaseMessaging;

  CollectionReference get _user => _firestore.collection("users");
  CollectionReference get _order => _firestore.collection("order");

  FutureVoid register(String email, String password) async {
    try {
      final cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final userRef = _user.doc(cred.user!.uid);
      final user = cred.user;
      if (user != null) {
        String? token = await _firebaseMessaging.getToken();
        UserModel userModel = UserModel(
          id: cred.user!.uid,
          reference: userRef,
          fcmToken: token ?? "",
          email: email,
          order: {},
        );
        return right(await _user.doc(cred.user!.uid).set(userModel.toMap()));
      } else {
        return left(Failure(""));
      }
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase Error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  Future<Either<Failure, String>> createOrder(OrderModel order) async {
    try {
      final ref = _order.doc();
      print("refffffffffffffff$ref");
      OrderModel orderModel = order.copyWith(reference: ref, id: ref.id);
      print("model${orderModel.toMap()}");
      await ref.set(orderModel.toMap());
      print("sucessssssssssssss");
      return right(ref.id); // ✅ Return the generated order ID
    } on FirebaseException catch (e) {
      print("errrro11${e.message}");
      return left(Failure(e.message ?? 'Firebase Error'));
    } catch (e) {
      print("errrro1222%${e.toString()}");
      return left(Failure(e.toString()));
    }
  }


  FutureVoid login(String email, String password) async {
    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final userRef = _user.doc(cred.user!.uid);
      final user = cred.user;
      if (user != null) {
        String? token = await _firebaseMessaging.getToken();
        DocumentSnapshot snap = await userRef.get();
        UserModel userModel = UserModel.fromMap(
          snap.data() as Map<String, dynamic>,
        );
        UserModel userUpdateModel = userModel.copyWith(fcmToken: token);
        return right(await userRef.update(userUpdateModel.toMap()));
      } else {
        return left(Failure(""));
      }
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase Error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureVoid logout() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        DocumentSnapshot snap = await _user.doc(user.uid).get();
        UserModel userModel = UserModel.fromMap(
          snap.data() as Map<String, dynamic>,
        );
        UserModel userUpdateModel = userModel.copyWith(fcmToken: "");
        await _user.doc(user.uid).update(userUpdateModel.toMap());
        return right(await _firebaseAuth.signOut());
      } else {
        return left(Failure(""));
      }
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Firebase Error'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
