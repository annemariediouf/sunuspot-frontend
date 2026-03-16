import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import '../models/establishment.dart';
import '../services/favorites_service.dart';

// ✅ SUPPRESSION du .animate() dans le build() de la card
// Les animations sont gérées par le parent (HomeScreen) via KeyedSubtree
// Mettre .animate() ici causait "animate: true" en boucle infinie

class RestaurantCard extends StatelessWidget {
  final Establishment establishment;
  final VoidCallback onTap;

  const RestaurantCard({
    super.key,
    required this.establishment,
    required this.onTap,
  });

  // ✅ Icône adaptée à chaque catégorie
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'restaurant':
        return Icons.restaurant;
      case 'bar':
        return Icons.local_bar;
      case 'café':
      case 'cafe':
        return Icons.local_cafe;
      case 'snack':
        return Icons.fastfood;
      case 'hôtel':
      case 'hotel':
        return Icons.hotel;
      case 'salon de thé':
        return Icons.cake;
      case 'discothèque':
      case 'discotheque':
        return Icons.nightlife;
      case 'fast food':
        return Icons.lunch_dining;
      default:
        return Icons.place;
    }
  }

  // ✅ Couleur associée à chaque catégorie
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'restaurant':
        return Colors.orange;
      case 'bar':
        return Colors.purple;
      case 'café':
      case 'cafe':
        return Colors.brown;
      case 'snack':
        return Colors.deepOrange;
      case 'hôtel':
      case 'hotel':
        return Colors.blue;
      case 'salon de thé':
        return Colors.pink;
      case 'discothèque':
      case 'discotheque':
        return Colors.indigo;
      case 'fast food':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryIcon = _getCategoryIcon(establishment.category);
    final categoryColor = _getCategoryColor(establishment.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12)),
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: establishment.images != null &&
                              establishment.images!.isNotEmpty
                          ? Image.network(
                              establishment.images!.first,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(categoryIcon,
                                      size: 50, color: Colors.grey[400]),
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                    child: CircularProgressIndicator());
                              },
                            )
                          : Center(
                              child: Icon(categoryIcon,
                                  size: 50, color: Colors.grey[400]),
                            ),
                    ),
                  ),

                  // ✅ Badge catégorie en haut à gauche
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(categoryIcon,
                              size: 12, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            establishment.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bouton favori en haut à droite
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Consumer<FavoritesService>(
                      builder: (context, favoritesService, child) {
                        final isFavorite =
                            favoritesService.isFavorite(establishment.id);
                        return GestureDetector(
                          onTap: () {
                            favoritesService.toggleFavorite(establishment);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isFavorite
                                      ? 'Retiré des favoris'
                                      : 'Ajouté aux favoris',
                                ),
                                duration: const Duration(seconds: 1),
                                backgroundColor:
                                    isFavorite ? Colors.grey : Colors.red,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color:
                                  isFavorite ? Colors.red : Colors.grey,
                              size: 24,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom
                    Text(
                      establishment.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // ✅ Rating : affiche "–" si pas d'avis, sinon les étoiles
                    Row(
                      children: [
                        if (establishment.rating > 0) ...[
                          RatingBarIndicator(
                            rating: establishment.rating,
                            itemBuilder: (context, _) => const Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            itemCount: 5,
                            itemSize: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${establishment.rating.toStringAsFixed(1)} (${establishment.totalReviews})',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12),
                          ),
                        ] else ...[
                          Icon(Icons.star_outline,
                              size: 16, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Text(
                            'Pas encore d\'avis',
                            style: TextStyle(
                                color: Colors.grey[500], fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Adresse
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${establishment.quartier} · ${establishment.address}',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    // Distance si disponible
                    if (establishment.distance != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Text(
                          'À ${establishment.distance!.toStringAsFixed(1)} km',
                          style: TextStyle(
                            color: Colors.orange[800],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    // ✅ Pas de .animate() ici — géré par le parent HomeScreen
    // pour éviter les animations en boucle infinie
  }
}