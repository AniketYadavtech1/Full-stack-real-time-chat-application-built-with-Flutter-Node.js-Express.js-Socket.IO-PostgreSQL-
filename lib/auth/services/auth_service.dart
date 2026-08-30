import 'package:chatflow/api/dio_client.dart';
import 'package:chatflow/api/dio_exceptions.dart';
import 'package:chatflow/api/service_locator.dart';
import 'package:chatflow/auth/model/auth_model.dart';
import 'package:chatflow/auth/model/login_model.dart';
import 'package:chatflow/utils/constant.dart';
import 'package:chatflow/utils/toast.dart';
import 'package:dio/dio.dart';

import '../model/registration_model.dart';

class AuthService {
  final dio = getIt.get<DioClient>();

  Future<RegistrationModel?> registerUser({
    String? username,
    String? email,
    String? password,
    String? avatarUrl,
  }) async {
    final request = {
      "username": username ?? "",
      "email": email ?? "",
      "password": password ?? "",
      "avatarUrl": avatarUrl ?? "",
    };

    try {
      final resp = await dio.post(Endpoints.registerUser, data: request);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        return RegistrationModel.fromJson(resp.data);
      }
    } on DioException catch (e) {
      final errorMessage = DioExceptions.fromDioError(e).toString();
      throw errorMessage;
    }

    return null;
  }

  Future<AuthModel?> fetchAuth() async {
    try {
      final resp = await dio.get(Endpoints.fetchAuth);
      if (resp?.statusCode == 200) {
        return AuthModel.fromJson(resp?.data);
      }
    } on DioException catch (e) {
      final errorMessage = DioExceptions.fromDioError(e).toString();
      throw errorMessage;
    }
    return null;
  }

  Future<int> sendOtp({String? phone}) async {
    try {
      final resp = await dio.post(Endpoints.sendOtp, data: {"phone": phone});
      if (resp.statusCode == 200 && resp.data["status"] == "success") {
        AppUtils.show(resp.data["message"]);
        return resp.statusCode ?? 0;
      } else {
        AppUtils.show(resp.data["message"]);
        return 0;
      }
    } on DioException catch (e) {
      final errorMessage = DioExceptions.fromDioError(e).toString();
      throw errorMessage;
    }
  }

  Future<LoginModel?> verifyOtp({String? phone, String? otp}) async {
    try {
      final resp = await dio.post(Endpoints.verifyOtp, data: {"phone": phone ?? "", "otp": otp ?? ""});
      if (resp.statusCode == 200 && resp.data["status"] == "success") {
        AppUtils.show("Verify successfully");
        return LoginModel.fromJson(resp.data);
      } else {
        AppUtils.show(resp.data["message"]);
      }
    } on DioException catch (e) {
      final errorMessage = DioExceptions.fromDioError(e).toString();
      throw errorMessage;
    }
    return null;
  }
}
