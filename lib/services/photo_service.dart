// lib/services/photo_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PhotoService {
  static const String baseUrl = 'http://localhost:3000';

  Future<List<String>> uploadPhotos({
    required int establishmentId,
    required List<XFile> photos,
    required String type, // 'restaurant', 'menu', ou 'map'
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/upload/photos/$establishmentId'),
      );

      // Ajoute le type
      request.fields['type'] = type;

      // Ajoute les photos
      for (var photo in photos) {
        var file = await http.MultipartFile.fromPath(
          type == 'restaurant' ? 'restaurant_photos' 
              : type == 'menu' ? 'menu_photos' : 'map_photos',
          photo.path,
        );
        request.files.add(file);
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = json.decode(responseData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return List<String>.from(data['urls'] ?? []);
      } else {
        throw Exception('Erreur upload: ${data['message']}');
      }
    } catch (e) {
      print('❌ Erreur upload photos: $e');
      rethrow;
    }
  }

  Future<List<String>> getPhotos(int establishmentId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/upload/photos/$establishmentId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['photos'] ?? []);
      } else {
        return [];
      }
    } catch (e) {
      print('❌ Erreur récupération photos: $e');
      return [];
    }
  }
}