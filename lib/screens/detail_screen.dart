import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/establishment.dart';
import '../models/review.dart';
import '../services/review_service.dart';
import '../services/photo_service.dart';
import '../widgets/review_form.dart';
import '../widgets/reviews_list.dart';
import '../widgets/photo_upload_widget.dart';
import '../widgets/photo_gallery_widget.dart';
import '../widgets/detail_screen_skeleton.dart';

class DetailScreen extends StatefulWidget {
  final Establishment establishment;

  const DetailScreen({super.key, required this.establishment});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ReviewService _reviewService = ReviewService();
  final PhotoService _photoService = PhotoService();
  List<Review> _reviews = [];
  List<String> _photos = [];
  bool _isLoadingReviews = false;
  bool _isLoadingPhotos = false;
  bool _showReviewForm = false;
  bool _showPhotoUpload = false;

  @override
  void initState() {
    super.initState();
    _loadReviews();
    _loadPhotos();
  }

  Future<void> _loadReviews() async {
    setState(() => _isLoadingReviews = true);
    try {
      final reviews = await _reviewService.getReviews(widget.establishment.id);
      if (mounted) setState(() => _reviews = reviews);
    } catch (e) {
      debugPrint('❌ Erreur chargement avis: $e');
    } finally {
      if (mounted) setState(() => _isLoadingReviews = false);
    }
  }

  Future<void> _loadPhotos() async {
    setState(() => _isLoadingPhotos = true);
    try {
      final photos = await _photoService.getPhotos(widget.establishment.id);
      if (mounted) setState(() => _photos = photos);
    } catch (e) {
      debugPrint('❌ Erreur chargement photos: $e');
    } finally {
      if (mounted) setState(() => _isLoadingPhotos = false);
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'appeler ce numéro')),
        );
      }
    }
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final Uri launchUri = Uri(scheme: 'https', host: 'wa.me', path: cleanNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir WhatsApp')),
        );
      }
    }
  }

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

  // ✅ Label avis basé sur les vrais avis chargés (pas totalReviews seed)
  String get _reviewsLabel {
    final count = _reviews.length;
    if (count == 0) return 'Aucun avis';
    return '$count avis';
  }

  // ✅ Rating calculé depuis les vrais avis, pas depuis la base seed
  String get _ratingLabel {
    if (_reviews.isEmpty) return '–';
    final avg = _reviews.map((r) => r.rating).reduce((a, b) => a + b) /
        _reviews.length;
    return avg.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingPhotos || _isLoadingReviews) {
      return DetailScreenSkeleton();
    }

    final category = widget.establishment.category;
    final categoryIcon = _getCategoryIcon(category);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.establishment.name),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Partage à venir...')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Image principale avec icône adaptée à la catégorie
            SizedBox(
              height: 250,
              width: double.infinity,
              child: widget.establishment.images != null &&
                      widget.establishment.images!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: widget.establishment.images!.first,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[200],
                        child: Icon(categoryIcon, size: 80, color: Colors.grey),
                      ),
                    ).animate().scale(duration: 600.ms)
                  : Container(
                      color: Colors.grey[200],
                      child: Icon(categoryIcon, size: 80, color: Colors.grey),
                    ),
            ).animate().shimmer(duration: 600.ms),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom
                  Text(
                    widget.establishment.name,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2, end: 0),
                  const SizedBox(height: 6),

                  // ✅ Badge catégorie
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category,
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ).animate().fadeIn(delay: 250.ms),
                  const SizedBox(height: 12),

                  // ✅ Rating calculé depuis les vrais avis
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color:
                            _reviews.isEmpty ? Colors.grey[300] : Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _ratingLabel,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _reviews.isEmpty
                            ? 'Aucun avis'
                            : '(${_reviews.length} avis)',
                        style: TextStyle(
                            color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 16),

                  // Description
                  const Text('Description',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold))
                      .animate()
                      .fadeIn(delay: 400.ms),
                  const SizedBox(height: 8),
                  Text(
                    widget.establishment.description,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ).animate().fadeIn(delay: 500.ms),
                  const SizedBox(height: 16),

                  // Adresse
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.establishment.address,
                                style: const TextStyle(fontSize: 15)),
                            Text(widget.establishment.quartier,
                                style:
                                    TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 600.ms),
                  const SizedBox(height: 16),

                  // Téléphone
                  if (widget.establishment.phone != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.phone,
                            color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Text(widget.establishment.phone!,
                            style: const TextStyle(fontSize: 15)),
                      ],
                    ).animate().fadeIn(delay: 700.ms),
                    const SizedBox(height: 16),
                  ],

                  // Boutons Appeler / WhatsApp
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.establishment.phone != null
                              ? () => _makePhoneCall(
                                  widget.establishment.phone!)
                              : null,
                          icon: const Icon(Icons.phone, size: 18),
                          label: const Text('Appeler'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ).animate().fadeIn(delay: 800.ms).scale(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.establishment.whatsapp != null
                              ? () => _openWhatsApp(
                                  widget.establishment.whatsapp!)
                              : null,
                          icon: const Icon(Icons.chat, size: 18),
                          label: const Text('WhatsApp'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ).animate().fadeIn(delay: 900.ms).scale(),
                    ],
                  ),

                  // Galerie photos
                  const SizedBox(height: 24),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  if (_photos.isNotEmpty) ...[
                    const Text('Photos',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    PhotoGalleryWidget(photoUrls: _photos)
                        .animate()
                        .fadeIn(delay: 1000.ms)
                        .slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 8),
                  ],

                  Center(
                    child: TextButton.icon(
                      onPressed: () => setState(
                          () => _showPhotoUpload = !_showPhotoUpload),
                      icon: Icon(_showPhotoUpload
                          ? Icons.close
                          : Icons.add_a_photo),
                      label: Text(_showPhotoUpload
                          ? 'Fermer'
                          : 'Ajouter des photos'),
                    ),
                  ).animate().fadeIn(),

                  if (_showPhotoUpload)
                    PhotoUploadWidget(
                      establishmentId: widget.establishment.id,
                      onPhotosUploaded: () {
                        setState(() => _showPhotoUpload = false);
                        _loadPhotos();
                      },
                    ).animate().fadeIn(),

                  // Section avis
                  const SizedBox(height: 24),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ✅ Compte les vrais avis (pas totalReviews)
                      Text(
                        _reviewsLabel,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(
                            () => _showReviewForm = !_showReviewForm),
                        icon: Icon(
                            _showReviewForm ? Icons.close : Icons.edit),
                        label: Text(_showReviewForm
                            ? 'Annuler'
                            : 'Laisser un avis'),
                      ),
                    ],
                  ).animate().fadeIn(),

                  if (_showReviewForm)
                    ReviewForm(
                      establishmentId: widget.establishment.id,
                      onReviewSubmitted: () {
                        setState(() => _showReviewForm = false);
                        _loadReviews();
                      },
                    ).animate().fadeIn(),

                  // ✅ État vide avec invitation à laisser un avis
                  if (_reviews.isEmpty && !_showReviewForm)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.rate_review_outlined,
                                size: 52, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            Text(
                              'Sois le premier à laisser un avis !',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(),

                  if (_reviews.isNotEmpty)
                    ReviewsList(reviews: _reviews)
                        .animate()
                        .fadeIn(delay: 1100.ms)
                        .slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}