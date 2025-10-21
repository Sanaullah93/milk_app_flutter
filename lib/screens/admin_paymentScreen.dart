import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPaymentsScreen extends StatefulWidget {
  final String supplierUid;
  final String supplierName;

  const AdminPaymentsScreen({
    super.key,
    required this.supplierUid,
    required this.supplierName,
  });

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  double pendingPayment = 0.0;
  double paidPayment = 0.0;
  TextEditingController amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    calculatePayments();
  }

  void calculatePayments() async {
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

    setState(() {
      pendingPayment = totalApprovedAmount - totalPaidAmount;
      paidPayment = totalPaidAmount;
    });
  }

  Future<void> addPayment() async {
    if (amountController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter amount")));
      return;
    }

    double amount = double.tryParse(amountController.text) ?? 0;

    await FirebaseFirestore.instance.collection("payments").add({
      "supplierId": widget.supplierUid,
      "supplierName": widget.supplierName,
      "amount": amount,
      "status": "pending",
      "timestamp": FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment of Rs $amount added successfully ✅")),
    );

    amountController.clear();
    calculatePayments();
  }

  Widget buildPaymentCard(String title, double amount, Color color) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 5,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color.withOpacity(0.9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Rs ${amount.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 22,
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

  Widget buildPaymentHistory() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("payments")
          .where("supplierId", isEqualTo: widget.supplierUid)
          .orderBy("timestamp", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();

        var payments = snapshot.data!.docs;
        if (payments.isEmpty) {
          return const Center(
            child: Text(
              "No payments yet 💸",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          itemBuilder: (context, index) {
            var data = payments[index].data() as Map<String, dynamic>;
            String status = data["status"] ?? "pending";
            Color color = status == "accepted"
                ? Colors.green
                : status == "rejected"
                ? Colors.red
                : Colors.orange;

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.2),
                  child: Icon(Icons.payment, color: color),
                ),
                title: Text(
                  "Rs ${data["amount"] ?? 0}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("Status: ${status.toUpperCase()}"),
                trailing: Text(
                  data["supplierName"] ?? "Unknown",
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Colors.deepPurple;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Admin Payments",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
        elevation: 6,
      ),
      body: RefreshIndicator(
        onRefresh: () async => calculatePayments(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  buildPaymentCard(
                    "Pending Payments",
                    pendingPayment,
                    Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  buildPaymentCard("Paid Payments", paidPayment, Colors.green),
                ],
              ),
              const SizedBox(height: 25),
              const Text(
                "Add New Payment",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Enter Amount",
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: addPayment,
                icon: const Icon(Icons.add),
                label: const Text(
                  "Send Payment    ",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 24,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                "Payment History",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              buildPaymentHistory(),
            ],
          ),
        ),
      ),
    );
  }
}
