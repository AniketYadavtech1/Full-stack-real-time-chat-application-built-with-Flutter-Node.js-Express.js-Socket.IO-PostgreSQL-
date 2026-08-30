import 'package:chatflow/auth/controller/login_controller.dart';
import 'package:chatflow/components/common_button.dart';
import 'package:chatflow/components/common_textfield.dart';
import 'package:chatflow/utils/app_colors.dart';
import 'package:chatflow/utils/common_text.dart';
import 'package:chatflow/utils/routes.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final con = Get.put<LoginController>(LoginController());

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Icon(Icons.login),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Enter Your Mobile No.", style: AppText.black18500),
                          const SizedBox(height: 15),
                          CommonTextField(
                            con: con.phoneController,
                            fillColor: AppColors.white,
                            keyBoardType: TextInputType.phone,
                            inputFormatters: [LengthLimitingTextInputFormatter(10)],
                            hintText: "Enter your phone number",
                            hintStyle: AppText.black10400,
                            prefixIcon: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text("+91  ", style: AppText.black10400),
                                  Container(height: 35, width: 1, color: AppColors.black.withOpacity(.60)),
                                ],
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your phone number';
                              } else if (value.length < 10) {
                                return 'Enter a valid phone number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "We’ll send you a one-time code to verify your number.",
                                style: AppText.black12400.copyWith(height: 1.2, letterSpacing: 0.0, wordSpacing: 0),
                              ),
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
              padding: const EdgeInsets.only(bottom: 10, right: 15, left: 15),
              child: Column(
                children: <Widget>[
                  Obx(
                    () => CommonButton(
                      buttonColor: AppColors.gradientThree,
                      buttonBorderColor: AppColors.gradientThree,
                      label: "Send OTP",
                      labelColor: AppColors.white,
                      load: con.loadOtp.value,
                      width: MediaQuery.of(context).size.width / 1,
                      onPressed: () async {
                        if (con.phoneController.text.length == 10) {
                          bool success = await con.sendOtp();
                          if (success) {
                            Get.toNamed(Routes.verifyOtpScreen, arguments: {"number": con.phoneController.text});
                          }
                        } else {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(const SnackBar(content: Text('Enter a valid mobile number')));
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 5),
                  SafeArea(
                    top: false,
                    bottom: true,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: "New user? ", style: AppText.black10400),
                          TextSpan(
                            text: "Register here",
                            style: const TextStyle(
                              fontSize: 14,
                              fontFamily: 'Poppins',
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                              decorationThickness: 2,
                            ),
                            recognizer: TapGestureRecognizer()..onTap = () => Get.toNamed(Routes.signupInScreen),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
