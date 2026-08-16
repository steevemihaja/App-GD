# EcoDéchets — Application mobile de collecte et gestion des déchets

Application Flutter permettant aux citoyens de demander des collectes de
déchets, de signaler des dépôts sauvages géolocalisés, et aux
agents/administrateurs de planifier les tournées et suivre l'état des
collectes depuis un tableau de bord.

## 1. Fonctionnalités

| Fonctionnalité | Description |
|---|---|
| **Authentification & rôles** | Inscription / connexion, 3 rôles : `citoyen`, `agent`, `admin` |
| **Demande de collecte** | Formulaire (type de déchet, adresse, date souhaitée, description) + géolocalisation |
| **Géolocalisation** | Récupération de la position GPS (`geolocator`) pour les demandes et les signalements |
| **Planning** | Création de créneaux de collecte par zone, assignés à un agent (CRUD, réservé agent/admin) |
| **Signalement de dépôts sauvages** | Description, gravité, position GPS, photo (caméra) |
| **Suivi de collecte** | Changement de statut (en attente → planifiée → en cours → terminée / annulée) |
| **Tableau de bord** | Statistiques (total, en attente, en cours, terminées) + graphique de répartition |
| **Recherche et filtrage** | Sur les listes de collectes (statut, type) et signalements (gravité, statut) |
| **Notifications** | Notifications locales lors de l'envoi d'une demande / changement de statut |

## 2. Architecture du projet

```
lib/
├── main.dart                  # Point d'entrée, injection des providers, routage racine
├── models/                    # Modèles Dart (entités métier)
│   ├── utilisateur.dart
│   ├── demande_collecte.dart
│   ├── depot_sauvage.dart
│   └── planning_collecte.dart
├── services/                  # Accès aux données (SQLite, géoloc, notifications, auth)
│   ├── database_service.dart  # Initialisation SQLite + schéma des tables
│   ├── auth_service.dart      # Inscription / connexion / session (hash SHA-256)
│   ├── collecte_service.dart  # CRUD + recherche des demandes de collecte
│   ├── depot_service.dart     # CRUD + recherche des signalements
│   ├── planning_service.dart  # CRUD du planning
│   ├── geolocalisation_service.dart
│   └── notification_service.dart
├── providers/                 # Gestion d'état (Provider / ChangeNotifier)
│   ├── auth_provider.dart
│   ├── collecte_provider.dart
│   ├── depot_provider.dart
│   └── planning_provider.dart
├── screens/                   # Écrans, organisés par domaine
│   ├── auth/                  # Connexion, inscription
│   ├── dashboard/             # Tableau de bord + navigation par onglets
│   ├── collecte/              # Liste, formulaire, détail des demandes
│   ├── signalement/           # Liste, formulaire, détail des dépôts sauvages
│   ├── planning/               # Liste et formulaire de planification
│   └── profil/                # Profil utilisateur, déconnexion
├── widgets/                   # Composants réutilisables (badges, cartes stats, états)
└── utils/                     # Thème, validateurs de formulaires
```

**Flux de données** : `Screen` → `Provider` (state) → `Service` → `SQLite`
(`sqflite`). Chaque écran observe son provider via `context.watch` /
`context.read` (package `provider`), qui notifie automatiquement l'UI après
chaque opération CRUD.

### Extension vers une architecture backend (optionnel)

Le projet est prêt à être connecté à une API REST (Symfony ou Node.js) :

```
Flutter Mobile → API REST → Backend → PostgreSQL
              ↘ Firebase Notifications (push)
```

Pour brancher un backend :
1. Créer un `ApiService` (http package déjà inclus dans `pubspec.yaml`) avec
   les mêmes signatures que les `*_service.dart` actuels (`creer`,
   `listerToutes`, `modifier`, `supprimer`...).
2. Remplacer l'appel à `DatabaseService`/`sqflite` par des appels HTTP vers
   l'API, en gérant le token JWT (stocké via `shared_preferences`).
