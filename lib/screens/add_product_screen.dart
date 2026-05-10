import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductScreen extends StatefulWidget {
  final String? productId;
  final Map<String, dynamic>? oldData;

  const AddProductScreen({
    super.key,
    this.productId,
    this.oldData,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final imageController = TextEditingController();

  String selectedCategory = "الكل";
  bool isLoading = false;

  // ================= INIT EDIT DATA =================
  @override
  void initState() {
    super.initState();

    if (widget.oldData != null) {
      nameController.text = widget.oldData!['name'] ?? '';
      priceController.text = widget.oldData!['price'].toString();
      descriptionController.text = widget.oldData!['description'] ?? '';
      imageController.text = widget.oldData!['image'] ?? '';
      selectedCategory = widget.oldData!['category'] ?? "الكل";
    }
  }

  // ================= SAVE PRODUCT =================
  Future<void> uploadProduct() async {
    String name = nameController.text.trim();
    String price = priceController.text.trim();
    String description = descriptionController.text.trim();
    String imageUrl = imageController.text.trim();

    if (name.isEmpty ||
        price.isEmpty ||
        description.isEmpty ||
        imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("أكملي جميع البيانات")),
      );
      return;
    }

    try {
      setState(() => isLoading = true);

      final data = {
        "name": name,
        "price": double.parse(price),
        "description": description,
        "image": imageUrl,
        "category": selectedCategory,
        "created_at": DateTime.now(),
      };

      if (widget.productId == null) {
        // ➜ إضافة منتج جديد
        await FirebaseFirestore.instance.collection('products').add(data);
      } else {
        // ➜ تعديل منتج
        await FirebaseFirestore.instance
            .collection('products')
            .doc(widget.productId)
            .update(data);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم الحفظ بنجاح")),
      );

      // تنظيف فقط عند الإضافة
      if (widget.productId == null) {
        nameController.clear();
        priceController.clear();
        descriptionController.clear();
        imageController.clear();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() => isLoading = false);
  }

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
          child: Container(),
        ),
        title: const Text(
          " اضافة منتج",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ================= IMAGE PREVIEW =================
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.grey[200],
                image: imageController.text.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(imageController.text),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              // child: imageController.text.isEmpty
              // ? const Center(
              //     child: Text(" images url حطي رابط الصورة هنا  في حقل  "),
              //   )
              // : null,
            ),

            const SizedBox(height: 20),

            // ================= IMAGE URL =================

            TextField(
              controller: imageController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                labelText: "Image URL",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            // TextField(
            //   controller: imageController,
            //   decoration: InputDecoration(
            //     labelText: "Image URL",
            //     border: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(15),
            //     ),
            //   ),
            // ),

            const SizedBox(height: 20),

            // ================= NAME =================
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Product Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= PRICE =================
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Price",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= DESCRIPTION =================
            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ================= CATEGORY =================
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: InputDecoration(
                labelText: "Select Category",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              items: ["الكل", "عناية", "باقة ورد", "سناك"]
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            // ================= BUTTON =================
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff5B2EFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: isLoading ? null : uploadProduct,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        widget.productId == null
                            ? "Add Product"
                            : "Update Product",
                        style:
                            const TextStyle(fontSize: 18, color: Colors.black),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
