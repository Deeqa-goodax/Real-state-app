import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Contact extends StatefulWidget {
  final String homeId;
  final String homename;
  final double Price;
  final String userEmail;
  final String userPhone;

  const Contact({
    super.key,
    required this.homeId,
    required this.homename,
    required this.Price,
    required this.userEmail,
    required this.userPhone,
  });

  @override
  State<Contact> createState() => _ContactState();
}

class _ContactState extends State<Contact> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  bool isLoading = false;

  Future<void> sendMessage() async {
    if (nameController.text.isEmpty || messageController.text.isEmpty) {
      _showSnack("Fadlan buuxi meelaha bannaan");
      return;
    }

    setState(() => isLoading = true);

    final url = Uri.parse("http://10.0.2.2:5000/contact-owner");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "homeId": widget.homeId,
          "userName": nameController.text.trim(),
          "userEmail": widget.userEmail,
          "userPhone": widget.userPhone,
          "message": messageController.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        _showSnack("Fariintaada waa la diray");
        Navigator.pop(context);
      } else {
        _showSnack("Khalad ayaa dhacay: ${response.body}");
      }
    } catch (e) {
      _showSnack("Server-ka ma shaqaynayo");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    nameController.dispose();
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue.shade900,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Contact Owner", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text("Inquiry for: ${widget.homename}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text("Price: \$${widget.Price}", style: const TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.w600)),
            const SizedBox(height: 30),
            _buildTextField(nameController, "Full Name", Icons.person_outline),
            const SizedBox(height: 15),
            _buildTextField(messageController, "Your Message", null, maxLines: 5),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade900,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isLoading ? null : sendMessage,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Send Message", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData? icon, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}
