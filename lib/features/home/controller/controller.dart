import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task/model/orderModel.dart';
import '../../../core/common/custom_snackbar.dart';
import '../repository/repository.dart';
import '../screen/home.dart';
import '../screen/login.dart';


final authControllerProvider=NotifierProvider<AuthController,bool>(() => AuthController(),);
class AuthController extends Notifier<bool>{
  @override
  bool build() {
    // TODO: implement build
    return false;
  }
  AuthRepository get _authRepository => ref.read(authRepositoryProvider);

  Future<void> register({required String email,required String password,
    required BuildContext context})
  async {
    state=true;
    final user = await _authRepository.register(email,password);
    user.fold((l) => CustomSnackBar.error(
        message: l.message,
        context
    ), (r) async {

          if(context.mounted) {
            Future.delayed(const Duration(seconds: 2),(){
              Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>  HomeScreen(),
                  ),
                      (route) => false);
            });
          }
        });
  }

  Future<String?> createOrder({
    required OrderModel order,
    required BuildContext context,
  }) async {
    state = true;
    final orderr = await _authRepository.createOrder(order);
    return orderr.fold(
          (l) {
        CustomSnackBar.error(message: l.message,context);
        return null;
      },
          (orderId) => orderId, // ✅ Return the order ID
    );
  }

  Future<void> login({required String email,required String password,
    required BuildContext context})
  async {
    state=true;
    final user = await _authRepository.login(email,password);
    user.fold((l) => CustomSnackBar.error(
        message: l.message,
        context
    ), (r) async {

      if(context.mounted) {
        Future.delayed(const Duration(seconds: 2),(){
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) =>  HomeScreen(),
              ),
                  (route) => false);
        });
      }
    });
  }
  Future<void> logout({
    required BuildContext context})
  async {
    state=true;
    final user = await _authRepository.logout();
    user.fold((l) => CustomSnackBar.error(
        message: l.message,
        context
    ), (r) async {

      if(context.mounted) {
        Future.delayed(const Duration(seconds: 2),(){
          Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) =>  LoginScreen(),
              ),
                  (route) => false);
        });
      }
    });
  }


}