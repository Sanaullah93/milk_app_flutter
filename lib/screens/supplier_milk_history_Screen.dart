import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SupplierMilkHistoryScreen extends StatefulWidget {
  final String supplierUid;
  const SupplierMilkHistoryScreen({super.key, required this.supplierUid});

  @override
  State<SupplierMilkHistoryScreen> createState() =>
      _SupplierMilkHistoryScreenState();
}

class _SupplierMilkHistoryScreenState extends State<SupplierMilkHistoryScreen> {
  double totalEarnings = 0;
  int totalMilk = 0;
  StreamSubscription<QuerySnapshot>? _milkSubscription;

  @override
  void initState() {
    super.initState();
    calculateSummary();
  }

  // 🧾 Calculate total milk and earnings
  Future<void> calculateSummary() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    // Cancel any previous subscription (safety)
    await _milkSubscription?.cancel();

    _milkSubscription = FirebaseFirestore.instance
        .collection("milk_entries")
        .where("supplierId", isEqualTo: uid)
        .where("status", isEqualTo: "approved")
        .snapshots()
        .listen((snapshot) {
          double earnings = 0;
          int milk = 0;

          for (var doc in snapshot.docs) {
            var data = doc.data() as Map<String, dynamic>;
            earnings += (data["total"] ?? 0).toDouble();
            milk += (data["quantity"] as num? ?? 0).toInt();
          }

          // ✅ Safe setState
          if (!mounted) return;
          setState(() {
            totalEarnings = earnings;
            totalMilk = milk;
          });
        });
  }

  @override
  void dispose() {
    _milkSubscription?.cancel(); // cancel stream when screen closes
    super.dispose();
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return Colors.green;
      case "pending":
        return Colors.orange;
      case "rejected":
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "approved":
        return Icons.check_circle;
      case "pending":
        return Icons.pending;
      case "rejected":
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  final Color primaryColor = Colors.deepPurple;
  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text(
          "History",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 6,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          // 🧾 Summary Card
          Card(
            elevation: 5,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const Text(
                        "Total Milk",
                        style: TextStyle(fontSize: 15, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$totalMilk L",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(width: 1, height: 40, color: Colors.grey[300]),
                  Column(
                    children: [
                      const Text(
                        "Total Earnings",
                        style: TextStyle(fontSize: 15, color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Rs. ${totalEarnings.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // 📋 Milk Entries List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("milk_entries")
                  .where("supplierId", isEqualTo: uid)
                  .orderBy("createdAt", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.indigo),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No milk entries found yet.",
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  );
                }

                final entries = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    var entry = entries[index].data() as Map<String, dynamic>;
                    String status = entry["status"] ?? "-";
                    Color statusColor = getStatusColor(status);
                    IconData statusIcon = getStatusIcon(status);

                    DateTime? date;
                    if (entry["createdAt"] is Timestamp) {
                      date = (entry["createdAt"] as Timestamp).toDate();
                    }
                    String formattedDate = date != null
                        ? DateFormat('dd MMM yyyy, hh:mm a').format(date)
                        : "-";

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: statusColor.withOpacity(0.2),
                          radius: 28,
                          child: Icon(statusIcon, color: statusColor, size: 28),
                        ),
                        title: Text(
                          "${entry["quantity"] ?? 0} L @ Rs ${entry["rate"] ?? 0}",
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text("Total: Rs ${entry["total"] ?? 0}"),
                            Text("Date: $formattedDate"),
                            const SizedBox(height: 6),
                            Text(
                              "Status: ${status.toUpperCase()}",
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 24),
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
