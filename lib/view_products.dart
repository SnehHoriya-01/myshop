import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add_products.dart';
import 'edit_products.dart';
import 'delete_products.dart';

class ViewProducts extends StatefulWidget {
  const ViewProducts({super.key});

  @override
  State<ViewProducts> createState() => _ViewProductsState();
}

class _ViewProductsState extends State<ViewProducts> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Products"),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search Product Name...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1976D2)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            searchController.clear();
                            searchQuery = "";
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                setState(() {
                  searchQuery = val.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: getdata(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error fetching data / No Internet"));
                }
                if (snapshot.hasData) {
                  dynamic data = snapshot.data;
                  List rawList = [];
                  if (data is List) {
                    rawList = data;
                  } else if (data is Map) {
                    if (data["data"] is List) {
                      rawList = data["data"];
                    } else if (data["products"] is List) {
                      rawList = data["products"];
                    } else if (data["result"] is List) {
                      rawList = data["result"];
                    }
                  }

                  List filteredList = rawList.where((item) {
                    String name = (item["pname"] ?? item["ProductName"] ?? item["name"] ?? "").toString().toLowerCase();
                    return name.contains(searchQuery);
                  }).toList();

                  if (filteredList.isEmpty) {
                    return const Center(
                      child: Text("No Products Found", style: TextStyle(fontSize: 16, color: Colors.grey)),
                    );
                  }

                  return ProductModel(list: filteredList);
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AddProduct()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Product"),
      ),
    );
  }

  Future<dynamic> getdata() async {
    var url = "https://shivaay.us.cc/Project2/view.php";
    var resp = await http.get(Uri.parse(url));
    var decoded = jsonDecode(resp.body);
    return decoded;
  }
}

class ProductModel extends StatelessWidget {
  final List list;

  const ProductModel({super.key, required this.list});

  String getValidImageUrl(String pimage) {
    if (pimage.isEmpty) return "";
    String cleanImage = pimage.trim();
    if (cleanImage.startsWith("http://") || cleanImage.startsWith("https://")) {
      return cleanImage;
    }
    String baseUrl = "https://shivaay.us.cc/Project2/";
    if (cleanImage.startsWith("/")) {
      return baseUrl + cleanImage.substring(1);
    }
    return baseUrl + cleanImage;
  }

  Widget _buildProductImage(String pimage) {
    String imageUrl = getValidImageUrl(pimage);

    if (imageUrl.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.green.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.shopping_bag, color: Colors.green, size: 32),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        imageUrl,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          if (!pimage.startsWith("http") && !pimage.startsWith("uploads/")) {
            String uploadsUrl = "https://shivaay.us.cc/Project2/uploads/$pimage";
            return Image.network(
              uploadsUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                width: 60,
                height: 60,
                color: Colors.orange.shade100,
                child: const Icon(Icons.shopping_bag, color: Colors.orange, size: 32),
              ),
            );
          }
          return Container(
            width: 60,
            height: 60,
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image, color: Colors.grey, size: 32),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemBuilder: (context, index) {
        var item = list[index];
        String pid = (item["id"] ?? item["ProductID"] ?? item["pid"] ?? "").toString();
        String pname = (item["pname"] ?? item["ProductName"] ?? item["name"] ?? "").toString();
        String dprice = (item["dprice"] ?? item["Price"] ?? item["pprice"] ?? "").toString();
        String fprice = (item["fprice"] ?? "").toString();
        String quantity = (item["quantity"] ?? item["Quantity"] ?? item["pqty"] ?? "").toString();
        String pimage = (item["pimage"] ?? item["image"] ?? item["p_image"] ?? "").toString();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                _buildProductImage(pimage),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pname,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF263238)),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (dprice.isNotEmpty)
                            Text(
                              "\$$dprice",
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          if (dprice.isNotEmpty) const SizedBox(width: 8),
                          if (fprice.isNotEmpty)
                            Text(
                              "\$$fprice",
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (quantity.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "Stock: $quantity",
                            style: const TextStyle(fontSize: 12, color: Color(0xFF1565C0), fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProduct(
                              pid: pid,
                              pname: pname,
                              dprice: dprice,
                              fprice: fprice,
                              quantity: quantity,
                              pimage: pimage,
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Delete Product"),
                            content: Text("Are you sure you want to delete '$pname'?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  DeleteProduct.deleteProduct(context, pid);
                                },
                                child: const Text("Delete", style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
