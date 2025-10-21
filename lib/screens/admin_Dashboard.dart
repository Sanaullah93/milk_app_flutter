import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'admin_paymentScreen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int totalMilk = 0;
  double earnings = 0;
  int pendingEntries = 0;
  int approvedEntries = 0;
  double pendingPayment = 0;
  double paidPayment = 0;

  List suppliers = [];
  bool isLoadingSuppliers = true;
  String? selectedSupplierId;
  String? selectedSupplierName;

  final Color primaryColor = Colors.deepPurple;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
    loadSuppliers();
  }

  void fetchDashboardData() {
    FirebaseFirestore.instance.collection("milk_entries").snapshots().listen((
      snapshot,
    ) async {
      int milk = 0;
      double earn = 0.0;
      int pending = 0;
      int approved = 0;
      double pendingPay = 0.0;

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        String status = data["status"] ?? "";

        if (status == "approved") {
          milk += (data["quantity"] ?? 0) is num
              ? (data["quantity"] as num).toInt()
              : 0;
          earn += (data["total"] ?? 0) is num
              ? (data["total"] as num).toDouble()
              : 0.0;
          approved++;
          pendingPay += (data["total"] ?? 0) is num
              ? (data["total"] as num).toDouble()
              : 0.0;
        } else if (status == "pending") {
          pending++;
        }
      }

      double paid = 0.0;
      try {
        var paymentSnapshot = await FirebaseFirestore.instance
            .collection("payments")
            .where("status", isEqualTo: "accepted")
            .get();

        for (var p in paymentSnapshot.docs) {
          var paymentData = p.data() as Map<String, dynamic>;
          paid += paymentData["amount"] is num
              ? (paymentData["amount"] as num).toDouble()
              : 0.0;
        }
      } catch (e) {
        print("Error fetching payments: $e");
      }

      if (mounted) {
        setState(() {
          totalMilk = milk;
          earnings = earn;
          pendingEntries = pending;
          approvedEntries = approved;
          pendingPayment = pendingPay - paid;
          paidPayment = paid;
        });
      }
    });
  }

  void loadSuppliers() async {
    try {
      var snapshot = await FirebaseFirestore.instance.collection("users").get();

      setState(() {
        suppliers = snapshot.docs.map((doc) {
          var data = doc.data();
          data["id"] = doc.id;
          return data;
        }).toList();
        isLoadingSuppliers = false;
      });
    } catch (e) {
      print("Error loading suppliers: $e");
      setState(() {
        isLoadingSuppliers = false;
      });
    }
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8, left: 10),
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

  Widget buildStatCardWithWidth(
    String title,
    String value,
    IconData icon,
    Color color,
    double width,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 5,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color.withOpacity(0.95)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 30, color: Colors.white),
            const SizedBox(height: 10),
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
    );
  }

  Widget buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 22, color: Colors.white),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 25),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
        shadowColor: Colors.black54,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 6,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = (constraints.maxWidth / 2) - 18;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildSectionTitle("Entries Stats"),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        buildStatCardWithWidth(
                          "Total Milk",
                          "$totalMilk Liters",
                          Icons.local_drink,
                          Colors.teal,
                          cardWidth,
                        ),
                        buildStatCardWithWidth(
                          "Earnings",
                          "Rs $earnings",
                          Icons.attach_money,
                          Colors.green,
                          cardWidth,
                        ),
                        buildStatCardWithWidth(
                          "Pending Entries",
                          "$pendingEntries",
                          Icons.pending_actions,
                          Colors.orange,
                          cardWidth,
                        ),
                        buildStatCardWithWidth(
                          "Approved Entries",
                          "$approvedEntries",
                          Icons.check_circle,
                          Colors.blue,
                          cardWidth,
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    buildSectionTitle("Payment Stats"),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        buildStatCardWithWidth(
                          "Pending amount",
                          "Rs $pendingPayment",
                          Icons.money_off,
                          Colors.redAccent,
                          cardWidth,
                        ),
                        buildStatCardWithWidth(
                          "Paid amount",
                          "Rs $paidPayment",
                          Icons.payment,
                          Colors.blueAccent,
                          cardWidth,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 40),
            Center(
              child: buildActionButton(
                label: "Manage Payments",
                icon: Icons.payment,
                onTap: () {
                  selectedSupplierId = suppliers
                      .where(
                        (test) =>
                            test["role"].toString().toLowerCase() == "supplier",
                      )
                      .toList()
                      .first["id"];
                  selectedSupplierName = suppliers
                      .where(
                        (test) =>
                            test["role"].toString().toLowerCase() == "supplier",
                      )
                      .toList()
                      .first["name"];
                  if (selectedSupplierId == null) {
                    Get.snackbar(
                      "Error",
                      "Please select a supplier first",
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                    return;
                  }
                  Get.to(
                    AdminPaymentsScreen(
                      supplierUid: selectedSupplierId!,
                      supplierName: selectedSupplierName!,
                    ),
                  );
                },
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
