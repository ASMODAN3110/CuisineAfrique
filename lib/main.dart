import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'firebase_options.dart';
import 'test_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cuisine Africaine',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const CuisineAfricainePage(),
    );
  }
}

class CuisineAfricainePage extends StatefulWidget {
  const CuisineAfricainePage({super.key});

  @override
  State<CuisineAfricainePage> createState() => _CuisineAfricainePageState();
}

class _CuisineAfricainePageState extends State<CuisineAfricainePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _paysController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _analytics.logAppOpen();
  }

  /// 🔹 Fonction pour tester la connexion Firestore
  Future<void> _testerFirestore() async {
    try {
      await _firestore.collection('tests').add({
        'message': 'Test Firestore réussi 🎯',
        'timestamp': DateTime.now(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Firestore fonctionne !')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('❌ Erreur Firestore : $e')));
      }
    }
  }

  /// 🔹 Fonction pour ajouter une recette
  Future<void> _ajouterRecette() async {
    if (_nomController.text.isNotEmpty &&
        _paysController.text.isNotEmpty &&
        _ingredientsController.text.isNotEmpty) {
      try {
        await _firestore.collection('recettes').add({
          'nom': _nomController.text,
          'pays': _paysController.text,
          'ingredients': _ingredientsController.text
              .split(',')
              .map((e) => e.trim())
              .toList(),
          'date_creation': FieldValue.serverTimestamp(),
        });

        await _analytics.logEvent(
          name: 'recette_ajoutee',
          parameters: {'pays': _paysController.text},
        );

        _nomController.clear();
        _paysController.clear();
        _ingredientsController.clear();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Recette ajoutée avec succès !')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍽️ Cuisine Africaine'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Tester Firestore',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TestFirestorePage(),
                ),
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ajouter une nouvelle recette',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nomController,
                      decoration: const InputDecoration(
                        labelText: 'Nom du plat',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.restaurant),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _paysController,
                      decoration: const InputDecoration(
                        labelText: 'Pays d\'origine',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _ingredientsController,
                      decoration: const InputDecoration(
                        labelText: 'Ingrédients (séparés par des virgules)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.shopping_cart),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _ajouterRecette,
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter la recette'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Recettes existantes',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('recettes')
                    .orderBy('date_creation', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('Aucune recette trouvée. Ajoutez-en une !'),
                    );
                  }

                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final doc = snapshot.data!.docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(
                            Icons.restaurant_menu,
                            color: Colors.orange,
                          ),
                          title: Text(
                            data['nom'] ?? 'Sans nom',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Pays: ${data['pays'] ?? 'Non spécifié'}'),
                              if (data['ingredients'] != null)
                                Text(
                                  'Ingrédients: ${(data['ingredients'] as List).join(', ')}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomController.dispose();
    _paysController.dispose();
    _ingredientsController.dispose();
    super.dispose();
  }
}
