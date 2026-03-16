import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _newReviews = true;
  bool _promotions = true;
  bool _newRestaurants = false;
  bool _reminders = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FadeInDown(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.notifications_active, color: Colors.orange[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Gérez vos préférences de notifications',
                      style: TextStyle(color: Colors.orange[900]),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: _buildNotificationTile(
              icon: Icons.star_outline,
              title: 'Nouveaux avis',
              subtitle: 'Quand quelqu\'un donne un avis sur vos restaurants',
              value: _newReviews,
              onChanged: (value) {
                setState(() => _newReviews = value);
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _buildNotificationTile(
              icon: Icons.local_offer_outlined,
              title: 'Promotions',
              subtitle: 'Offres spéciales et réductions',
              value: _promotions,
              onChanged: (value) {
                setState(() => _promotions = value);
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: _buildNotificationTile(
              icon: Icons.restaurant_outlined,
              title: 'Nouveaux restaurants',
              subtitle: 'Découvrez les nouveaux établissements',
              value: _newRestaurants,
              onChanged: (value) {
                setState(() => _newRestaurants = value);
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: _buildNotificationTile(
              icon: Icons.access_time,
              title: 'Rappels',
              subtitle: 'Rappels pour vos réservations',
              value: _reminders,
              onChanged: (value) {
                setState(() => _reminders = value);
              },
            ),
          ),
          
          const SizedBox(height: 32),
          
          FadeInUp(
            delay: const Duration(milliseconds: 500),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Préférences enregistrées'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Enregistrer les préférences',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.orange[100],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.orange),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.orange,
        ),
      ),
    );
  }
}