import 'dart:async';
import 'dart:io';

import 'package:chatflow/auth/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/toast.dart';
import '../model/registration_model.dart';

class SignupController extends GetxController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController avatarUrlController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();
  final stateCon = TextEditingController();
  final cityCon = TextEditingController();

  final authService = AuthService();
  Rxn<File> adarDoc = Rxn<File>();
  Rxn<File> proFileImage = Rxn<File>();
  Rxn<File> linSenNceDoc = Rxn<File>();
  RxBool loading = false.obs;
  RxBool termLod = false.obs;
  RxBool isSelect = false.obs;
  RxString? deliveryboy;
  Rx<RegistrationModel> registration = RegistrationModel().obs;

  /// User Registration

  chooseImage(String type) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      final file = File(image.path);
      final fileSize = await file.length();
      if (fileSize < 2 * 1024 * 1024) {
        if (type == "adarImage") {
          adarDoc.value = File(image.path);
        } else if (type == "profileImage") {
          proFileImage.value = File(image.path);
        } else if (type == "LinSenDoc") {
          linSenNceDoc.value = File(image.path);
        }
      } else {
        AppUtils.show("Please select image size lower then 2MB");
      }
    }
  }

  // Future<bool> singUps() async {
  //   loading.value = true;
  //   try {
  //     final resp = await authService.registerDeliveryBoy(
  //       email: emailController.text,
  //       name: nameController.text,
  //       phone: phoneController.text,
  //       address: addressController.text,
  //       pinCode: pinCodeController.text,
  //       adarDoc: adarDoc.value,
  //       proFileImage: proFileImage.value,
  //       linSenNce: linSenNceDoc.value,
  //     );
  //     if (resp != null && resp.success == "success") {
  //       loading.value = false;
  //       AppUtils.show(resp.message ?? "");
  //       Get.back();
  //       return true;
  //     } else {
  //       AppUtils.show(resp?.message ?? "");
  //       loading.value = false;
  //       return false;
  //     }
  //   } catch (e) {
  //     loading.value = false;
  //     return false;
  //   }
  // }

  Future<bool> singUp() async {
    loading.value = true;

    try {
      final resp = await authService.registerUser(
        username: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        avatarUrl: avatarUrlController.text,
      );

      if (resp != null && resp.success == true) {
        AppUtils.show(resp.message ?? "Registration successful");
        Get.back();
        return true;
      } else {
        AppUtils.show(resp?.message ?? "Registration failed");
        return false;
      }
    } catch (e) {
      AppUtils.show(e.toString());
      return false;
    } finally {
      loading.value = false;
    }
  }
}
