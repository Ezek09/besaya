class Pond {
  final int id;
  final String name;
  final String type;
  final String category;
  final String? location;

  Pond({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    this.location,
  });

  factory Pond.fromJson(Map<String, dynamic> json) {
    return Pond(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      category: json['category'],
      location: json['location'],
    );
  }
}
