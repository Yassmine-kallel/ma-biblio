
class Service {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String professionalId;
  final String category;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.professionalId,
    this.category = 'Autre',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'professionalId': professionalId,
      'category': category,
    };
  }

  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      professionalId: map['professionalId'] ?? '',
      category: map['category'] ?? 'Autre',
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Service && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
