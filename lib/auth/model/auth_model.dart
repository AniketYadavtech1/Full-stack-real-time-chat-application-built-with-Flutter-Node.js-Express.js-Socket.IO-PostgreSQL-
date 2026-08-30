class AuthModel {
  List<ApiAuth>? apiAuth;
  String? status;
  int? statusCode;
  String? message;

  AuthModel({this.apiAuth, this.status, this.statusCode, this.message});

  AuthModel.fromJson(Map<String, dynamic> json) {
    if (json['api_auth'] != null) {
      apiAuth = <ApiAuth>[];
      json['api_auth'].forEach((v) {
        apiAuth!.add(new ApiAuth.fromJson(v));
      });
    }
    status = json['status'];
    statusCode = json['statusCode'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.apiAuth != null) {
      data['api_auth'] = this.apiAuth!.map((v) => v.toJson()).toList();
    }
    data['status'] = this.status;
    data['statusCode'] = this.statusCode;
    data['message'] = this.message;
    return data;
  }
}

class ApiAuth {
  String? id;
  String? username;
  String? password;

  ApiAuth({this.id, this.username, this.password});

  ApiAuth.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    username = json['username'];
    password = json['password'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['username'] = this.username;
    data['password'] = this.password;
    return data;
  }
}
