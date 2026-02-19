import 'package:flutter/material.dart';
import 'package:foodapp/AllHouseCard.dart';
import 'package:foodapp/UserNotificationsPage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'AdminLogin.dart';

class HomeHouse extends StatefulWidget {
  final Map<String, dynamic> currentUser; 
  const HomeHouse({super.key, required this.currentUser});

  @override
  State<HomeHouse> createState() => _HomeHouseState();
}

class _HomeHouseState extends State<HomeHouse> {
  String selectedCity = "Mogadishu";

  Future<List<dynamic>> fetchHomes() async {
    final response = await http.get(Uri.parse('http://10.0.2.2:5000/get-home'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Xogta lama helin');
    }
  }

  Widget cityButton(String city) {
    bool isSelected = selectedCity.toLowerCase() == city.toLowerCase();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            selectedCity = city;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isSelected ? Colors.blue.shade900 : Colors.grey.shade300,
          foregroundColor: isSelected ? Colors.white : Colors.black,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(city),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blue.shade900,
        title: const Text("BORCELLE",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_clock_sharp, size: 28),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminLogin()));
            },
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserNotificationsPage(
                      userEmail: widget.currentUser['email']),
                ),
              );
            },
            icon: const Icon(Icons.notifications, size: 28),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                cityButton("Mogadishu"),
                cityButton("Hargeysa"),
                cityButton("Bosaso"),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: fetchHomes(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("Guryo lama helin"));
                }

                final homes = snapshot.data!
                    .where((home) =>
                        (home['City'] ?? "").toString().toLowerCase() ==
                        selectedCity.toLowerCase())
                    .toList();

                if (homes.isEmpty) {
                  return Center(child: Text("Guryo kama jiraan $selectedCity"));
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.55,
                  ),
                  itemCount: homes.length,
                  itemBuilder: (context, index) {
                    final home = homes[index];
                    return AllHouseCard(
                      homeId: home['_id'] ?? "",
                      img: home['Image'] ?? "https://via.placeholder.com/150",
                      title: home['Title'] ?? "No Title",
                      city: selectedCity,
                      price: (home['Price'] as num?)?.toDouble() ?? 0,
                      bedrooms: home['Bedrooms'] ?? "4",
                      bathrooms: home['Bathroom'] ?? "3",
                      square: "${home['Size'] ?? 1500}",
                      description: home['Description'] ?? "",
                      currentUser: widget.currentUser, 
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
