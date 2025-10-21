import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class SupplierPaymentScreen extends StatefulWidget {
  final String supplierUid;
  const SupplierPaymentScreen({super.key, required this.supplierUid});

  @override
  State<SupplierPaymentScreen> createState() => _SupplierPaymentScreenState();
}

class _SupplierPaymentScreenState extends State<SupplierPaymentScreen> {
  double pendingAmount = 0;
  double paidAmount = 0;

  @override
  void initState() {
    super.initState();
    getAmounts();
  }

  Future<void> getAmounts() async {
    double totalApprovedAmount = 0.0;
    double totalPaidAmount = 0.0;

    var approvedSnapshot = await FirebaseFirestore.instance
        .collection("milk_entries")
        .where("supplierId", isEqualTo: widget.supplierUid)
        .where("status", isEqualTo: "approved")
        .get();

    for (var doc in approvedSnapshot.docs) {
      totalApprovedAmount += (doc["total"] ?? 0).toDouble();
    }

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
      pendingAmount = totalApprovedAmount - totalPaidAmount;
      paidAmount = totalPaidAmount;
    });
  }

  Future<void> updatePaymentStatus(String docId, String newStatus) async {
    final docRef = FirebaseFirestore.instance.collection("payments").doc(docId);
    final paymentData = await docRef.get();

    if (!paymentData.exists) return;

    await docRef.update({"status": newStatus, "responseDate": DateTime.now()});
    getAmounts();

    Get.snackbar(
      "Success",
      "Payment $newStatus successfully!",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: newStatus == "accepted"
          ? Colors.green
          : Colors.redAccent,
      colorText: Colors.white,
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Card(
      // color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Rs ${amount.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  final Color primaryColor = Colors.deepPurple;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: primaryColor,
        title: const Text(
          "Supplier Payment",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 6,
      ),
      body: RefreshIndicator(
        onRefresh: getAmounts,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSummaryCard("Pending", pendingAmount, Colors.orange),
                  _buildSummaryCard("Paid", paidAmount, Colors.green),
                ],
              ),
              const SizedBox(height: 40),

              // Pending Payments
              const Text(
                "                     Pending Payments",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(thickness: 2),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("payments")
                    .where("supplierId", isEqualTo: widget.supplierUid)
                    .where("status", isEqualTo: "pending")
                    .orderBy("timestamp", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final payments = snapshot.data!.docs;
                  if (payments.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text(
                          "No pending payments found.",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: payments.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      DateTime date =
                          data["timestamp"]?.toDate() ?? DateTime.now();

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            "Amount: Rs ${data["amount"]}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            "Date: ${date.day}-${date.month}-${date.year}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  updatePaymentStatus(doc.id, "accepted");
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade600,
                                ),
                                child: const Text(
                                  "Accept",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  updatePaymentStatus(doc.id, "rejected");
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                ),
                                child: const Text(
                                  "Reject",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 100),

              // Payment History Section
              const Text(
                "                     Payment History",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(thickness: 1.2),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("payments")
                    .where("supplierId", isEqualTo: widget.supplierUid)
                    .where("status", isEqualTo: "accepted")
                    .orderBy("responseDate", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final history = snapshot.data!.docs;
                  if (history.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Text(
                          "No payment history found.",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final data =
                          history[index].data() as Map<String, dynamic>;
                      DateTime date =
                          data["responseDate"]?.toDate() ?? DateTime.now();

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Amount: Rs ${data["amount"]}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "Status: ${data["status"]}",
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "Date: ${date.day}-${date.month}-${date.year}",
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
