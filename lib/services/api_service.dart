import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/photo.dart';

class ApiService {
  static const String _baseUrl = 'https://picsum.photos/v2/list';

  Future<List<Photo>> fetchPhotos({required int page, required int limit}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?page=$page&limit=$limit'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Photo.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load photos: Server responded with status code ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network Error: Make sure you are connected to the internet. Details: $e');
    }
  }
}
