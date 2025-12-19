class UserModel {
  final String? id;
  final String email;
  final String address;
  final String phone;
  final String name;
  final String companyName;
  final String? status;
  final String deviceToken;

  UserModel({
    this.id,
    required this.email,
    required this.address,
    required this.phone,
    required this.name,
    required this.companyName,
    this.status,
    required this.deviceToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      companyName: json['company_name'],
      address: json['address'],
      status: json["status"],
      phone: json['phone'],
      deviceToken: json["device_fcm_token"] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'address': address,
      'phone': phone,
      'name': name,
      'company_name': companyName,
      'device_fcm_token': deviceToken,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? role,
    String? address,
    String? phone,
    String? name,
    String? companyName,
    String? status,
    String? deviceToken,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      companyName: companyName ?? this.companyName,
      status: status ?? this.status,
      deviceToken: deviceToken ?? this.deviceToken,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email,  address: $address, phone: $phone, name: $name, companyName: $companyName, status: $status, deviceToken: $deviceToken)';
  }
}
