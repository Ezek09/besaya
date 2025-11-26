// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/assignment_model.dart';
import '../models/stocking_log_model.dart';
import '../models/stock_request_model.dart';
import '../models/transfer_request_model.dart';

class ApiService {
  final String baseUrl = 'http://127.0.0.1:8000/api';

  // 🔹 Authentication
  Future<Map<String, dynamic>?> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }

  Future<Map<String, dynamic>?> register({
    required String fullname,
    required String username,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullname': fullname,
        'username': username,
        'email': email,
        'password': password,
        'phone': phone,
      }),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // 🔹 Worker Assignments
  Future<List<Assignment>> getWorkerAssignments(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/assignments/worker/$userId'),
    );
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      List data = (body is Map && body['data'] != null) ? body['data'] : body;
      return data.map<Assignment>((j) => Assignment.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch assignments');
  }

  // 🔹 Pond Assignment (Admin)
  Future<void> assignPond(int userId, int pondId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/assignments'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'pond_id': pondId,
        'task': 'Assigned to pond',
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to assign pond');
    }
  }

  // 🔹 Workers & Ponds
  Future<List<dynamic>> getAllWorkers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/workers/approved'),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch workers');
  }

  Future<List<dynamic>> getAllPonds() async {
    final response = await http.get(Uri.parse('$baseUrl/ponds'));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return (body is Map && body['data'] != null) ? body['data'] : body;
    }
    throw Exception('Failed to fetch ponds');
  }

  Future<List<dynamic>> getNets() async {
    final response = await http.get(Uri.parse('$baseUrl/nets'));
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch nets');
  }

  // 🔹 Stock Requests (Worker -> Admin)
  Future<void> requestStock({
    required int pondId,
    required int userId,
    required String species,
    required int quantity,
    String? note,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/stock-requests'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'pond_id': pondId,
        'user_id': userId,
        'species': species,
        'quantity': quantity,
        if (note != null) 'note': note,
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create stock request');
    }
  }

  Future<List<StockRequest>> getStockRequests() async {
    final response = await http.get(Uri.parse('$baseUrl/stock-requests'));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      List data = (body is Map && body['data'] != null) ? body['data'] : body;
      return data.map<StockRequest>((j) => StockRequest.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch stock requests');
  }

  Future<void> approveStockRequest(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/stock-requests/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': 'approved'}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to approve stock request');
    }
  }

  Future<void> rejectStockRequest(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/stock-requests/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to reject stock request');
    }
  }

  // 🔹 Transfer Requests (Worker -> Admin)
  Future<void> createTransferRequest({
    required int fromUserId,
    required int toUserId,
    required int fromNetId,
    required int toNetId,
    required String species,
    required int quantity,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transfer-requests'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'from_user_id': fromUserId,
        'to_user_id': toUserId,
        'from_net_id': fromNetId,
        'to_net_id': toNetId,
        'species': species,
        'quantity': quantity,
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create transfer request');
    }
  }

  Future<List<TransferRequest>> getTransferRequests() async {
    final response = await http.get(Uri.parse('$baseUrl/transfer-requests'));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      List data = (body is Map && body['data'] != null) ? body['data'] : body;
      return data
          .map<TransferRequest>((j) => TransferRequest.fromJson(j))
          .toList();
    }
    throw Exception('Failed to fetch transfer requests');
  }

  Future<void> approveTransferRequest(int id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/transfer-requests/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': 'approved'}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to approve transfer request');
    }
  }

  Future<void> rejectTransferRequest(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/transfer-requests/$id'),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to reject transfer request');
    }
  }

  // 🔹 Stocking Logs
  Future<List<StockingLog>> getStockingLogs({
    required int pondId,
    int? userId,
  }) async {
    final url = userId == null
        ? '$baseUrl/stocking-logs?pond_id=$pondId'
        : '$baseUrl/stocking-logs?pond_id=$pondId&user_id=$userId';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      List data = (body is Map && body['data'] != null) ? body['data'] : body;
      return data.map<StockingLog>((j) => StockingLog.fromJson(j)).toList();
    }
    throw Exception('Failed to fetch stocking logs');
  }
}
