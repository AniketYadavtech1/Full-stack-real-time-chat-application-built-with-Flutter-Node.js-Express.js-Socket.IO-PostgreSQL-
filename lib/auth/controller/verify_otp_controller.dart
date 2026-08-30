import 'dart:async';

import 'package:chatflow/auth/services/auth_service.dart';
import 'package:chatflow/utils/constant.dart';
import 'package:chatflow/utils/local_storage.dart';
import 'package:chatflow/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerifyOtpController extends GetxController {
  final TextEditingController otpCon = TextEditingController();
  final authService = AuthService();

  RxInt seconds = 60.obs;
  Rxn<Timer> timer = Rxn<Timer>();
  void startTimer() {
    seconds.value = 60;
    timer.value?.cancel();
    timer.value = Timer.periodic(const Duration(seconds: 1), (t) {
      seconds.value--;
      if (seconds.value == 0) {
        timer.value?.cancel();
      }
    });
  }

  void reset() {
    timer.value?.cancel();
    seconds.value = 0;
  }

  /// Verify Otp Api
  RxBool loadVerifyOtp = false.obs;
  Future<void> verifyOtp() async {
    try {
      loadVerifyOtp.value = true;
      final resp = await authService.verifyOtp(phone: mobileCon.text, otp: otpCon.text);
      if (resp != null) {
        loadVerifyOtp.value = false;
        await LocalStorage.saveUserId(resp.data?.deliveryBoyId ?? "0");
        await LocalStorage.saveString(LocalVariable.email, resp.data?.email ?? "");
        Get.offAllNamed(Routes.dashboard);
      }
      loadVerifyOtp.value = false;
    } catch (e) {
      loadVerifyOtp.value = false;
    }
  }

  RxBool loadOtp = false.obs;
  TextEditingController mobileCon = TextEditingController();
  Future<bool> sendOtp() async {
    try {
      loadOtp.value = true;
      final resp = await authService.sendOtp(phone: mobileCon.text);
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
    final val = Get.arguments;
    mobileCon.text = val["number"];
    startTimer();
  }

  @override
  void dispose() {
    timer.value?.cancel();
    super.dispose();
  }
}
