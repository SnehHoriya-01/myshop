import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'viewuser.dart';

class DeleteUser {
  static Future<void> deleteUser(BuildContext context, String uid) async {
    var url = "https://shivaay.us.cc/Project2/user_delete.php";
    try {
      var resp = await http.post(
        Uri.parse(url),
        body: {
          "uid": uid,
          "id": uid,
        },
      );
      debugPrint("user_delete.php status: ${resp.statusCode}, body: ${resp.body}");
      if (context.mounted) {
        if (resp.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("User Deleted Successfully!")),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Viewuser()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to delete user (Status: ${resp.statusCode})")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error deleting user: $e");
    }
  }
}
