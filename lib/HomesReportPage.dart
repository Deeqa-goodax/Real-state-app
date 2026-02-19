import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class HomesReportPage extends StatefulWidget {
  const HomesReportPage({super.key});

  @override
  State<HomesReportPage> createState() => _HomesReportPageState();
}

class _HomesReportPageState extends State<HomesReportPage> {
  List<dynamic> reportData = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchReport();
  }

  Future<void> fetchReport() async {
    setState(() => isLoading = true);
    try {
      final response =
          await http.get(Uri.parse("http://10.0.2.2:5000/homes-with-messages"));
      if (response.statusCode == 200) {
        setState(() {
          reportData = json.decode(response.body);
        });
      }
    } catch (e) {
      debugPrint("Error fetching report: $e");
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          "Homes Report",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.blue.shade900,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reportData.isEmpty
              ? const Center(
                  child: Text(
                    "No reports available",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: reportData.length,
                  itemBuilder: (context, index) {
                    final home = reportData[index];
                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        title: Text(
                          home['title'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        subtitle: Text(
                          "City: ${home['city']} | \$${home['price']} | Requests: ${home['totalMessages']}",
                          style:
                              const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        childrenPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        children: home['messages'].isEmpty
                            ? const [
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(
                                    "No messages for this home",
                                    style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey),
                                  ),
                                )
                              ]
                            : home['messages'].map<Widget>((msg) {
                                Color statusColor;
                                if (msg['status'] == 'accepted') {
                                  statusColor = Colors.green.shade600;
                                } else if (msg['status'] == 'rejected') {
                                  statusColor = Colors.red.shade600;
                                } else {
                                  statusColor = Colors.grey.shade600;
                                }

                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: Colors.grey.shade300, width: 1),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.person,
                                          size: 24, color: Colors.blueGrey),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              msg['userName'],
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              msg['message'],
                                              style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.black87),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.2),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          msg['status']
                                              .toString()
                                              .toUpperCase(),
                                          style: TextStyle(
                                              color: statusColor,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                      ),
                    );
                  },
                ),
    );
  }
}
