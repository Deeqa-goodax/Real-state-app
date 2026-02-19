import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditHomePage extends StatefulWidget {
  final Map homeData; 

  const EditHomePage({super.key, required this.homeData});

  @override
  State<EditHomePage> createState() => _EditHomePageState();
}

class _EditHomePageState extends State<EditHomePage> {
  late TextEditingController titleController;
  late TextEditingController priceController;
  late TextEditingController descriptionController;
  late TextEditingController bedroomsController;
  late TextEditingController bathroomController;
  late TextEditingController sizeController;
  late TextEditingController imageController;
  String city = "Mogadishu";

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.homeData['Title']);
    priceController = TextEditingController(text: widget.homeData['Price'].toString());
    descriptionController = TextEditingController(text: widget.homeData['Description']);
    bedroomsController = TextEditingController(text: widget.homeData['Bedrooms']);
    bathroomController = TextEditingController(text: widget.homeData['Bathroom']);
    sizeController = TextEditingController(text: widget.homeData['Size'].toString());
    imageController = TextEditingController(text: widget.homeData['Image'] ?? '');
    city = widget.homeData['City'] ?? "Mogadishu";
  }

  Future<void> updateHome() async {
    final id = widget.homeData['_id'];
    final body = {
      "Title": titleController.text,
      "Price": double.tryParse(priceController.text) ?? 0,
      "Description": descriptionController.text,
      "Bedrooms": bedroomsController.text,
      "Bathroom": bathroomController.text,
      "Size": double.tryParse(sizeController.text) ?? 0,
      "City": city,
      "Image": imageController.text,
    };

    final response = await http.put(
      Uri.parse('http://10.0.2.2:5000/update-home/$id'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );

    if (response.statusCode == 200) {
      Navigator.pop(context, true); 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Home"),
        backgroundColor: Colors.blue.shade900,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            TextField(
              controller: bedroomsController,
              decoration: const InputDecoration(labelText: "Bedrooms"),
            ),
            TextField(
              controller: bathroomController,
              decoration: const InputDecoration(labelText: "Bathroom"),
            ),
            TextField(
              controller: sizeController,
              decoration: const InputDecoration(labelText: "Size (sqft)"),
              keyboardType: TextInputType.number,
            ),
            DropdownButtonFormField<String>(
              initialValue: city,
              items: const [
                DropdownMenuItem(value: "Mogadishu", child: Text("Mogadishu")),
                DropdownMenuItem(value: "Hargeysa", child: Text("Hargeysa")),
                DropdownMenuItem(value: "Bosaso", child: Text("Bosaso")),
              ],
              onChanged: (val) {
                setState(() {
                  city = val!;
                });
              },
              decoration: const InputDecoration(labelText: "City"),
            ),
            TextField(
              controller: imageController,
              decoration: const InputDecoration(labelText: "Image URL"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: updateHome,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade900,
                minimumSize: const Size.fromHeight(50),
              ),
              child: const Text("Update Home", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
