// lib/models/assignment_model.dart
import 'stocking_log_model.dart';

class Pond {
  final int id;
  final String name;
  final String type;
  final String category;
  final String? location;
  final double? area;

  Pond({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    this.location,
    this.area,
  });

  factory Pond.fromJson(Map<String, dynamic> json) {
    return Pond(
      id: json['id'],
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      category: json['category'] ?? '',
      location: json['location'],
      area: (json['area'] != null)
          ? double.tryParse(json['area'].toString())
          : null,
    );
  }
}

class Assignment {
  final int id;
  final int userId;
  final int pondId;
  final String task;
  final Pond? pond;

  /// currentFish holds aggregated stocking info (from API). Nullable until fetched.
  List<StockingLog>? currentFish;

  Assignment({
    required this.id,
    required this.userId,
    required this.pondId,
    required this.task,
    this.pond,
    this.currentFish,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      pondId: json['pond_id'] ?? 0,
      task: json['task'] ?? '',
      pond: json['pond'] != null ? Pond.fromJson(json['pond']) : null,
    );
  }
}
