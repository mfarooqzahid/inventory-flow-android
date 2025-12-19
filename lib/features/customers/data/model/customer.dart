class Customer {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String phoneNumber;
  final String address;
  final bool isActive;

  Customer({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.isActive,
  });

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] as String,
      userId: map["users"]["id"] as String,
      name: map["users"]['name'] as String,
      email: map["users"]['email'] as String,
      phoneNumber: map["users"]['phone'] as String,
      address: map["users"]['address'] as String,
      isActive: map['is_active'] as bool,
    );
  }
}
