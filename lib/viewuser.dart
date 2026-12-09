import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'adduser.dart';
import 'edit_user.dart';
import 'delete_user.dart';

class Viewuser extends StatefulWidget {
  const Viewuser({super.key});

  @override
  State<Viewuser> createState() => _ViewuserState();
}

class _ViewuserState extends State<Viewuser> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Employees / Users"),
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
                hintText: "Search Employee / User Name...",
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
                  return Center(child: Text("Error fetching data: ${snapshot.error}"));
                }
                if (snapshot.hasData) {
                  dynamic data = snapshot.data;
                  List rawList = [];

                  if (data is List) {
                    rawList = data;
                  } else if (data is Map) {
                    if (data["data"] is List) {
                      rawList = data["data"];
                    } else if (data["users"] is List) {
                      rawList = data["users"];
                    } else if (data["result"] is List) {
                      rawList = data["result"];
                    }
                  }

                  List filteredList = rawList.where((item) {
                    String name = (item["name"] ?? item["username"] ?? item["uname"] ?? item["emp_name"] ?? "").toString().toLowerCase();
                    String email = (item["email"] ?? "").toString().toLowerCase();
                    String mobile = (item["mobileno"] ?? item["mobile"] ?? item["phone"] ?? "").toString().toLowerCase();
                    return name.contains(searchQuery) || email.contains(searchQuery) || mobile.contains(searchQuery);
                  }).toList();

                  if (filteredList.isEmpty) {
                    return const Center(
                      child: Text("No Users Found", style: TextStyle(fontSize: 16, color: Colors.grey)),
                    );
                  }

                  return UserModel(list: filteredList);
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
            MaterialPageRoute(builder: (context) => const Adduser()),
          );
        },
        icon: const Icon(Icons.person_add),
        label: const Text("Add User"),
      ),
    );
  }

  Future<dynamic> getdata() async {
    var url = "https://shivaay.us.cc/Project2/user_view.php";
    var resp = await http.get(Uri.parse(url));
    debugPrint("user_view.php status: ${resp.statusCode}, body: ${resp.body}");
    var decoded = jsonDecode(resp.body);
    return decoded;
  }
}

class UserModel extends StatelessWidget {
  final List list;

  const UserModel({super.key, required this.list});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: list.length,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemBuilder: (context, index) {
        var item = list[index];
        String uid = (item["id"] ?? item["uid"] ?? item["user_id"] ?? item["UserID"] ?? "").toString();
        String uname = (item["name"] ?? item["username"] ?? item["uname"] ?? item["emp_name"] ?? "").toString();
        String uemail = (item["email"] ?? "").toString();
        String upassword = (item["password"] ?? item["pass"] ?? "").toString();
        String umobile = (item["mobileno"] ?? item["mobile"] ?? item["phone"] ?? "").toString();

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    uname.isNotEmpty ? uname[0].toUpperCase() : "#",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1565C0)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        uname.isNotEmpty ? uname : "User #$uid",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF263238)),
                      ),
                      const SizedBox(height: 4),
                      if (uemail.isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.email_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                uemail,
                                style: const TextStyle(fontSize: 13, color: Colors.grey),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      if (umobile.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              umobile,
                              style: const TextStyle(fontSize: 13, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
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
                            builder: (context) => EditUser(
                              uid: uid,
                              uname: uname,
                              uemail: uemail,
                              upassword: upassword,
                              umobile: umobile,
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
                            title: const Text("Delete User"),
                            content: Text("Are you sure you want to delete '${uname.isNotEmpty ? uname : 'this user'}'?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  DeleteUser.deleteUser(context, uid);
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
