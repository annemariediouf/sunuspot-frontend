// lib/screens/map_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/establishment.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final ApiService _apiService = ApiService();
  final MapController _mapController = MapController();
  List<Establishment> _establishments = [];
  bool _isLoading = true;
  Position? _currentPosition;

  // Position par défaut (Dakar - Almadies)
  static const LatLng _defaultPosition = LatLng(14.6937, -17.4441);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Charger les restaurants depuis l'API
      final establishments = await _apiService.getEstablishments();
      
      // Obtenir la position actuelle
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('⚠️ Service de localisation désactivé');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse || 
          permission == LocationPermission.always) {
        _currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
      }

      setState(() {
        _establishments = establishments;
        _isLoading = false;
      });

      // Centrer la carte
      if (_currentPosition != null) {
        _mapController.move(
          LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          14.0,
        );
      } else {
        _mapController.move(_defaultPosition, 13.0);
      }
    } catch (e) {
      print('❌ Erreur chargement carte: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SunuSpot - Carte'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: const MapOptions(
                initialCenter: LatLng(14.6937, -17.4441), // Dakar
                initialZoom: 13.0,
              ),
              children: [
                // Couche de tuiles OpenStreetMap
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.sunuspot.app',
                  maxZoom: 19,
                ),
                
                // Marqueurs pour les restaurants
                MarkerLayer(
                  markers: _establishments.map((est) {
                    return Marker(
                      point: LatLng(est.latitude, est.longitude),
                      width: 80,
                      height: 80,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(establishment: est),
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.restaurant,
                          color: Colors.orange,
                          size: 40,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                
                // Position actuelle (si disponible)
                if (_currentPosition != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          _currentPosition!.latitude,
                          _currentPosition!.longitude,
                        ),
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Bouton pour recentrer sur ma position
          FloatingActionButton(
            heroTag: 'myLocation',
            mini: true,
            onPressed: () {
              if (_currentPosition != null) {
                _mapController.move(
                  LatLng(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                  ),
                  16.0,
                );
              }
            },
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 10),
          // Bouton pour rafraîchir
          FloatingActionButton(
            heroTag: 'refresh',
            mini: true,
            onPressed: _loadData,
            child: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}