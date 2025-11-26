class StockRequest {
  final int id;
  final int pondId;
  final int userId;
  final String species;
  final int quantity;
  final String? note;
  final String status;

  StockRequest({
    required this.id,
    required this.pondId,
    required this.userId,
    required this.species,
    required this.quantity,
    this.note,
    required this.status,
  });

  factory StockRequest.fromJson(Map<String, dynamic> json) {
    return StockRequest(
      id: json['id'],
      pondId: json['pond_id'],
      userId: json['user_id'],
      species: json['species'],
      quantity: json['quantity'],
      note: json['note'],
      status: json['status'] ?? 'pending',
    );
  }
}
