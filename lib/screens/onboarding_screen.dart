import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:animate_do/animate_do.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // ✅ Couleurs SunuSpot (Drapeau Sénégal) - définies en const
  static const Color senegalGreen = Color(0xFF00853F);
  static const Color senegalYellow = Color(0xFFFDEF42);
  static const Color senegalRed = Color(0xFFE31B23);

  final List<Map<String, dynamic>> _onboardingData = [
    {
      'title': 'Découvre les meilleurs restaurants',
      'description': 'Explore une sélection des meilleurs restaurants de Dakar et trouve ton prochain coup de cœur',
      'image': Icons.restaurant_menu,
      'color': senegalGreen,  // ✅ Utilise la const locale
    },
    {
      'title': 'Avis authentiques',
      'description': 'Consulte les avis de la communauté et partage ton expérience pour aider les autres',
      'image': Icons.star_rate,
      'color': senegalYellow,  // ✅ Utilise la const locale
    },
    {
      'title': 'Localisation facile',
      'description': 'Trouve les restaurants près de chez toi avec la carte interactive et la géolocalisation',
      'image': Icons.location_on,
      'color': senegalGreen,  // ✅ Utilise la const locale
    },
    {
      'title': 'Contact direct',
      'description': 'Appelle ou contacte les restaurants directement sur WhatsApp en un seul clic',
      'image': Icons.phone_android,
      'color': senegalRed,  // ✅ Utilise la const locale
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _skipOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background décoratif
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  senegalGreen.withOpacity(0.05),  // ✅ Correction : pas de .shade50
                  Colors.white,
                ],
              ),
            ),
          ),

          // Contenu principal
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Align(
                  alignment: Alignment.topRight,
                  child: FadeInDown(
                    child: TextButton(
                      onPressed: _skipOnboarding,
                      child: Text(
                        'Passer',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                // PageView avec les slides
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _onboardingData.length,
                    itemBuilder: (context, index) {
                      return _buildPage(
                        context,
                        _onboardingData[index],
                        index,
                      );
                    },
                  ),
                ),

                // Indicateurs et bouton suivant
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      // Indicateurs de progression
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _onboardingData.length,
                            (index) => _buildDot(index),
                          ),
                        ),
                      ),
                      
                      // Bouton suivant/terminer
                      FadeInUp(
                        delay: Duration(milliseconds: 300 + (_currentPage * 100)),
                        child: ElevatedButton(
                          onPressed: _currentPage == _onboardingData.length - 1
                              ? _finishOnboarding
                              : () {
                                  _pageController.nextPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: senegalGreen,  // ✅ Couleur SunuSpot
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currentPage == _onboardingData.length - 1
                                    ? 'Commencer'
                                    : 'Suivant',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                _currentPage == _onboardingData.length - 1
                                    ? Icons.check
                                    : Icons.arrow_forward,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(
    BuildContext context,
    Map<String, dynamic> data,
    int index,
  ) {
    final Color color = data['color'] as Color;
    
    return FadeInRight(
      delay: Duration(milliseconds: 200 + (index * 100)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône animée
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  data['image'],
                  size: 120,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 48),

            // Titre
            FadeInUp(
              delay: Duration(milliseconds: 400 + (index * 100)),
              child: Text(
                data['title'],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Description
            FadeInUp(
              delay: Duration(milliseconds: 600 + (index * 100)),
              child: Text(
                data['description'],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: _currentPage == index ? 32 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: _currentPage == index
            ? senegalGreen  // ✅ Couleur SunuSpot
            : Colors.grey[300],
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}