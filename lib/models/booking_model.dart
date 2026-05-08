class BookingModel {
  final int id;
  final String bookingId;
  final int userId;
  final int cylinderId;
  final int quantity;
  final String bookingDate;
  final String? preferredDeliveryDate;
  final String deliveryAddress;
  final String? deliveryCity;
  final String? deliveryPincode;
  final double? deliveryLat;
  final double? deliveryLng;
  final String status;
  final double totalAmount;
  final String paymentStatus;
  final String? otpCode;
  final String? deliveryAgentName;
  final String? deliveryAgentPhone;
  final String? notes;
  final String? adminNotes;
  final String? createdAt;

  // Joined fields
  final String? cylinderName;
  final String? cylinderWeight;
  final String? customerName;
  final String? customerPhone;
  final String? consumerNumber;

  BookingModel({
    required this.id,
    required this.bookingId,
    required this.userId,
    required this.cylinderId,
    required this.quantity,
    required this.bookingDate,
    this.preferredDeliveryDate,
    required this.deliveryAddress,
    this.deliveryCity,
    this.deliveryPincode,
    this.deliveryLat,
    this.deliveryLng,
    required this.status,
    required this.totalAmount,
    required this.paymentStatus,
    this.otpCode,
    this.deliveryAgentName,
    this.deliveryAgentPhone,
    this.notes,
    this.adminNotes,
    this.createdAt,
    this.cylinderName,
    this.cylinderWeight,
    this.customerName,
    this.customerPhone,
    this.consumerNumber,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id:                     int.tryParse(json['id'].toString()) ?? 0,
      bookingId:              json['booking_id'] ?? '',
      userId:                 int.tryParse(json['user_id'].toString()) ?? 0,
      cylinderId:             int.tryParse(json['cylinder_id'].toString()) ?? 0,
      quantity:               int.tryParse(json['quantity'].toString()) ?? 1,
      bookingDate:            json['booking_date'] ?? '',
      preferredDeliveryDate:  json['preferred_delivery_date'],
      deliveryAddress:        json['delivery_address'] ?? '',
      deliveryCity:           json['delivery_city'],
      deliveryPincode:        json['delivery_pincode'],
      deliveryLat:            double.tryParse(json['delivery_lat']?.toString() ?? ''),
      deliveryLng:            double.tryParse(json['delivery_lng']?.toString() ?? ''),
      status:                 json['status'] ?? 'pending',
      totalAmount:            double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0,
      paymentStatus:          json['payment_status'] ?? 'pending',
      otpCode:                json['otp_code'],
      deliveryAgentName:      json['delivery_agent_name'],
      deliveryAgentPhone:     json['delivery_agent_phone'],
      notes:                  json['notes'],
      adminNotes:             json['admin_notes'],
      createdAt:              json['created_at'],
      cylinderName:           json['cylinder_name'],
      cylinderWeight:         json['weight'],
      customerName:           json['customer_name'],
      customerPhone:          json['customer_phone'],
      consumerNumber:         json['consumer_number'],
    );
  }

  bool get isActive => !['delivered', 'cancelled'].contains(status);
  bool get canCancel => ['pending', 'confirmed'].contains(status);
  bool get isDelivered => status == 'delivered';
  bool get isOutForDelivery => status == 'out_for_delivery';
}

class CylinderModel {
  final int id;
  final String name;
  final String weight;
  final double price;
  final double? subsidizedPrice;
  final String? description;
  final bool isAvailable;

  CylinderModel({
    required this.id,
    required this.name,
    required this.weight,
    required this.price,
    this.subsidizedPrice,
    this.description,
    required this.isAvailable,
  });

  factory CylinderModel.fromJson(Map<String, dynamic> json) {
    return CylinderModel(
      id:              int.tryParse(json['id'].toString()) ?? 0,
      name:            json['name'] ?? '',
      weight:          json['weight'] ?? '',
      price:           double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      subsidizedPrice: double.tryParse(json['subsidized_price']?.toString() ?? ''),
      description:     json['description'],
      isAvailable:     (json['is_available'] ?? 1) == 1,
    );
  }
}
