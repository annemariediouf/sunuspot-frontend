import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animate_do/animate_do.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/establishment.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/restaurant_card_skeleton.dart';
import 'login_screen.dart';
import 'detail_screen.dart';
import 'map_screen.dart';
import 'settings_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  List<Establishment> _establishments = [];
  List<Establishment> _allEstablishments = [];
  bool _isLoading = true;
  String _error = '';

  // Filtres
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedQuartier;
  double? _minRating;
  String _sortBy = 'rating';
  String _sortOrder = 'DESC';

  // Options de filtres
  List<String> _categories = [];
  List<String> _quartiers = [];
  bool _showFilters = false;

  // ✅ Clé unique pour forcer la reconstruction de la liste UNIQUEMENT quand les données changent
  // Évite les animations en boucle infinie causées par setState + .animate()
  int _listKey = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadFilters();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final data = await _apiService.getEstablishments(
        search: _searchQuery.isEmpty ? null : _searchQuery,
        category: _selectedCategory,
        quartier: _selectedQuartier,
        minRating: _minRating,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
      );
      setState(() {
        _establishments = data;
        _allEstablishments = data;
        _isLoading = false;
        _listKey++; // ✅ Incrémente seulement lors d'un vrai chargement
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur de connexion au serveur';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFilters() async {
    try {
      final categories = await _apiService.getCategories();
      final quartiers = await _apiService.getQuartiers();
      setState(() {
        _categories = categories;
        _quartiers = quartiers;
      });
    } catch (e) {
      debugPrint('❌ Erreur chargement filtres: $e');
    }
  }

  void _applyFilters() {
    // ✅ Pas de _listKey++ ici — on ne rejoue pas les animations lors d'un filtre
    setState(() {
      _establishments = _allEstablishments.where((e) {
        final matchesSearch = _searchQuery.isEmpty ||
            e.name.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory =
            _selectedCategory == null || e.category == _selectedCategory;
        final matchesQuartier =
            _selectedQuartier == null || e.quartier == _selectedQuartier;
        final matchesRating =
            _minRating == null || e.rating >= _minRating!;
        return matchesSearch && matchesCategory && matchesQuartier && matchesRating;
      }).toList();

      _establishments.sort((a, b) {
        if (_sortBy == 'rating') {
          return _sortOrder == 'DESC'
              ? b.rating.compareTo(a.rating)
              : a.rating.compareTo(b.rating);
        } else if (_sortBy == 'name') {
          return _sortOrder == 'DESC'
              ? b.name.compareTo(a.name)
              : a.name.compareTo(b.name);
        }
        return 0;
      });
    });
  }

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _selectedQuartier = null;
      _minRating = null;
      _sortBy = 'rating';
      _sortOrder = 'DESC';
      _establishments = _allEstablishments;
    });
  }

  Future<void> _logout() async {
    await Provider.of<AuthService>(context, listen: false).logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  // ✅ Texte dynamique selon le nombre de résultats et la catégorie sélectionnée
  String get _resultsLabel {
    final count = _establishments.length;
    final category = _selectedCategory;
    if (category != null) {
      return '$count ${category.toLowerCase()}${count > 1 ? 's' : ''}';
    }
    return '$count lieu${count > 1 ? 'x' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/sunuspot-green.png',
              height: 40,
              width: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            const Text('SunuSpot'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapScreen()),
            ),
            tooltip: 'Voir la carte',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            tooltip: 'Paramètres',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Se déconnecter',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) {
                setState(() => _searchQuery = value);
                _applyFilters();
              },
              decoration: InputDecoration(
                // ✅ "lieu" au lieu de "restaurant"
                hintText: 'Rechercher un lieu...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() => _searchQuery = '');
                          _applyFilters();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),

          // Compteur + bouton filtres
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    // ✅ Affiche "40 lieux" ou "7 restaurants" selon le filtre actif
                    _resultsLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() => _showFilters = !_showFilters);
                  },
                  icon: Icon(
                      _showFilters ? Icons.filter_alt_off : Icons.filter_alt),
                  label: Text(_showFilters ? 'Masquer filtres' : 'Filtres'),
                ),
                if (_selectedCategory != null ||
                    _selectedQuartier != null ||
                    _minRating != null)
                  TextButton(
                    onPressed: _resetFilters,
                    child: const Text('Réinitialiser'),
                  ),
              ],
            ),
          ),

          // Panneau de filtres
          if (_showFilters)
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Toutes')),
                        ..._categories.map((c) =>
                            DropdownMenuItem(value: c, child: Text(c))),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedCategory = value);
                        _applyFilters();
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedQuartier,
                      decoration: const InputDecoration(
                        labelText: 'Quartier',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Tous')),
                        ..._quartiers.map((q) =>
                            DropdownMenuItem(value: q, child: Text(q))),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedQuartier = value);
                        _applyFilters();
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Note min : '),
                        Expanded(
                          child: Slider(
                            value: _minRating ?? 0,
                            min: 0,
                            max: 5,
                            divisions: 10,
                            label: _minRating?.toString() ?? '0',
                            onChanged: (value) {
                              setState(() => _minRating = value == 0 ? null : value);
                              _applyFilters();
                            },
                          ),
                        ),
                        Text(
                            '${_minRating?.toStringAsFixed(1) ?? '0'}/5'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Trier par : '),
                        Expanded(
                          child: DropdownButton<String>(
                            value: _sortBy,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                  value: 'rating', child: Text('Note')),
                              DropdownMenuItem(
                                  value: 'name', child: Text('Nom')),
                              DropdownMenuItem(
                                  value: 'totalReviews', child: Text('Avis')),
                            ],
                            onChanged: (value) {
                              setState(() => _sortBy = value!);
                              _applyFilters();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: Icon(_sortOrder == 'DESC'
                              ? Icons.arrow_downward
                              : Icons.arrow_upward),
                          onPressed: () {
                            setState(() {
                              _sortOrder =
                                  _sortOrder == 'DESC' ? 'ASC' : 'DESC';
                            });
                            _applyFilters();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Liste des lieux
          Expanded(
            child: _isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return const RestaurantCardSkeleton()
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.1, end: 0, duration: 400.ms);
                    },
                  )
                : _error.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(_error),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadData,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                    : _establishments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off,
                                    size: 64, color: Colors.grey[400]),
                                const SizedBox(height: 16),
                                // ✅ "lieu" au lieu de "restaurant"
                                Text(
                                  'Aucun lieu trouvé',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Essayez de modifier vos filtres',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadData,
                            // ✅ KeyedSubtree force la reconstruction + animations
                            // UNIQUEMENT lors d'un vrai rechargement (_listKey change)
                            // et pas à chaque filtre/setState
                            child: KeyedSubtree(
                              key: ValueKey(_listKey),
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _establishments.length,
                                itemBuilder: (context, index) {
                                  final establishment =
                                      _establishments[index];
                                  return RestaurantCard(
                                    establishment: establishment,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        PageRouteBuilder(
                                          pageBuilder: (context, animation,
                                                  secondaryAnimation) =>
                                              DetailScreen(
                                            establishment: establishment,
                                          ),
                                          transitionsBuilder: (context,
                                              animation,
                                              secondaryAnimation,
                                              child) {
                                            return SlideTransition(
                                              position: Tween<Offset>(
                                                begin:
                                                    const Offset(0.0, 1.0),
                                                end: Offset.zero,
                                              ).animate(CurvedAnimation(
                                                parent: animation,
                                                curve:
                                                    Curves.easeInOutCubic,
                                              )),
                                              child: child,
                                            );
                                          },
                                          transitionDuration: const Duration(
                                              milliseconds: 500),
                                        ),
                                      );
                                    },
                                  )
                                      .animate(
                                          delay: Duration(
                                              milliseconds: index * 100))
                                      .fadeIn(duration: 400.ms)
                                      .slideY(
                                          begin: 0.1,
                                          end: 0,
                                          duration: 400.ms);
                                },
                              ),
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FadeInRight(
            delay: const Duration(milliseconds: 300),
            child: FloatingActionButton(
              heroTag: 'favorites',
              mini: true,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              ),
              backgroundColor: Colors.red,
              child: const Icon(Icons.favorite, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          FadeInRight(
            delay: const Duration(milliseconds: 400),
            child: FloatingActionButton.extended(
              heroTag: 'map',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapScreen()),
              ),
              icon: const Icon(Icons.map, color: Colors.white),
              label: const Text(
                'Voir la carte',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF00853F),
            ),
          ),
        ],
      ),
    );
  }
}