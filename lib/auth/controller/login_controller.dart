import 'dart:async';

import 'package:chatflow/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/local_storage.dart';
import '../../../utils/toast.dart';

class LoginController extends GetxController {
  final TextEditingController phoneController = TextEditingController();

  final authService = AuthService();

  bool loading = false;

  Future<void> fetchAuth() async {
    loading = true;
    try {
      final resp = await authService.fetchAuth();
      if (resp != null) {
        if (resp.apiAuth?.isNotEmpty ?? false) {
          await LocalStorage.saveUsername(resp.apiAuth?[0].username ?? "");
          await LocalStorage.savePassword(resp.apiAuth?[0].password ?? "");
        }
      } else {
        AppUtils.show(resp?.message ?? "");
      }
      loading = false;
    } catch (e) {
      loading = false;
    }
  }

  /// Send Otp Api
  RxBool loadOtp = false.obs;
  Future<bool> sendOtp() async {
    try {
      loadOtp.value = true;
      final resp = await authService.sendOtp(phone: phoneController.text);
      if (resp == 200) {
        loadOtp.value = false;
        return true;
      }
      loadOtp.value = false;
      return false;
    } catch (e) {
      loadOtp.value = false;
      return false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchAuth();
  }
}
