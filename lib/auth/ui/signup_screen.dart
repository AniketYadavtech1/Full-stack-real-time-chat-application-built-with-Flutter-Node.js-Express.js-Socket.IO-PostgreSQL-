import 'dart:core';
import 'dart:io';

import 'package:chatflow/auth/controller/signup_controller.dart';
import 'package:chatflow/utils/app_colors.dart';
import 'package:chatflow/utils/app_images.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../utils/toast.dart';
import '../../components/common_button.dart';
import '../../components/common_text.dart';
import '../../components/common_textfield.dart';
import '../../components/validaiton.dart';

class SignupScreen extends StatelessWidget {
  SignupScreen({super.key});

  final formKey = GlobalKey<FormState>();
  final con = Get.put<SignupController>(SignupController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Form(
        key: formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.single_bed),
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 5),
                          const Text("choose profile image", style: TextStyle(fontSize: 12)),
                          const SizedBox(height: 15),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CommonTextField(
                                labelText: 'Name',
                                con: con.nameController,
                                hintText: " Enter Name",
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]'))],
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Name is required";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              CommonTextField(
                                con: con.emailController,
                                hintText: "Enter Email",
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9@._-]'))],
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter email';
                                  } else if (!Validation.emailValidation.hasMatch(value)) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                                labelText: 'Email',
                              ),
                              const SizedBox(height: 20),

                              const SizedBox(height: 20),
                              CommonTextField(
                                hintText: "Password",
                                con: con.passwordController,
                                keyBoardType: TextInputType.number,
                                inputFormatters: [
                                  LengthLimitingTextInputFormatter(6),
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (value) {
                                  if (value == null || value.isEmpty) return "PinCode is required";
                                  return null;
                                },
                                labelText: 'Password',
                              ),
                              const SizedBox(height: 10),
                              Text("Adhar Image", style: AppText.poppins14500),
                              const SizedBox(height: 10),
                              Obx(
                                () => ImageWidget(
                                  image: con.proFileImage.value,
                                  title: "Upload Profile Image",
                                  subtitle: "Click to upload File",
                                  onTap: () => con.chooseImage("profileImage"),
                                  validation: (value) {
                                    if (con.adarDoc.value != null && con.adarDoc.value != null) {
                                      return "Please add profile Image";
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Obx(
                () => CommonButton(
                  buttonColor: AppColors.gradientThree,
                  buttonBorderColor: AppColors.gradientThree,
                  labelColor: AppColors.white,
                  label: "Sign Up",
                  load: con.loading.value,
                  onPressed: () async {
                    if (formKey.currentState?.validate() ?? false) {
                      if (con.proFileImage.value == null) {
                        AppUtils.show("Please select Profile image");
                      } else {
                        await con.singUp();
                      }
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            SafeArea(
              bottom: true,
              top: false,
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(text: "Already Have An account ?   ", style: AppText.poppins12),
                    TextSpan(
                      text: "Log In",
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.primary,
                        decorationThickness: 2,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () => Get.back(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class ImageWidget extends StatelessWidget {
  final void Function()? onTap;
  final String? title;
  final String? subtitle;
  final File? image;
  final validation;
  const ImageWidget({super.key, this.onTap, this.title, this.image, this.subtitle, this.validation});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.black.withOpacity(0.1)),
        ),
        child: image != null
            ? Image.file(height: 80, width: MediaQuery.sizeOf(context).width, image!)
            : Row(
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey),
                    ),
                    child: Center(child: SvgPicture.asset(AppImages.adds, width: 20)),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title ?? "", textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      Text(subtitle ?? "", textAlign: TextAlign.center, style: AppText.poppins1450080),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

void showTermDialog(BuildContext context, String content) {
  showDialog(
    context: context,
    builder: (context) => SimpleDialog(
      children: [
        const Center(
          child: Text("Terms and conditions", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 25),
        Center(child: Text(content)),
      ],
    ),
  );
}
