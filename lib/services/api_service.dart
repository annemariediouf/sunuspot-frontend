// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/establishment.dart';

class ApiService {
  // Pour Flutter Web : localhost
  // Pour Android Emulator : 10.0.2.2
  // Pour vrai téléphone : ton IP locale ou URL de production
  static const String baseUrl = 'http://localhost:3000';

  Future<List<Establishment>> getEstablishments({
    String? search,
    String? category,
    String? quartier,
    double? minRating,
    String? sortBy,
    String? sortOrder,
  }) async {
    // Construire l'URL avec les paramètres de filtre
    final queryParameters = <String, String>{};
    
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }
    if (category != null && category.isNotEmpty) {
      queryParameters['category'] = category;
    }
    if (quartier != null && quartier.isNotEmpty) {
      queryParameters['quartier'] = quartier;
    }
    if (minRating != null) {
      queryParameters['minRating'] = minRating.toString();
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParameters['sortBy'] = sortBy;
    }
    if (sortOrder != null && sortOrder.isNotEmpty) {
      queryParameters['sortOrder'] = sortOrder;
    }

    final uri = Uri.parse('$baseUrl/establishments').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    print('📡 Requête API: $uri');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => Establishment.fromJson(e)).toList();
    } else {
      print('❌ Erreur API: ${response.statusCode}');
      throw Exception('Failed to load establishments');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/establishments/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      print('❌ Erreur getCategories: $e');
      return [];
    }
  }

  Future<List<String>> getQuartiers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/establishments/quartiers'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      print('❌ Erreur getQuartiers: $e');
      return [];
    }
  }

  Future<Establishment> getEstablishmentById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/establishments/$id'));
    if (response.statusCode == 200) {
      return Establishment.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load establishment');
    }
  }
}