import 'package:flutter/material.dart';

import 'customer_withdraw_page.dart';
import 'customer_transaction_history.dart';

class CustomerDashboard extends StatefulWidget {
  final Map customer;

  const CustomerDashboard({super.key, required this.customer});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  // current customer data
  late Map customer;

  @override
  void initState() {
    super.initState();

    customer = widget.customer;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xff0A2F35),
        foregroundColor: Colors.white,
        title: const Text(
          "My Wallet",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // customer info
            customerHeader(),

            const SizedBox(height: 20),

            // wallet
            balanceCard(),

            const SizedBox(height: 25),

            const Text(
              "Quick Services",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: serviceCard(
                    context,
                    Icons.money_off,
                    "Withdraw",
                    Colors.orange,

                    () async {
                      // open withdraw page
                      final updatedCustomer = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CustomerWithdrawPage(customer: customer),
                        ),
                      );

                      // update dashboard immediately
                      if (updatedCustomer != null) {
                        setState(() {
                          customer = updatedCustomer;
                        });
                      }
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: serviceCard(
                    context,
                    Icons.receipt_long,
                    "History",
                    Colors.blue,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CustomerTransactionHistory(customer: customer),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            profileCard(),
          ],
        ),
      ),
    );
  }

  // customer information
  Widget customerHeader() {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),

      child: Row(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: Color(0xff0A2F35),

            child: Icon(Icons.person, color: Colors.white, size: 35),
          ),

          const SizedBox(width: 15),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                customer['name'] ?? "Customer",

                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                customer['phone'] ?? "",

                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // wallet card
  Widget balanceCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff0A2F35), Color(0xff137177)],
        ),

        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            "M-Pesa Balance",

            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),

          const SizedBox(height: 10),

          Text(
            "TZS ${customer['mpesa_balance'] ?? 0}",

            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                "Airtime ${customer['airtime_balance'] ?? 0}",

                style: const TextStyle(color: Colors.white),
              ),

              Text(
                "Data ${customer['data_mb'] ?? 0} MB",

                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // service button
  Widget serviceCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),

        child: Column(
          children: [
            Icon(icon, color: color, size: 35),

            const SizedBox(height: 10),

            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // account details
  Widget profileCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            "Account Information",

            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 15),

          Text("Network Name : ${customer['network_name'] ?? ''}"),

          const SizedBox(height: 8),

          Text("Account Number : ${customer['phone'] ?? ''}"),
        ],
      ),
    );
  }
}
