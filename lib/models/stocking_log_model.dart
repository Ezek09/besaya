// lib/models/stocking_log_model.dart
class NetRef {
  final int id;
  final String? identifier;

  NetRef({required this.id, this.identifier});

  factory NetRef.fromJson(Map<String, dynamic> json) {
    return NetRef(id: json['id'], identifier: json['identifier']);
  }
}

class StockingLog {
  final int? id;
  final int pondId;
  final int? userId;
  final String species;
  final int quantity;
  final String actionType;
  final String actionDate;
  final NetRef? net;

  StockingLog({
    required this.id,
    required this.pondId,
    required this.userId,
    required this.species,
    required this.quantity,
    required this.actionType,
    required this.actionDate,
    this.net,
  });

  factory StockingLog.fromJson(Map<String, dynamic> json) {
    return StockingLog(
      id: json['id'] == null ? null : json['id'] as int,
      pondId: json['pond_id'],
      userId: json['user_id'] == null ? null : json['user_id'] as int,
      species: json['species'] ?? '',
      quantity: (json['quantity'] ?? 0) as int,
      actionType: json['action_type'] ?? '',
      actionDate: json['action_date'] ?? '',
      net: json['net'] != null ? NetRef.fromJson(json['net']) : null,
    );
  }

  // create a copy with modified quantity (immutable style)
  StockingLog copyWith({int? quantity}) {
    return StockingLog(
      id: id,
      pondId: pondId,
      userId: userId,
      species: species,
      quantity: quantity ?? this.quantity,
      actionType: actionType,
      actionDate: actionDate,
      net: net,
    );
  }
}
