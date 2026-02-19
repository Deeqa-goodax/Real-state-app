import 'dart:io';

class HomeModel {
  final String title;
  final String price;
  final String description;
  final String bedrooms;
  final String bathroom;
  final String size;
  final String city; 
  final File image;
  
  HomeModel({
    required this.title,
    required this.price,
    required this.description,
    required this.bedrooms,
    required this.bathroom,
    required this.size,
    required this.city, 
    required this.image,
  });
}
