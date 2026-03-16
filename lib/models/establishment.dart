class Establishment {
  final int id;
  final String name;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final String address;
  final String quartier;
  final String? phone;
  final String? whatsapp;
  final List<String>? images;
  final double rating;
  final int totalReviews;
  final double? distance;

  Establishment({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.quartier,
    this.phone,
    this.whatsapp,
    this.images,
    required this.rating,
    required this.totalReviews,
    this.distance,
  });

  // ✅ Méthode toMap() CORRIGÉE
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'quartier': quartier,
      'phone': phone,
      'whatsapp': whatsapp,
      'images': images,
      'rating': rating,
      'totalReviews': totalReviews,
      'distance': distance,
    };
  }

  factory Establishment.fromJson(Map<String, dynamic> json) {
    return Establishment(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      address: json['address'] ?? '',
      quartier: json['quartier'] ?? '',
      phone: json['phone'],
      whatsapp: json['whatsapp'],
      images: json['images'] != null ? List<String>.from(json['images']) : null,
      rating: (json['rating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      distance: json['distance'] != null ? (json['distance'] as num).toDouble() : null,
    );
  }
}