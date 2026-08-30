// class RegistrationModel {
//   String? status;
//   int? statusCode;
//   String? message;
//   Data? data;
//
//   RegistrationModel({this.status, this.statusCode, this.message, this.data});
//
//   RegistrationModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     statusCode = json['status_code'];
//     message = json['message'];
//     data = json['data'] != null ? new Data.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     data['status_code'] = this.statusCode;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class Data {
//   int? deliveryId;
//   String? deliUserId;
//   String? name;
//   String? email;
//   String? phone;
//   String? address;
//   String? aadhaarDoc;
//   String? vehicleDoc;
//   String? profileImage;
//   int? status;
//   String? registeredOn;
//
//   Data(
//       {this.deliveryId,
//       this.deliUserId,
//       this.name,
//       this.email,
//       this.phone,
//       this.address,
//       this.aadhaarDoc,
//       this.vehicleDoc,
//       this.profileImage,
//       this.status,
//       this.registeredOn});
//
//   Data.fromJson(Map<String, dynamic> json) {
//     deliveryId = json['delivery_id'];
//     deliUserId = json['deli_user_id'];
//     name = json['name'];
//     email = json['email'];
//     phone = json['phone'];
//     address = json['address'];
//     aadhaarDoc = json['aadhaar_doc'];
//     vehicleDoc = json['vehicle_doc'];
//     profileImage = json['profile_image'];
//     status = json['status'];
//     registeredOn = json['registered_on'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['delivery_id'] = this.deliveryId;
//     data['deli_user_id'] = this.deliUserId;
//     data['name'] = this.name;
//     data['email'] = this.email;
//     data['phone'] = this.phone;
//     data['address'] = this.address;
//     data['aadhaar_doc'] = this.aadhaarDoc;
//     data['vehicle_doc'] = this.vehicleDoc;
//     data['profile_image'] = this.profileImage;
//     data['status'] = this.status;
//     data['registered_on'] = this.registeredOn;
//     return data;
//   }
// }
///////////

class RegistrationModel {
  bool? success;
  String? message;
  Data? data;

  RegistrationModel({this.success, this.message, this.data});

  factory RegistrationModel.fromJson(Map<String, dynamic> json) {
    return RegistrationModel(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null ? Data.fromJson(json['data'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data?.toJson()};
  }
}

class Data {
  int? id;
  String? username;
  String? email;
  String? avatarUrl;
  String? createdAt;

  Data({this.id, this.username, this.email, this.avatarUrl, this.createdAt});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'] as int?,
      username: json['username'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'email': email, 'avatar_url': avatarUrl, 'created_at': createdAt};
  }
}
