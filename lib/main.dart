import 'package:flutter/material.dart';

void main() {
  runApp(const ProductBillingApp());
}

class ProductBillingApp extends StatefulWidget {
  const ProductBillingApp({super.key});

  @override
  State<ProductBillingApp> createState() => _ProductBillingAppState();
}

class _ProductBillingAppState extends State<ProductBillingApp> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController();

  List<Map<String, dynamic>> products = [];
  double totalBeforeGST = 0;
  double gstAmount = 0;
  double finalAmount = 0;
  String highestProduct = "";

  void _addProduct() {
    if (_formKey.currentState!.validate()) {
      String name = _nameController.text;
      double price = double.parse(_priceController.text);
      int qty = int.parse(_qtyController.text);
      double subtotal = price * qty;

      setState(() {
        products.add({
          "name": name,
          "price": price,
          "qty": qty,
          "subtotal": subtotal,
        });

        // Clear Fields
        _nameController.clear();
        _priceController.clear();
        _qtyController.clear();

        _calculateBill();
      });
    }
  }

  void _calculateBill() {
    totalBeforeGST = 0;
    highestProduct = "";
    double highestPrice = 0;

    for (var p in products) {
      totalBeforeGST += p["subtotal"];

      if (p["price"] > highestPrice) {
        highestPrice = p["price"];
        highestProduct = p["name"];
      }
    }

    if (totalBeforeGST > 1000) {
      gstAmount = totalBeforeGST * 0.05;
    } else {
      gstAmount = 0;
    }

    finalAmount = totalBeforeGST + gstAmount;
    setState(() {});
  }

  void _reset() {
    setState(() {
      products.clear();
      totalBeforeGST = 0;
      gstAmount = 0;
      finalAmount = 0;
      highestProduct = "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Product Billing System"),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Product Name",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Enter product name" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(
                    labelText: "Product Price",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) return "Enter price";
                    if (double.tryParse(value) == null ||
                        double.parse(value) <= 0) {
                      return "Enter valid price";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _qtyController,
                  decoration: const InputDecoration(
                    labelText: "Quantity",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) return "Enter quantity";
                    if (int.tryParse(value) == null ||
                        int.parse(value) <= 0) {
                      return "Enter valid quantity";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _addProduct,
                  child: const Text("Add Product"),
                ),
                const SizedBox(height: 20),

                /// PRODUCT LIST
                ...products.map((p) {
                  return ListTile(
                    title: Text("${p['name']} (₹${p['price']}) × ${p['qty']}"),
                    subtitle: Text("Subtotal: ₹${p['subtotal']}"),
                  );
                }).toList(),

                const Divider(thickness: 2),

                Text("Total Before GST: ₹$totalBeforeGST",
                    style: const TextStyle(fontSize: 18)),
                Text("GST (5% if > ₹1000): ₹$gstAmount",
                    style: const TextStyle(fontSize: 18)),
                Text("Final Amount: ₹$finalAmount",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                if (highestProduct.isNotEmpty)
                  Text(
                    "Highest Price Product: $highestProduct",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                const SizedBox(height: 12),

                ElevatedButton(
                  onPressed: _reset,
                  child: const Text("Reset"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
