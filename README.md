# 🍽️ Cuisine Africaine

Application mobile Flutter pour découvrir, partager et gérer des recettes de cuisine africaine. Cette application permet aux utilisateurs d'ajouter des recettes avec leurs ingrédients et pays d'origine, et de consulter une base de données de recettes en temps réel.

## 📱 Fonctionnalités

- **Ajout de recettes** : Créez et partagez vos recettes de cuisine africaine avec :
  - Nom du plat
  - Pays d'origine
  - Liste des ingrédients
  
- **Consultation en temps réel** : Visualisez toutes les recettes disponibles dans une liste mise à jour automatiquement

- **Base de données cloud** : Toutes les recettes sont stockées dans Firebase Firestore pour un accès sécurisé et synchronisé

- **Analytics** : Suivi des événements utilisateur avec Firebase Analytics

## 🛠️ Technologies utilisées

- **Flutter** : Framework de développement multiplateforme
- **Dart** : Langage de programmation (SDK ^3.8.1)
- **Firebase** :
  - `firebase_core` : Configuration Firebase
  - `firebase_auth` : Authentification utilisateur
  - `cloud_firestore` : Base de données NoSQL en temps réel
  - `firebase_storage` : Stockage de fichiers
  - `firebase_analytics` : Analyse d'utilisation

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir installé :

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (version compatible avec SDK ^3.8.1)
- [Dart SDK](https://dart.dev/get-dart) (inclus avec Flutter)
- Un éditeur de code (VS Code, Android Studio, ou IntelliJ IDEA)
- Un compte Firebase avec un projet configuré
- Pour Android : Android Studio et SDK Android
- Pour iOS : Xcode (sur macOS uniquement)

## 🚀 Installation

1. **Cloner le dépôt**
   ```bash
   git clone <url-du-depot>
   cd cuisine_afrique
   ```

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Configuration Firebase**
   
   Le projet est déjà configuré avec Firebase. Les fichiers de configuration sont présents dans :
   - `android/app/google-services.json` (Android)
   - `lib/firebase_options.dart` (configuration multi-plateforme)
   
   Si vous devez reconfigurer Firebase pour votre propre projet :
   ```bash
   flutterfire configure
   ```

4. **Lancer l'application**
   
   Pour Android :
   ```bash
   flutter run
   ```
   
   Pour une plateforme spécifique :
   ```bash
   flutter run -d android
   flutter run -d ios
   flutter run -d web
   flutter run -d windows
   ```

## 📁 Structure du projet

```
cuisine_afrique/
├── lib/
│   ├── main.dart              # Point d'entrée de l'application
│   └── firebase_options.dart   # Configuration Firebase
├── android/                    # Configuration Android
├── ios/                        # Configuration iOS
├── web/                        # Configuration Web
├── windows/                    # Configuration Windows
├── macos/                      # Configuration macOS
├── linux/                      # Configuration Linux
├── Ressources/                 # Documents de référence du projet
├── pubspec.yaml               # Dépendances et configuration
└── README.md                  # Ce fichier
```

## 🔧 Configuration Firebase

Le projet utilise Firebase pour :
- **Firestore** : Stockage des recettes dans la collection `recettes`
- **Analytics** : Suivi des événements (ex: `recette_ajoutee`)
- **Auth** : Authentification utilisateur (préparé pour future implémentation)
- **Storage** : Stockage de fichiers (préparé pour images de recettes)

### Structure des données Firestore

Collection `recettes` :
```dart
{
  'nom': String,              // Nom du plat
  'pays': String,             // Pays d'origine
  'ingredients': List<String>, // Liste des ingrédients
  'date_creation': Timestamp  // Date de création
}
```

## 📝 Commandes utiles

```bash
# Vérifier l'installation Flutter
flutter doctor

# Analyser le code
flutter analyze

# Formater le code
flutter format .

# Exécuter les tests
flutter test

# Construire l'application
flutter build apk          # Android APK
flutter build appbundle    # Android App Bundle
flutter build ios          # iOS
flutter build web          # Web
flutter build windows      # Windows

# Nettoyer le projet
flutter clean
```

## 🎨 Interface utilisateur

L'application utilise Material Design 3 avec un thème basé sur la couleur orange, évoquant les saveurs chaleureuses de la cuisine africaine.

## 🔐 Sécurité

- Les clés API Firebase sont publiques par design (selon les pratiques Firebase)
- Pour la production, configurez les règles de sécurité Firestore appropriées
- Les fichiers sensibles comme `google-services.json` peuvent être ignorés selon votre stratégie de déploiement

## 📱 Plateformes supportées

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ⚠️ Linux (Firebase non configuré, mais supportable)

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. Forkez le projet
2. Créez une branche pour votre fonctionnalité (`git checkout -b feature/AmazingFeature`)
3. Committez vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Pushez vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est privé et non publié sur pub.dev (voir `publish_to: 'none'` dans `pubspec.yaml`).

## 👨‍💻 Auteur

Développé dans le cadre d'un projet de formation personnelle.

## 🔮 Évolutions futures

- Authentification utilisateur complète
- Upload d'images pour les recettes
- Recherche et filtrage des recettes
- Favoris et collections personnelles
- Mode hors ligne
- Partage de recettes
- Notifications push

---

**Note** : Ce projet est en développement actif. Les fonctionnalités peuvent évoluer.
