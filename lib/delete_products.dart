import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'view_products.dart';

class DeleteProduct {
  static Future<void> deleteProduct(BuildContext context, String pid) async {
    var url = "https://shivaay.us.cc/Project2/delete.php";
    try {
      var resp = await http.post(Uri.parse(url), body: {
        "id": pid,
        "ProductID": pid,
      });
      debugPrint("Delete product status: ${resp.statusCode}, body: ${resp.body}");
      if (context.mounted) {
        if (resp.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Product Deleted Successfully!")),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ViewProducts()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Server error: Status ${resp.statusCode}")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error deleting product: $e");
    }
  }
}
