class Endpoints {
  Endpoints._();
  static const int connectionTimeout = 50000;
  static const int receiveTimeout = 50000;
  static const String baseUrl = "http://10.0.2.2:5000/api";
  // static const String baseUrl = "http://localhost:5000/api";
  static const String registerUser = "$baseUrl/auth/register";
  static const String loginUser = "$baseUrl/auth/login";
  static const String fetchAuth = "$baseUrl/api/users";
  static const String verifyOtp = "$baseUrl/api/users";
  static const String sendOtp = "$baseUrl/api/users";
}

class LocalVariable {
  static const String email = "email";
}
