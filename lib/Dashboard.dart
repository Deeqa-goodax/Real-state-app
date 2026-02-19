import 'package:flutter/material.dart';
import 'package:foodapp/AddHomePage.dart';
import 'package:foodapp/HomesReportPage.dart';
import 'package:foodapp/ViewHome.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List<Map<String, dynamic>> homes = [];
  int totalHouses = 0;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  // Fetch all data without loading spinner
  Future<void> fetchAllData() async {
    await Future.wait([fetchMessages(), fetchTotalHouses()]);
  }

  Future<void> fetchMessages() async {
    try {
      final response =
          await http.get(Uri.parse("http://10.0.2.2:5000/messages-with-home"));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        homes = data.cast<Map<String, dynamic>>();
        setState(() {}); 
      }
    } catch (e) {
      debugPrint("Error fetching messages: $e");
    }
  }

  Future<void> fetchTotalHouses() async {
    try {
      final response =
          await http.get(Uri.parse("http://10.0.2.2:5000/get-home"));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) totalHouses = data.length;
        setState(() {});
      }
    } catch (e) {
      debugPrint("Error fetching total houses: $e");
    }
  }

  Future<void> updateMessageStatus(String messageId, String status) async {
    try {
      final response = await http.put(
        Uri.parse("http://10.0.2.2:5000/messages/$messageId/status"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"status": status}),
      );

      if (response.statusCode == 200) {
        homes.firstWhere((m) => m['_id'] == messageId)['status'] = status;
        setState(() {}); 
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  void _onItemTapped(int index) async {
    if (index == 1) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddHomePage()),
      );
      if (result == true) fetchAllData();
    } else if (index == 2) {
      await Navigator.push(
          context, MaterialPageRoute(builder: (_) => const ViewHome()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.blue.shade900,
        title: const Text("Admin Dashboard",
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: () => {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const HomesReportPage()))
            },
            icon: const Icon(
              Icons.report,
              size: 33,
            ),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: _statCard(
                      "Total Messages", homes.length, Colors.blue.shade600)),
              Expanded(
                  child: _statCard("Total Houses", totalHouses, Colors.blue)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text("Recent Inquiries",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          ...homes.isEmpty
              ? [
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child:
                        Center(child: Text("No messages or homes available")),
                  )
                ]
              : homes.map((home) => _messageCard(home)).toList(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue.shade900,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          _onItemTapped(index);
        },
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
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

  Widget _statCard(String title, int count, Color color) {
    return Card(
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.8), color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Text(title,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(height: 5),
            Text(count.toString(),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22)),
          ],
        ),
      ),
    );
  }

  Widget _messageCard(Map home) {
    String status = home['status'] ?? 'pending';
    Color statusColor = status == 'accepted'
        ? Colors.green
        : status == 'rejected'
            ? Colors.red
            : Colors.grey;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Home: ${home['homeTitle'] ?? 'No Title'}",
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 4),
          Text("Price: \$${home['homePrice'] ?? '0'}",
              style: const TextStyle(
                  color: Colors.redAccent, fontWeight: FontWeight.bold)),
          const Divider(height: 20),
          _infoTile(Icons.person, "Name: ${home['userName'] ?? ''}"),
          _infoTile(Icons.email, "Email: ${home['userEmail'] ?? ''}"),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8)),
            child: Text("Message: ${home['message'] ?? ''}",
                style: const TextStyle(fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 10),
          status == 'pending'
              ? Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        onPressed: () =>
                            updateMessageStatus(home['_id'], "accepted"),
                        child: const Text("Accept"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () =>
                            updateMessageStatus(home['_id'], "rejected"),
                        child: const Text("Reject"),
                      ),
                    ),
                  ],
                )
              : _statusBadge(status.toUpperCase(), statusColor),
        ]),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: TextStyle(fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _infoTile(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