3. Remplacer `NotificationService` (local) par `firebase_messaging` pour du
   push distant si besoin.

## 3. Comptes de démonstration

| Rôle | Email | Mot de passe |
|---|---|---|
| Administrateur | `admin@ecodechets.mg` | `admin123` |
| Citoyen / Agent | à créer via l'écran **Inscription** | — |

## 4. Installation

### Prérequis
- Flutter SDK ≥ 3.22 (Dart ≥ 3.3) — https://docs.flutter.dev/get-started/install
- Un émulateur Android/iOS ou un appareil physique
- Xcode (pour iOS) et/ou Android Studio (pour Android)

### Étapes

```bash
# 1. Cloner le dépôt
git clone <url-du-repo>
cd ecodechets

# 2. Générer les dossiers de plateforme (android/, ios/) si absents
flutter create .

# 3. Installer les dépendances
flutter pub get

# 4. Lancer l'application sur un émulateur/appareil connecté
flutter run
```

### Permissions natives à déclarer

**Android** (`android/app/src/main/AndroidManifest.xml`, avant `<application>`) :
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

**iOS** (`ios/Runner/Info.plist`) :
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>L'application a besoin de votre position pour localiser vos demandes de collecte et signalements.</string>
<key>NSCameraUsageDescription</key>
<string>L'application utilise l'appareil photo pour joindre une photo à vos signalements.</string>
```

## 5. Utilisation

1. **Connexion / Inscription** : créez un compte citoyen (ou connectez-vous
   avec le compte admin de démonstration).
2. **Tableau de bord** : vue d'ensemble de vos demandes et statistiques.
3. **Demander une collecte** : bouton "+" dans l'onglet Collectes, remplissez
   le formulaire, localisez-vous via GPS, choisissez une date.
4. **Signaler un dépôt sauvage** : onglet Signalements → bouton flottant,
   décrivez le dépôt, indiquez sa gravité, localisez-le, ajoutez une photo.
5. **Planning** (agent/admin) : créez des créneaux de collecte par zone et
   assignez-les à un agent.
6. **Suivi** : ouvrez une demande ou un signalement pour changer son statut
   (agent/admin) ; le citoyen reçoit une notification locale.
7. **Recherche/filtrage** : barre de recherche + chips de filtre en haut des
   listes de collectes et de signalements.

## 6. Base de données locale (SQLite)

Tables créées automatiquement au premier lancement (`database_service.dart`) :
`utilisateurs`, `demandes_collecte`, `depots_sauvages`, `plannings`.

## 7. Git / GitHub

```bash
git init
git add .
git commit -m "Initial commit - EcoDéchets Flutter app"
git branch -M main
git remote add origin <url-de-votre-repo-github>
git push -u origin main
```

## 8. Documentation complémentaire

Le dossier [`documentation/`](documentation/) contient les livrables suivants :
- **Diagrammes UML** : cas d'utilisation et classes (`documentation/diagrammes/`)
- **Maquettes des interfaces** : 6 écrans principaux (`documentation/maquettes/`)
- **Documentation technique complète** (Word) : architecture détaillée, diagrammes, maquettes et correspondance avec le cahier des charges (`documentation/Documentation_Technique_EcoDechets.docx`)
- **Support de présentation** (PowerPoint) pour la soutenance/démonstration (`documentation/presentation/`)

## 9. Limites connues / pistes d'amélioration

- La géolocalisation affiche les coordonnées brutes ; une intégration
  `google_maps_flutter` permettrait d'afficher une carte interactive.
- Le hash de mot de passe (SHA-256) est suffisant pour une démo locale mais
  devrait être remplacé par un mécanisme côté serveur (bcrypt/argon2 + JWT)
  en production avec l'API REST.
- Les photos de signalement sont stockées en local (chemin fichier) ; pour un
  usage multi-appareils, prévoir un upload vers un stockage backend (S3,
  Firebase Storage...).
