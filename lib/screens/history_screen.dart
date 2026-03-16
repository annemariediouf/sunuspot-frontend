import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Données factices pour l'exemple
    final history = [
      {
        'name': 'Chez Fatou',
        'date': 'Aujourd\'hui',
        'quartier': 'Almadies',
      },
      {
        'name': 'Le Lagon 1',
        'date': 'Hier',
        'quartier': 'Ngor',
      },
      {
        'name': 'La Fourchette',
        'date': 'Il y a 3 jours',
        'quartier': 'Plateau',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des visites'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune visite pour le moment',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return FadeInUp(
                  delay: Duration(milliseconds: index * 100),
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.orange[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.restaurant,
                          color: Colors.orange,
                        ),
                      ),
                      title: Text(
                        item['name']!,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(item['quartier']!),
                          const SizedBox(height: 2),
                          Text(
                            item['date']!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      trailing: Icon(
                        Icons.chevron_right,
                        color: Colors.grey[400],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}