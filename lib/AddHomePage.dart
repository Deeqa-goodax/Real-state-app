import 'dart:io';
import 'package:flutter/material.dart';
import 'package:foodapp/ViewHome.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

class AddHomePage extends StatefulWidget {
  const AddHomePage({super.key});

  @override
  State<AddHomePage> createState() => _AddHomePageState();
}

class _AddHomePageState extends State<AddHomePage> {
  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final descController = TextEditingController();
  final bedroomController = TextEditingController();
  final bathroomController = TextEditingController();
  final sizeController = TextEditingController();

  String selectedCity = "Mogadishu";

  File? image;
  final picker = ImagePicker();
  bool loading = false;

  final int _currentIndex = 1;

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => image = File(picked.path));
    }
  }

  Future<void> addHome() async {
    var uri = Uri.parse("http://10.0.2.2:5000/add-home");
    var request = http.MultipartRequest("POST", uri);

    request.fields['Title'] = titleController.text.trim();
    request.fields['Price'] = priceController.text.trim();
    request.fields['Description'] = descController.text.trim();
    request.fields['Bedrooms'] = bedroomController.text.trim();
    request.fields['Bathroom'] = bathroomController.text.trim();
    request.fields['Size'] = sizeController.text.trim();
    request.fields['City'] = selectedCity.trim();

    if (image != null) {
      var pic = await http.MultipartFile.fromPath(
        'Image',
        image!.path,
        filename: path.basename(image!.path),
      );
      request.files.add(pic);
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(response.body);
    }
  }

  Future<void> submit() async {
    if (image == null) {
      _showSnack("Please select an image");
      return;
    }

    setState(() => loading = true);
    try {
      await addHome();
      _showSnack("Home Added Successfully");
      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pop(context, true);
      });
    } catch (e) {
      _showSnack("Error  ${e.toString()}");
    } finally {
      setState(() => loading = false);
    }
  }

  void _onItemTapped(int index) async {
    if (index == 0) {
      Navigator.pop(context); 
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ViewHome()),
      );
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Add New Home"),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: pickImage,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade400),
                color: Colors.white,
              ),
              child: image == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, size: 50, color: Colors.grey),
                        SizedBox(height: 5),
                        Text("Tap to upload image"),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(image!, fit: BoxFit.cover),
                    ),
            ),
          ),
          const SizedBox(height: 20),
          _field(titleController, "Home Title"),
          const SizedBox(height: 10),
          _field(priceController, "Price", keyboard: TextInputType.number),
          const SizedBox(height: 10),
          _field(bedroomController, "Bedrooms"),
          const SizedBox(height: 10),
          _field(bathroomController, "Bathrooms"),
          const SizedBox(height: 10),
          _field(sizeController, "Size"),
          const SizedBox(height: 10),
          _field(descController, "Description", maxLines: 3),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            initialValue: selectedCity,
            decoration: const InputDecoration(
              labelText: "Select City",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(),
            ),
            items: ["Mogadishu", "Hargeysa", "Bosaso"]
                .map((city) => DropdownMenuItem(value: city, child: Text(city)))
                .toList(),
            onChanged: (v) => setState(() => selectedCity = v!),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: loading ? null : submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade900,
              ),
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "SAVE HOME DATA",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: Colors.blue.shade900,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(
              icon: Icon(Icons.add_circle, size: 35), label: "Add"),
          BottomNavigationBarItem(
              icon: Icon(Icons.view_list), label: "View Homes"),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {int maxLines = 1, TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
