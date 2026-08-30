import 'package:chatflow/auth/controller/verify_otp_controller.dart';
import 'package:chatflow/components/common_button.dart';
import 'package:chatflow/components/common_text.dart';
import 'package:chatflow/utils/app_colors.dart';
import 'package:chatflow/utils/app_padding.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import 'package:sms_autofill/sms_autofill.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});
  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();

  static String mask(String input) {
    return input.replaceAll(RegExp(r'.(?=.{4})'), 'x');
  }
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> with CodeAutoFill {
  final con = Get.put<VerifyOtpController>(VerifyOtpController());

  @override
  void initState() {
    super.initState();
    listenForCode();
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }

  @override
  void codeUpdated() {
    con.otpCon.text = code ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        reverse: true,
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.top),
        child: Column(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.login),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Enter OTP to Continue", style: AppText.black18500),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "OTP successfully sent to: ",
                            style: AppText.black18500.copyWith(color: AppColors.black.withOpacity(.6)),
                          ),
                          Text(
                            con.mobileCon.text,
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(Icons.eighteen_mp),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.top),
                        child: Pinput(
                          length: 6,
                          controller: con.otpCon,
                          keyboardType: TextInputType.number,
                          pinAnimationType: PinAnimationType.fade,
                          defaultPinTheme: PinTheme(
                            width: 65,
                            height: 60,
                            textStyle: AppText.black18500,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: AppCorners.radius12,
                              border: Border.all(color: AppColors.black.withOpacity(0.2)),
                            ),
                          ),
                          focusedPinTheme: PinTheme(
                            width: 65,
                            height: 60,
                            textStyle: AppText.black18500.copyWith(color: AppColors.black.withOpacity(.6)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.black.withOpacity(.2), width: 1),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
              child: Column(
                children: [
                  Center(
                    child: Obx(
                      () => RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withOpacity(.80),
                          ),
                          children: [
                            const TextSpan(text: "Didn't receive the code? "),
                            if (con.seconds.value == 0) ...[
                              TextSpan(
                                text: " Resend",
                                style: const TextStyle(color: AppColors.blue),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () async {
                                    final resp = await con.sendOtp();
                                    if (resp) {
                                      con.startTimer();
                                    }
                                  },
                              ),
                            ],
                            if (!(con.seconds.value == 0)) ...[
                              const TextSpan(
                                text: "Resend in ",
                                style: TextStyle(color: AppColors.green),
                              ),
                              TextSpan(
                                text: "00:${con.seconds.value}",
                                style: TextStyle(color: Colors.black.withOpacity(.50)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => SafeArea(
                      bottom: true,
                      top: false,
                      child: CommonButton(
                        label: "Verify OTP",
                        buttonColor: AppColors.gradientThree,
                        buttonBorderColor: AppColors.gradientThree,
                        labelColor: AppColors.white,
                        load: con.loadVerifyOtp.value,
                        width: double.infinity,
                        onPressed: () async {
                          if (con.otpCon.text.length == 6) {
                            await con.verifyOtp();
                          } else {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(const SnackBar(content: Text('Enter a valid OTP')));
                          }
                        },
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
