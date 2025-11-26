// lib/models/transfer_request_model.dart
class TransferRequest {
  final int id;
  final int fromUserId;
  final int toUserId;
  final int fromNetId;
  final int toNetId;
  final String species;
  final int quantity;
  final String status; // e.g., pending, approved, rejected
  final String? note; // optional
  final DateTime createdAt;

  TransferRequest({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.fromNetId,
    required this.toNetId,
    required this.species,
    required this.quantity,
    required this.status,
    this.note,
    required this.createdAt,
  });

  factory TransferRequest.fromJson(Map<String, dynamic> json) {
    return TransferRequest(
      id: json['id'],
      fromUserId: json['from_user_id'],
      toUserId: json['to_user_id'],
      fromNetId: json['from_net_id'],
      toNetId: json['to_net_id'],
      species: json['species'],
      quantity: json['quantity'],
      status: json['status'] ?? 'pending',
      note: json['note'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from_user_id': fromUserId,
      'to_user_id': toUserId,
      'from_net_id': fromNetId,
      'to_net_id': toNetId,
      'species': species,
      'quantity': quantity,
      'status': status,
      if (note != null) 'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
