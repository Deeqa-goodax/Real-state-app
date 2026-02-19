import 'package:flutter/material.dart';
import 'contact.dart';

class Homedetail extends StatefulWidget {
  final String homeId;
  final String homename;
  final String city;
  final double price;
  final String img;
  final String bedrooms;
  final String bathroom;
  final String square;
  final String description;
  final Map<String, dynamic> currentUser; 
  const Homedetail({
    super.key,
    required this.homeId,
    required this.homename,
    required this.city,
    required this.price,
    required this.img,
    required this.bedrooms,
    required this.bathroom,
    required this.square,
    required this.description,
    required this.currentUser,
  });

  @override
  State<Homedetail> createState() => _HomedetailState();
}

class _HomedetailState extends State<Homedetail> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blue.shade900,
        title: Text(widget.homename),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(widget.img, height: 250, width: double.infinity, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("\$${widget.price}", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  Text(widget.city, style: const TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _infoIcon(Icons.bed, widget.bedrooms),
                        _infoIcon(Icons.bathroom, widget.bathroom),
                        _infoIcon(Icons.square_foot, widget.square),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Description", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.description, style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade900,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Contact(
                              homeId: widget.homeId,
                              homename: widget.homename,
                              Price: widget.price,
                              userEmail: widget.currentUser['email'],
                              userPhone: widget.currentUser['phone'],
                            ),
                          ),
                        );
                      },
                      child: const Text("Contact Owner", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue.shade900, size: 28),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
