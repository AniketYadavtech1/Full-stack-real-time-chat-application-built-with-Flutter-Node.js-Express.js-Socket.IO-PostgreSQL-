import 'package:chatflow/auth/controller/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});
  final con = Get.put<SplashController>(SplashController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Icon(Icons.login)));
  }
}
