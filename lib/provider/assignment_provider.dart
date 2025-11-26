// lib/provider/assignment_provider.dart
import 'package:flutter/material.dart';
import '../models/assignment_model.dart';
import '../models/stocking_log_model.dart';
import '../services/api_service.dart';

class AssignmentProvider with ChangeNotifier {
  final ApiService apiService = ApiService();

  List<Assignment> _assignments = [];
  List<Assignment> get assignments => _assignments;

  bool _loading = false;
  bool get loading => _loading;

  Future<void> fetchAssignments(int userId) async {
    _loading = true;
    notifyListeners();
    try {
      _assignments = await apiService.getWorkerAssignments(userId);
      for (var a in _assignments) {
        a.currentFish ??= <StockingLog>[];
      }
    } catch (e) {
      debugPrint('Error fetching assignments: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> requestStock({
    required int pondId,
    required int userId,
    required String species,
    required int quantity,
    String? note,
  }) async {
    await apiService.requestStock(
      pondId: pondId,
      userId: userId,
      species: species,
      quantity: quantity,
      note: note,
    );
  }

  Future<void> requestTransfer({
    required int fromUserId,
    required int toUserId,
    required int fromNetId,
    required int toNetId,
    required String species,
    required int quantity,
  }) async {
    await apiService.createTransferRequest(
      fromUserId: fromUserId,
      toUserId: toUserId,
      fromNetId: fromNetId,
      toNetId: toNetId,
      species: species,
      quantity: quantity,
    );
  }

  Future<void> refreshStockingTotals(int workerId) async {
    for (var assign in _assignments) {
      if (assign.pond != null) {
        final logs = await apiService.getStockingLogs(pondId: assign.pond!.id);

        Map<String, int> speciesMap = {};
        for (var l in logs) {
          speciesMap[l.species] = (speciesMap[l.species] ?? 0) + l.quantity;
        }

        assign.currentFish = speciesMap.entries
            .map(
              (e) => StockingLog(
                id: null,
                pondId: assign.pond!.id,
                userId: null,
                species: e.key,
                quantity: e.value,
                actionType: 'stocking',
                actionDate: DateTime.now().toIso8601String(),
                net: null,
              ),
            )
            .toList();
      }
    }
    notifyListeners();
  }
}
