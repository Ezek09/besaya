import 'package:flutter/material.dart';
import '../models/stock_request_model.dart';
import '../models/transfer_request_model.dart';
import '../services/api_service.dart';

class RequestProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  // Stock Requests
  List<StockRequest> stockRequests = [];
  bool stockLoading = false;

  // Transfer Requests
  List<TransferRequest> transferRequests = [];
  bool transferLoading = false;

  // 🔹 Fetch Stock Requests (Admin)
  Future<void> fetchStockRequests() async {
    stockLoading = true;
    notifyListeners();
    try {
      stockRequests = await _api.getStockRequests();
    } catch (e) {
      stockRequests = [];
      rethrow;
    } finally {
      stockLoading = false;
      notifyListeners();
    }
  }

  // 🔹 Approve Stock Request
  Future<void> approveStockRequest(int id) async {
    try {
      await _api.approveStockRequest(id);
      stockRequests.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 🔹 Reject Stock Request
  Future<void> rejectStockRequest(int id) async {
    try {
      await _api.rejectStockRequest(id);
      stockRequests.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 🔹 Fetch Transfer Requests (Admin)
  Future<void> fetchTransferRequests() async {
    transferLoading = true;
    notifyListeners();
    try {
      transferRequests = await _api.getTransferRequests();
    } catch (e) {
      transferRequests = [];
      rethrow;
    } finally {
      transferLoading = false;
      notifyListeners();
    }
  }

  // 🔹 Approve Transfer Request
  Future<void> approveTransferRequest(int id) async {
    try {
      await _api.approveTransferRequest(id);
      transferRequests.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 🔹 Reject Transfer Request
  Future<void> rejectTransferRequest(int id) async {
    try {
      await _api.rejectTransferRequest(id);
      transferRequests.removeWhere((r) => r.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}
