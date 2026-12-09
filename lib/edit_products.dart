import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'view_products.dart';

class EditProduct extends StatefulWidget {
  final dynamic pid;
  final dynamic pname;
  final dynamic dprice;
  final dynamic fprice;
  final dynamic quantity;
  final dynamic pimage;

  const EditProduct({
    super.key,
    required this.pid,
    required this.pname,
    required this.dprice,
    required this.fprice,
    this.quantity = "",
    this.pimage = "",
  });

  @override
  State<EditProduct> createState() => _EditProductState();
}

class _EditProductState extends State<EditProduct> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController pnameController = TextEditingController();
  TextEditingController dpriceController = TextEditingController();
  TextEditingController fpriceController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  TextEditingController pimageController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    pnameController.text = widget.pname?.toString() ?? "";
    dpriceController.text = widget.dprice?.toString() ?? "";
    fpriceController.text = widget.fprice?.toString() ?? "";
    quantityController.text = widget.quantity?.toString() ?? "";
    pimageController.text = widget.pimage?.toString() ?? "";
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        pimageController.text = image.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Product"),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Edit Product Details",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF263238)),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: pnameController,
                    decoration: InputDecoration(
                      labelText: "Product Name (pname)",
                      prefixIcon: const Icon(Icons.shopping_bag_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter product name";
                      }
                      if (value.trim().length < 2) {
                        return "Product name must be at least 2 characters";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: dpriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Display Price (dprice)",
                      prefixIcon: const Icon(Icons.sell_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter display price";
                      }
                      final price = double.tryParse(value.trim());
                      if (price == null || price <= 0) {
                        return "Enter a valid price greater than 0";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: fpriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Final Price (fprice)",
                      prefixIcon: const Icon(Icons.price_check_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter final price";
                      }
                      final finalPrice = double.tryParse(value.trim());
                      if (finalPrice == null || finalPrice <= 0) {
                        return "Enter a valid final price greater than 0";
                      }
                      final displayPrice = double.tryParse(dpriceController.text.trim());
                      if (displayPrice != null && finalPrice > displayPrice) {
                        return "Final price cannot exceed display price";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Quantity (quantity)",
                      prefixIcon: const Icon(Icons.format_list_numbered),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Please enter quantity";
                      }
                      final qty = int.tryParse(value.trim());
                      if (qty == null || qty < 0) {
                        return "Enter a valid quantity (0 or more)";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: pimageController,
                          decoration: InputDecoration(
                            labelText: "Product Image (pimage)",
                            prefixIcon: const Icon(Icons.image_outlined),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) {
                            if (_selectedImage == null && (value == null || value.trim().isEmpty)) {
                              return "Please pick an image or enter image URL";
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library),
                        label: const Text("Pick"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedImage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, height: 120, width: double.infinity, fit: BoxFit.cover),
                      ),
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              String pname = pnameController.text.trim();
                              String dprice = dpriceController.text.trim();
                              String fprice = fpriceController.text.trim();
                              String quantity = quantityController.text.trim();
                              String pimage = pimageController.text.trim();

                              editdata(pname, dprice, fprice, quantity, pimage);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Update Product", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void editdata(String pname, String dprice, String fprice, String quantity, String pimage) async {
    setState(() {
      isLoading = true;
    });

    var url = "https://shivaay.us.cc/Project2/update.php";
    try {
      int statusCode = 200;
      if (_selectedImage != null) {
        var request = http.MultipartRequest('POST', Uri.parse(url));
        request.fields['id'] = widget.pid.toString();
        request.fields['ProductID'] = widget.pid.toString();
        request.fields['pname'] = pname;
        request.fields['dprice'] = dprice;
        request.fields['fprice'] = fprice;
        request.fields['quantity'] = quantity;
        request.files.add(await http.MultipartFile.fromPath('pimage', _selectedImage!.path));
        var streamedResponse = await request.send();
        var resp = await http.Response.fromStream(streamedResponse);
        statusCode = resp.statusCode;
        debugPrint("Update response status: ${resp.statusCode}, body: ${resp.body}");
      } else {
        var resp = await http.post(Uri.parse(url), body: {
          "id": widget.pid.toString(),
          "ProductID": widget.pid.toString(),
          "pname": pname,
          "dprice": dprice,
          "fprice": fprice,
          "quantity": quantity,
          "pimage": pimage,
        });
        statusCode = resp.statusCode;
        debugPrint("Update response status: ${resp.statusCode}, body: ${resp.body}");
      }

      if (mounted) {
        if (statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Product Updated Successfully!")),
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ViewProducts()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Server error: Status $statusCode")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error editing product: $e");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
