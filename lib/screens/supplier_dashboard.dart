import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'package:milk_app/screens/supplier_milkEntry_screen.dart';
import 'package:milk_app/screens/supplier_payment_Screen.dart';

class SupplierDashboardScreen extends StatefulWidget {
  final String supplierUid;

  const SupplierDashboardScreen({super.key, required this.supplierUid});

  @override
  State<SupplierDashboardScreen> createState() =>
      _SupplierDashboardScreenState();
}

class _SupplierDashboardScreenState extends State<SupplierDashboardScreen> {
  int totalMilk = 0;
  double earnings = 0;
  int pendingEntries = 0;
  int approvedEntries = 0;
  double pendingPayment = 0;
  double paidPayment = 0;

  final Color primaryColor = Colors.deepPurple;

  @override
  void initState() {
    super.initState();
    calculateDashboardData();
  }

  Future<void> calculateDashboardData() async {
    try {
      // 🥛 Milk entries (approved)
      var milkSnapshot = await FirebaseFirestore.instance
          .collection("milk_entries")
          .where("supplierId", isEqualTo: widget.supplierUid)
          .where("status", isEqualTo: "approved")
          .get();

      int milk = 0;
      double earn = 0;
      int pending = 0;
      int approved = 0;
      double totalApprovedAmount = 0;

      for (var doc in milkSnapshot.docs) {
        var data = doc.data();
        milk += (data["quantity"] as num? ?? 0).toInt();
        earn += (data["total"] ?? 0).toDouble();
        approved++;
        totalApprovedAmount += (data["total"] ?? 0).toDouble();
      }

      // Pending entries
      var pendingSnapshot = await FirebaseFirestore.instance
          .collection("milk_entries")
          .where("supplierId", isEqualTo: widget.supplierUid)
          .where("status", isEqualTo: "pending")
          .get();
      pending = pendingSnapshot.docs.length;

      // Paid payments
      double totalPaidAmount = 0;
      var paidSnapshot = await FirebaseFirestore.instance
          .collection("payments")
          .where("supplierId", isEqualTo: widget.supplierUid)
          .where("status", isEqualTo: "accepted")
          .get();

      for (var doc in paidSnapshot.docs) {
        totalPaidAmount += (doc["amount"] ?? 0).toDouble();
      }

      if (!mounted) return;
      setState(() {
        totalMilk = milk;
        earnings = earn;
        pendingEntries = pending;
        approvedEntries = approved;
        pendingPayment = totalApprovedAmount - totalPaidAmount;
        paidPayment = totalPaidAmount;
      });
    } catch (e) {
      print("Error calculating dashboard data: $e");
    }
  }

  Widget buildStatCard(String title, String value, IconData icon, Color color) {
    return SizedBox(
      width: 175,
      height: 150,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color.withOpacity(0.9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 5, left: 15),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
        ),
      ),
    );
  }

  Widget buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return SizedBox(
      height: 80,
      width: 160,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 22, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Supplier Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 6,
      ),
      body: RefreshIndicator(
        onRefresh: calculateDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          child: Column(
            children: [
              buildSectionTitle("Entries Stats"),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 13,
                runSpacing: 10,
                children: [
                  buildStatCard(
                    "Total Milk",
                    "$totalMilk L",
                    Icons.local_drink,
                    Colors.teal,
                  ),
                  buildStatCard(
                    "Payments",
                    "Rs ${earnings.toStringAsFixed(2)}",
                    Icons.account_balance_wallet,
                    Colors.green,
                  ),
                  buildStatCard(
                    "Pending Entries",
                    "$pendingEntries",
                    Icons.pending_actions,
                    Colors.orange,
                  ),
                  buildStatCard(
                    "Approved Entries",
                    "$approvedEntries",
                    Icons.check_circle,
                    Colors.blue,
                  ),
                  const SizedBox(height: 20),
                  buildSectionTitle("Payment Stats"),
                  buildStatCard(
                    "Pending amount",
                    "Rs ${pendingPayment.toStringAsFixed(2)}",
                    Icons.account_balance_wallet_rounded,
                    Colors.redAccent,
                  ),
                  buildStatCard(
                    "Paid amount",
                    "Rs ${paidPayment.toStringAsFixed(2)}",
                    Icons.payment,
                    Colors.blueAccent,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              buildSectionTitle("Quick Action"),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  buildActionButton(
                    label: "Milk Entry",
                    icon: Icons.add,
                    onTap: () => Get.to(
                      () => AddMilkEntryScreen(supplierUid: widget.supplierUid),
                    ),
                    color: Colors.deepPurple,
                  ),
                  buildActionButton(
                    label: "View Payments",
                    icon: Icons.payment,
                    onTap: () => Get.to(
                      () => SupplierPaymentScreen(
                        supplierUid: widget.supplierUid,
                      ),
                    ),
                    color: Colors.blue,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
