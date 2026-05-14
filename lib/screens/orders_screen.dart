import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String selectedStatus = "all";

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
        ),
        title: const Text(
          "الطلبات",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ================= FILTER =================
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                filterButton("all", "الكل"),
                filterButton("pending", "قيد المراجعة"),
                filterButton("accepted", "مقبول"),
                filterButton("rejected", "مرفوض"),
              ],
            ),
          ),

          // ================= ORDERS LIST =================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .orderBy('created_at', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var orders = snapshot.data!.docs;

                // فلترة الحالة
                if (selectedStatus != "all") {
                  orders = orders.where((order) {
                    return order['status'] == selectedStatus;
                  }).toList();
                }

                if (orders.isEmpty) {
                  return const Center(child: Text("لا توجد طلبات"));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];

                    List items =
                        (order.data() as Map<String, dynamic>)['items'] ?? [];

                    return Card(
                      margin: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ExpansionTile(
                        title: Text(
                          "الإجمالي: ${order['total']} ريال",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("الحالة: ${order['status']}"),
                            Text(
                                "العميل: ${order['customerName'] ?? 'غير معروف'}"),
                            Text(
                                "العنوان: ${order['customerAddress'] ?? 'غير معروف'}"),
                          ],
                        ),
                        children: [
                          // ================= ITEMS =================
                          ...items.map((item) {
                            return ListTile(
                              leading: Image.network(
                                item['image'],
                                width: 55,
                                height: 55,
                                fit: BoxFit.cover,
                              ),
                              title: Text(item['name']),
                              subtitle: Text("الكمية: ${item['quantity']}"),
                              trailing: Text("${item['price']} ريال"),
                            );
                          }),

                          const SizedBox(height: 10),

                          // ================= ACTIONS =================
                          if (order['status'] == "pending")
                            // ================= ACTIONS =================
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  onPressed: () async {
                                    await FirebaseFirestore.instance
                                        .collection('orders')
                                        .doc(order.id)
                                        .update({
                                      "status": "accepted",
                                    });
                                  },
                                  child: const Text("قبول"),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () async {
                                    await FirebaseFirestore.instance
                                        .collection('orders')
                                        .doc(order.id)
                                        .update({
                                      "status": "rejected",
                                    });
                                  },
                                  child: const Text("رفض"),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey,
                                  ),
                                  onPressed: () async {
                                    await FirebaseFirestore.instance
                                        .collection('orders')
                                        .doc(order.id)
                                        .delete();
                                  },
                                  child: const Text("حذف"),
                                ),
                              ],
                            ),

                          const SizedBox(height: 15),
                        ],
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

  // ================= FILTER BUTTON =================
  Widget filterButton(String value, String label) {
    bool isSelected = selectedStatus == value;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isSelected ? const Color(0xff5B2EFF) : Colors.grey[300],
      ),
      onPressed: () {
        setState(() {
          selectedStatus = value;
        });
      },
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontSize: 12,
        ),
      ),
    );
  }
}
