
class Coupon {
  final String id;
  final String code;
  final double discount;
  final DateTime expiryDate;
  final bool isActive;

  Coupon({
    required this.id,
    required this.code,
    required this.discount,
    required this.expiryDate,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'discount': discount,
      'expiryDate': expiryDate.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory Coupon.fromMap(Map<String, dynamic> map) {
    return Coupon(
      id: map['id'] ?? '',
      code: map['code'] ?? '',
      discount: (map['discount'] ?? 0).toDouble(),
      expiryDate: DateTime.parse(map['expiryDate']),
      isActive: map['isActive'] ?? false,
    );
  }
}
