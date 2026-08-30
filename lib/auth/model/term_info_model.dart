class TermInfoModel {
  String? status;
  int? statusCode;
  String? message;
  Data? data;

  TermInfoModel({this.status, this.statusCode, this.message, this.data});

  TermInfoModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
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

class Data {
  String? id;
  String? userType;
  String? title;
  String? content;
  String? status;
  String? createdAt;

  Data({this.id, this.userType, this.title, this.content, this.status, this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userType = json['user_type'];
    title = json['title'];
    content = json['content'];
    status = json['status'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_type'] = this.userType;
    data['title'] = this.title;
    data['content'] = this.content;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    return data;
  }
}
