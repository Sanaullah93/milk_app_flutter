import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SupplierPendingEntriesScreen extends StatefulWidget {
  final String supplierUid;

  const SupplierPendingEntriesScreen({super.key, required this.supplierUid});

  @override
  State<SupplierPendingEntriesScreen> createState() =>
      _SupplierPendingEntriesScreenState();
}

class _SupplierPendingEntriesScreenState
    extends State<SupplierPendingEntriesScreen> {
  double totalApprovedAmount = 0.0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    calculateApprovedTotal();
  }

  /// ✅ Ye function ab sirf approved entries ka total calculate karega
  Future<void> calculateApprovedTotal() async {
    setState(() => isLoading = true);

    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('milk_entries')
        .where('supplierId', isEqualTo: widget.supplierUid)
        .where('status', isEqualTo: 'approved')
        .get();

    double total = 0.0;
    for (var doc in snapshot.docs) {
      total += (doc['total'] as num).toDouble();
    }

    if (mounted) {
      setState(() {
        totalApprovedAmount = total;
        isLoading = false;
      });
    }
  }

  final Color primaryColor = Colors.deepPurple;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text(
          "Pending Entries",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 6,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          // ✅ Total Approved Amount Card
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Colors.green,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Approved Amount",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Rs. ${totalApprovedAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // 🧾 Pending Entries List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('milk_entries')
                  .where('supplierId', isEqualTo: widget.supplierUid)
                  .where('status', isEqualTo: 'pending')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.teal),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No pending entries yet.",
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  );
                }

                final entries = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    var entry = entries[index];
                    String date = entry['date'] ?? '-';
                    double quantity = (entry['quantity'] ?? 0).toDouble();
                    double rate = (entry['rate'] ?? 0).toDouble();
                    double total = (entry['total'] ?? 0).toDouble();

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange.shade100,
                          radius: 25,
                          child: const Icon(
                            Icons.pending_actions,
                            color: Colors.orange,
                          ),
                        ),
                        title: Text(
                          "Date: $date",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Quantity: $quantity L"),
                              Text("Rate: Rs. $rate"),
                              Text("Total: Rs. $total"),
                            ],
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
