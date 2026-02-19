import 'package:flutter/material.dart';
import 'HomeDetail.dart';

class AllHouseCard extends StatelessWidget {
  final String homeId;
  final String img;
  final String title;
  final String city;
  final double price;
  final String bedrooms;
  final String bathrooms;
  final String square;
  final String description;
  final Map<String, dynamic> currentUser; 

  const AllHouseCard({
    super.key,
    required this.homeId,
    required this.img,
    required this.title,
    required this.city,
    required this.price,
    required this.bedrooms,
    required this.bathrooms,
    required this.square,
    required this.description,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              img,
              height: 110,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("\$$price",
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 20,
                    )),
                const SizedBox(height: 4),
                Text(city, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 8),

                //  View Details Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate to Homedetail page
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Homedetail(
                            homeId: homeId,
                            homename: title,
                            city: city,
                            price: price,
                            img: img,
                            bedrooms: bedrooms,
                            bathroom: bathrooms,
                            square: square,
                            description: description,
                            currentUser: currentUser,
                          ),
                        ),
                      );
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
