import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TestFirestorePage extends StatefulWidget {
  const TestFirestorePage({super.key});

  @override
  State<TestFirestorePage> createState() => _TestFirestorePageState();
}

class _TestFirestorePageState extends State<TestFirestorePage> {
  bool _isTesting = false;
  String? _resultatTest;
  bool? _testReussi;
  String? _detailsErreur;

  // Fonction complète pour tester la connexion Firebase
  Future<void> _testerConnexion() async {
    setState(() {
      _isTesting = true;
      _resultatTest = null;
      _testReussi = null;
      _detailsErreur = null;
    });

    try {
      final firestore = FirebaseFirestore.instance;

      // 1. Test d'écriture
      final docRef = firestore.collection('tests').doc('test_connexion');
      await docRef.set({
        'message': 'Test de connexion Firebase',
        'timestamp': FieldValue.serverTimestamp(),
        'date_test': DateTime.now().toIso8601String(),
        'statut': 'test_en_cours',
      });

      // 2. Attendre un peu pour que le timestamp serveur soit traité
      await Future.delayed(const Duration(milliseconds: 500));

      // 3. Test de lecture
      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) {
        throw Exception('Le document n\'a pas été créé');
      }

      final data = docSnapshot.data();

      // 4. Vérifier que le timestamp serveur a été traité
      final timestamp = data?['timestamp'];
      if (timestamp == null) {
        throw Exception('Le timestamp serveur n\'a pas été enregistré');
      }

      // 5. Mettre à jour le statut pour confirmer le succès
      await docRef.update({
        'statut': 'test_reussi',
        'resultat': '✅ Connexion Firebase fonctionnelle',
      });

      setState(() {
        _testReussi = true;
        _resultatTest =
            '✅ Connexion Firebase réussie !\n'
            '• Écriture: OK\n'
            '• Lecture: OK\n'
            '• Timestamp serveur: OK\n'
            '• Document ID: ${docRef.id}';
        _isTesting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Test réussi ! Connexion Firebase fonctionnelle.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e, stackTrace) {
      setState(() {
        _testReussi = false;
        _resultatTest = '❌ Erreur lors du test';
        _detailsErreur = 'Erreur: $e\n\nStack trace: $stackTrace';
        _isTesting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur : $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Firebase Firestore'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône principale
            Icon(
              _testReussi == true
                  ? Icons.check_circle
                  : _testReussi == false
                  ? Icons.error
                  : Icons.cloud_upload,
              size: 80,
              color: _testReussi == true
                  ? Colors.green
                  : _testReussi == false
                  ? Colors.red
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 32),

            // Titre
            Text(
              _testReussi == null
                  ? 'Test de connexion Firebase'
                  : _testReussi == true
                  ? '✅ Test réussi !'
                  : '❌ Test échoué',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _testReussi == true
                    ? Colors.green
                    : _testReussi == false
                    ? Colors.red
                    : null,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Description
            if (_testReussi == null)
              const Text(
                'Cliquez sur le bouton pour vérifier\nla connexion avec Firestore',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

            // Résultats du test
            if (_resultatTest != null) ...[
              const SizedBox(height: 24),
              Card(
                color: _testReussi == true
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _testReussi == true ? 'Résultats du test' : 'Erreur',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _resultatTest!,
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (_detailsErreur != null) ...[
                        const SizedBox(height: 12),
                        ExpansionTile(
                          title: const Text('Détails de l\'erreur'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                _detailsErreur!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),

            // Bouton de test
            ElevatedButton.icon(
              onPressed: _isTesting ? null : _testerConnexion,
              icon: _isTesting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.check_circle),
              label: Text(
                _isTesting ? 'Test en cours...' : 'Tester la connexion',
                style: const TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                backgroundColor: _testReussi == true
                    ? Colors.green
                    : _testReussi == false
                    ? Colors.red
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
