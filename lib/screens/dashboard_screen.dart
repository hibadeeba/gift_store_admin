import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:fl_chart/fl_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('images/background.jpg'),
              fit: BoxFit.cover,
            ),
          ),

          // طبقة شفافة خفيفة عشان النص يبان
          child: Container(
            color: Colors.black.withOpacity(0.2),
          ),
        ),
        title: const Text(
          "لوحة التحكم",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              // ================= STATS ROW =================
              Row(
                children: [
                  // ================= CUSTOMERS =================
                  Expanded(
                    child: StreamBuilder(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .snapshots(),
                      builder: (context, snapshot) {
                        int count = snapshot.data?.docs.length ?? 0;

                        return buildCard(
                          "العملاء",
                          "$count",
                          Icons.people,
                          Colors.green,
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  // ================= ORDERS =================
                  Expanded(
                    child: StreamBuilder(
                      stream: FirebaseFirestore.instance
                          .collection('orders')
                          .snapshots(),
                      builder: (context, snapshot) {
                        int count = snapshot.data?.docs.length ?? 0;

                        return buildCard(
                          "الطلبات",
                          "$count",
                          Icons.shopping_bag,
                          Colors.blue,
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  // ================= SALES =================
                  Expanded(
                    child: StreamBuilder(
                      stream: FirebaseFirestore.instance
                          .collection('orders')
                          .where('status', isEqualTo: 'accepted')
                          .snapshots(),
                      builder: (context, snapshot) {
                        double total = 0;

                        if (snapshot.hasData) {
                          for (var doc in snapshot.data!.docs) {
                            total += (doc['total'] ?? 0).toDouble();
                          }
                        }

                        return buildCard(
                          "المبيعات",
                          "$total ريال",
                          Icons.monetization_on,
                          Colors.orange,
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ================= TITLE =================
              // const Text(
              //   "تحليل المبيعات",
              //   style: TextStyle(
              //     fontSize: 18,
              //     fontWeight: FontWeight.bold,
              //   ),
              // ),

              // const SizedBox(height: 10),

              // // ================= CHART =================
              // Container(
              //   height: 250,
              //   padding: const EdgeInsets.all(10),
              //   child: LineChart(
              //     LineChartData(
              //       gridData: FlGridData(show: false),
              //       titlesData: FlTitlesData(show: false),
              //       borderData: FlBorderData(show: false),
              //       lineBarsData: [
              //         LineChartBarData(
              //           isCurved: true,
              //           spots: const [
              //             FlSpot(1, 10),
              //             FlSpot(2, 15),
              //             FlSpot(3, 8),
              //             FlSpot(4, 20),
              //             FlSpot(5, 18),
              //           ],
              //           color: Color(0xff5B2EFF),
              //           barWidth: 3,
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= CARD WIDGET =================
  Widget buildCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(title),
        ],
      ),
    );
  }
}
