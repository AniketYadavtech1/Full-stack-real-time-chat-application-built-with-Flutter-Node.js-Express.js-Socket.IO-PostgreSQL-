class LoginModel {
  String? status;
  int? statusCode;
  String? message;
  LoginDataModel? data;

  LoginModel({this.status, this.statusCode, this.message, this.data});

  LoginModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    message = json['message'];
    data = json['data'] != null ? new LoginDataModel.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['status_code'] = this.statusCode;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class LoginDataModel {
  int? id;
  String? deliveryBoyId;
  String? name;
  String? email;
  String? phone;

  LoginDataModel({this.id, this.name, this.deliveryBoyId, this.email, this.phone});

  LoginDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    deliveryBoyId = json['deliveryboy_id'];
    email = json['email'];
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['deliveryboy_id'] = this.deliveryBoyId;
    data['email'] = this.email;
    data['phone'] = this.phone;
    return data;
  }
}
