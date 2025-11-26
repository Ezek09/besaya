// lib/screens/assign_pond_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/assignment_model.dart';
import '../models/stocking_log_model.dart';
import '../provider/assignment_provider.dart';
import '../services/api_service.dart';

class AssignPondScreen extends StatefulWidget {
  final int workerId;
  const AssignPondScreen({Key? key, required this.workerId}) : super(key: key);

  @override
  State<AssignPondScreen> createState() => _AssignPondScreenState();
}

class _AssignPondScreenState extends State<AssignPondScreen> {
  bool loading = true;
  final ApiService apiService = ApiService();
  List<dynamic> workers = [];
  List<dynamic> nets = [];

  @override
  void initState() {
    super.initState();
    _loadAssignments();
    _loadHelpers();
  }

  Future<void> _loadHelpers() async {
    try {
      workers = await apiService.getAllWorkers();
      nets = await apiService.getNets();
    } catch (_) {
      // ignore errors for helpers
    }
  }

  Future<void> _loadAssignments() async {
    setState(() => loading = true);
    try {
      final provider = Provider.of<AssignmentProvider>(context, listen: false);
      await provider.fetchAssignments(widget.workerId);
      await provider.refreshStockingTotals(widget.workerId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading assigned ponds: $e')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void _showRequestStockDialog(Assignment assignment) {
    final speciesController = TextEditingController();
    final quantityController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Request Stocks'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: speciesController,
                decoration: const InputDecoration(labelText: 'Species'),
              ),
              TextFormField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final species = speciesController.text.trim();
              final quantity = int.tryParse(quantityController.text) ?? 0;
              final note = noteController.text.trim().isEmpty
                  ? null
                  : noteController.text.trim();

              if (species.isEmpty || quantity <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid species or quantity')),
                );
                return;
              }

              final provider = Provider.of<AssignmentProvider>(
                context,
                listen: false,
              );

              try {
                await provider.requestStock(
                  pondId: assignment.pond!.id,
                  userId: widget.workerId,
                  species: species,
                  quantity: quantity,
                  note: note,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stock request sent')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to send request: $e')),
                );
              }
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  void _showTransferRequestDialog(Assignment assignment) {
    final speciesController = TextEditingController();
    final quantityController = TextEditingController();
    int? selectedToWorker;
    int? selectedFromNet;
    int? selectedToNet;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setStateDialog) {
          return AlertDialog(
            title: const Text('Request Transfer'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Transfer To (Worker)',
                    ),
                    items: workers.map<DropdownMenuItem<int>>((w) {
                      return DropdownMenuItem<int>(
                        value: w['id'],
                        child: Text(
                          w['fullname'] ?? w['username'] ?? 'Worker ${w['id']}',
                        ),
                      );
                    }).toList(),
                    onChanged: (v) =>
                        setStateDialog(() => selectedToWorker = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'From Net (source)',
                    ),
                    items: nets
                        .where((n) => n['pond_id'] == assignment.pond!.id)
                        .map<DropdownMenuItem<int>>((n) {
                          return DropdownMenuItem<int>(
                            value: n['id'],
                            child: Text(n['identifier'] ?? 'Net ${n['id']}'),
                          );
                        })
                        .toList(),
                    onChanged: (v) => setStateDialog(() => selectedFromNet = v),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'To Net (target)',
                    ),
                    items: nets.map<DropdownMenuItem<int>>((n) {
                      return DropdownMenuItem<int>(
                        value: n['id'],
                        child: Text(
                          '${n['identifier'] ?? 'Net ${n['id']}'} (Pond ${n['pond_id']})',
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => setStateDialog(() => selectedToNet = v),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: speciesController,
                    decoration: const InputDecoration(labelText: 'Species'),
                  ),
                  TextFormField(
                    controller: quantityController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final species = speciesController.text.trim();
                  final quantity = int.tryParse(quantityController.text) ?? 0;

                  if (selectedToWorker == null ||
                      selectedFromNet == null ||
                      selectedToNet == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select target worker and nets'),
                      ),
                    );
                    return;
                  }
                  if (species.isEmpty || quantity <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invalid species/quantity')),
                    );
                    return;
                  }

                  final provider = Provider.of<AssignmentProvider>(
                    context,
                    listen: false,
                  );
                  try {
                    await provider.requestTransfer(
                      fromUserId: widget.workerId,
                      toUserId: selectedToWorker!,
                      fromNetId: selectedFromNet!,
                      toNetId: selectedToNet!,
                      species: species,
                      quantity: quantity,
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Transfer request sent')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to send transfer request: $e'),
                      ),
                    );
                  }
                },
                child: const Text('Send Request'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AssignmentProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Assigned Ponds'), centerTitle: true),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : provider.assignments.isEmpty
          ? const Center(
              child: Text(
                "No ponds are assigned to you yet.",
                textAlign: TextAlign.center,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadAssignments,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.assignments.length,
                itemBuilder: (context, i) {
                  final assign = provider.assignments[i];
                  final pond = assign.pond;
                  if (pond == null) return const SizedBox();

                  final totalFish =
                      assign.currentFish?.fold<int>(
                        0,
                        (s, f) => s + f.quantity,
                      ) ??
                      0;

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pond.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text("Type: ${pond.type}"),
                          Text("Category: ${pond.category}"),
                          if (pond.location != null)
                            Text("Location: ${pond.location}"),
                          const SizedBox(height: 10),
                          Text(
                            "Fish/Stocks: $totalFish",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _showRequestStockDialog(assign),
                                  child: const Text('Request Stocks'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _showTransferRequestDialog(assign),
                                  child: const Text('Request Transfer'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
