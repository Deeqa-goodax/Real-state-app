import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'EditHomePage.dart';

class ViewHome extends StatefulWidget {
  const ViewHome({super.key});

  @override
  State<ViewHome> createState() => _ViewHomeState();
}

class _ViewHomeState extends State<ViewHome> {
  final int _currentIndex = 2;

  Future<List<dynamic>> fetchHomes() async {
    final response = await http.get(Uri.parse('http://10.0.2.2:5000/get-home'));
    return json.decode(response.body);
  }

  Future<void> deleteHome(String id) async {
    await http.delete(Uri.parse('http://10.0.2.2:5000/delete-home/$id'));
    setState(() {});
  }

  void _onItemTapped(int index) async {
    if (index == 0) {
      Navigator.pop(context);
    } else if (index == 1) {
      Navigator.pushNamed(context, '/add-home');
      setState(() {});
    } else if (index == 2) return;
  }

  void _openEditPage(Map homeData) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditHomePage(homeData: homeData),
      ),
    );
    if (result == true) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        title: const Text(
          "View Homes",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchHomes(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final homes = snapshot.data!;
          if (homes.isEmpty) return const Center(child: Text("No homes found"));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: homes.length,
            itemBuilder: (context, index) {
              final home = homes[index];

              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 6,
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image + Buttons Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              home['Image'] ??
                                  'https://via.placeholder.com/100',
                              width: 110,
                              height: 110,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  home['Title'],
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "\$${home['Price']}",
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.green.shade700,
                                      fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "City: ${home['City']}",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              IconButton(
                                icon:
                                    const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _openEditPage(home),
                              ),
                              IconButton(
                                icon:
                                    const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteHome(home['_id']),
                              ),
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Description
                      Text(
                        home['Description'],
                        style: const TextStyle(
                            fontSize: 14,
                            color: Color.fromARGB(255, 0, 85, 155)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Bedrooms: ${home['Bedrooms']}, Bathroom: ${home['Bathroom']}, Size: ${home['Size']} sqft",
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      // View Details Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Halkan waxaad ka dhigi kartaa navigation haddii aad rabto
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade900,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text(
                            "View Details",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue.shade900,
        currentIndex: _currentIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle, size: 35),
            label: "Add",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_list),
            label: "View Homes",
          ),
        ],
      ),
    );
  }
}
