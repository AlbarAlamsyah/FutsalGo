class FieldModel {
  final String id;
  final String name;
  final String type;
  final int pricePerHour;
  final String location;
  final String description;
  final String imageUrl;
  final double rating;
  final bool isActive;

  FieldModel({
    required this.id,
    required this.name,
    required this.type,
    required this.pricePerHour,
    required this.location,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.isActive,
  });

  factory FieldModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return FieldModel(
      id: id,
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      pricePerHour: map['pricePerHour'] ?? 0,
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      isActive: map['isActive'] ?? false,
    );
  }
}
