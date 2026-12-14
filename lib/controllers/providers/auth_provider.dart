import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../utils/api_end_points.dart';
import '../../utils/app_config.dart';
import '../../utils/logged_in_member_local_storage.dart';
import '../../utils/network_service.dart';
import '../models/auth_models/login_model.dart';

class AuthProvider with ChangeNotifier {
  final pref = AppConfig().preferences!;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  LoginModel? loginModel;

  /// Login Method
  Future<void> login(BuildContext context) async {
    isLoading = true;
    notifyListeners();

    try {
      final deviceToken =
          pref.getString(LoggedInMemberLocalStorage.deviceToken) ?? '';

      final response = await NetworkService.post(
        ApiEndpoints.login(),
        {
          'email': emailController.text.trim(),
          'password': passwordController.text.trim(),
          'device_token': deviceToken,
        },
        useToken: false,
      );

      if (response['status'] == true) {
        loginModel = LoginModel.fromJson(response);

        final token = loginModel?.data?.token;

        if (token != null && token.isNotEmpty) {
          await pref.setBool(LoggedInMemberLocalStorage.isLogin, true);
          await pref.setString(LoggedInMemberLocalStorage.isToken, token);
          await pref.setString(LoggedInMemberLocalStorage.roleId,
              "${loginModel?.data?.user?.roleId}");

          if (loginModel?.data?.user != null) {
            await pref.setString(
              LoggedInMemberLocalStorage.isUser,
              jsonEncode(loginModel!.data!.user!.toJson()),
            );
          }

          isLoading = false;
          notifyListeners();

          if (context.mounted) {
            context.go('/my-appointments/ongoing');
          }

          return;
        }
      }

      // API failure
      isLoading = false;
      notifyListeners();

      if (context.mounted) {
        AppConfig().showSnackBar(
            context, response['message'] ?? 'Login failed.',
            isError: true);
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();

      if (context.mounted) {
        AppConfig()
            .showSnackBar(context, 'An error occurred: $e', isError: true);
      }
    }
  }

  /// Check Login Status on App Launch
  Future<void> checkLoginStatus(BuildContext context) async {
    final bool isLoggedIn =
        pref.getBool(LoggedInMemberLocalStorage.isLogin) ?? false;

    if (!context.mounted) return;

    if (isLoggedIn) {
      context.go('/my-appointments/ongoing');
    } else {
      context.go('/login');
    }
  }

  /// Logout and clear preferences
  Future<void> logout(BuildContext context) async {
    await pref.clear();
    clearForm();
    isLoading = false;
    notifyListeners();
    if (context.mounted) {
      context.go('/login');
    }
  }

  /// Clear the form inputs
  void clearForm() {
    emailController.clear();
    passwordController.clear();
    notifyListeners();
  }

  /// Dispose controllers
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
