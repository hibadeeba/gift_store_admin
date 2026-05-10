import 'package:flutter/material.dart';
import 'package:gift_store_admin/screens/add_product_screen.dart';
import 'package:gift_store_admin/screens/dashboard_screen.dart';
import 'package:gift_store_admin/screens/orders_screen.dart';
import 'package:gift_store_admin/screens/products_screen.dart';

class CustomButtomNV extends StatefulWidget {
  const CustomButtomNV({super.key});

  @override
  State<CustomButtomNV> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<CustomButtomNV> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    const DashboardScreen(),
    const AddProductScreen(),
    const ProductsScreen(),
    const OrdersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ================= SIDEBAR =================
          Container(
            width: 90,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/background.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              color: Colors.black.withOpacity(0.2),
              child: NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.transparent,
                selectedIconTheme: const IconThemeData(color: Colors.white),
                unselectedIconTheme: const IconThemeData(color: Colors.white70),
                selectedLabelTextStyle: const TextStyle(color: Colors.white),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home),
                    label: Text("الرئيسية"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.inventory_2),
                    label: Text("اضافة منتج"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.receipt_long),
                    label: Text("المنتجات"),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.receipt_long),
                    label: Text("الطلبات"),
                  ),
                ],
              ),
            ),
          ),

          // ================= CONTENT =================
          Expanded(
            child: pages[selectedIndex],
          ),
        ],
      ),
    );
  }
}
