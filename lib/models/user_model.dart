class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? address;
  final String? city;
  final String? pincode;
  final String? consumerNumber;
  final String? profileImage;
  final bool isActive;
  final String? createdAt;
  String? token;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.address,
    this.city,
    this.pincode,
    this.consumerNumber,
    this.profileImage,
    this.isActive = true,
    this.createdAt,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:             int.tryParse(json['id'].toString()) ?? 0,
      name:           json['name'] ?? '',
      email:          json['email'] ?? '',
      phone:          json['phone'] ?? '',
      role:           json['role'] ?? 'customer',
      address:        json['address'],
      city:           json['city'],
      pincode:        json['pincode'],
      consumerNumber: json['consumer_number'],
      profileImage:   json['profile_image'],
      isActive:       (json['is_active'] ?? 1) == 1,
      createdAt:      json['created_at'],
      token:          json['token'],
    );
  }

  bool get isAdmin => role == 'admin';

  Map<String, dynamic> toJson() => {
    'id':              id,
    'name':            name,
    'email':           email,
    'phone':           phone,
    'role':            role,
    'address':         address,
    'city':            city,
    'pincode':         pincode,
    'consumer_number': consumerNumber,
    'token':           token,
  };
}
