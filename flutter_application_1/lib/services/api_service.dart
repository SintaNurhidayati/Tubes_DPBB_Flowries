import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  
  // HTTP REQUEST 1: GET - Mengambil data dari API
  static Future<List<dynamic>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  // HTTP REQUEST 2: POST - Mengirim data baru ke API
  static Future<Map<String, dynamic>> addReview({
    required String productId,
    required String reviewText,
    required int rating,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': 'Product Review',
          'body': reviewText,
          'userId': productId,
          'rating': rating,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to add review: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding review: $e');
    }
  }

  // HTTP REQUEST 3: PUT - Mengupdate data di API
  static Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    required String name,
    required String email,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/posts/$userId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'id': userId,
          'title': name,
          'body': email,
          'userId': userId,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  // Bonus: DELETE request untuk menghapus data
  static Future<void> deleteReview(String reviewId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/posts/$reviewId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete review: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting review: $e');
    }
  }
}
