// lib/services/review_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/review.dart';

class ReviewService {
  // ✅ Pour Flutter Web : localhost
  // ✅ Pour Android Emulator : 10.0.2.2
  // ✅ Pour vrai téléphone : ton IP locale (192.168.x.x)
  static const String baseUrl = 'http://localhost:3000';

  Future<List<Review>> getReviews(int establishmentId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reviews/establishment/$establishmentId'),
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Review.fromJson(e)).toList();
      } else {
        print('❌ Erreur HTTP: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ Exception getReviews: $e');
      return [];
    }
  }

  Future<Review?> createReview({
    required int establishmentId,
    required int rating,
    required String comment,
    required String userName,
    required String userEmail,
  }) async {
    try {
      print('📡 Envoi avis vers: $baseUrl/reviews/establishment/$establishmentId');
      
      final response = await http.post(
        Uri.parse('$baseUrl/reviews/establishment/$establishmentId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'rating': rating,
          'comment': comment,
          'userName': userName,
          'userEmail': userEmail,
        }),
      );

      print('📡 Status: ${response.statusCode}');
      print('📦 Response: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Review.fromJson(json.decode(response.body));
      } else {
        print('❌ Erreur création avis: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Exception createReview: $e');
      return null;
    }
  }
}