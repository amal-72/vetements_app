# Vêtements App

Application de vente de vêtements développée avec **Flutter Web** et **Firebase Cloud Firestore**.
TP2 - MIAGE - EMSI.

L'application permet de se connecter, de parcourir une liste de vêtements, de consulter le détail
d'une pièce, de gérer un panier, de modifier son profil et d'ajouter un nouveau vêtement dont la
**catégorie est détectée automatiquement par une IA (Gemini)**.

---

## Comptes de test

| Login | Mot de passe |
|-------|--------------|
| `Alice` | `1234` |
| `bob` | `5678` |

Le login : `Alice` s'écrit avec une majuscule, `bob` en minuscules.

---

## Utilisation de l'application

### Navigateur : Google Chrome uniquement

L'application est conçue et testée **uniquement sur Google Chrome** (Flutter Web). Les plateformes
Android, iOS et Windows ne sont pas configurées pour ce projet.

### Lancement

```bash
flutter pub get
flutter run -d chrome
```

### Clé Gemini (nécessaire pour la détection IA)

La détection automatique de la catégorie (US#6) utilise l'API **Gemini**. Pour des raisons de sécurité,
**la clé n'est pas publiée dans le dépôt** : le fichier `lib/config/secrets.dart` contient une clé vide.

Pour activer l'IA :

1. Ouvrir `lib/config/secrets.dart`.
2. Coller la clé fournie dans le mail de rendu :

```dart
class Secrets {
  static const geminiKey = 'COLLER_LA_CLE_ICI';
}
```

3. Relancer complètement l'application (`q` puis `flutter run -d chrome`).

Sans cette clé, toutes les fonctionnalités marchent, sauf la détection automatique de la catégorie
dans le formulaire d'ajout d'un vêtement.

---

## Fonctionnalités réalisées

| User Story | Description | État |
|------------|-------------|------|
| US#1 | Login (vérification en base, application stable si l'utilisateur n'existe pas ou si les champs sont vides) | Réalisée |
| US#2 | Liste des vêtements, barre de navigation Acheter / Panier / Profil | Réalisée |
| US#3 | Détail d'un vêtement, boutons Retour et Ajouter au panier (enregistré en base) | Réalisée |
| US#4 | Panier avec total général et suppression d'un article par la croix | Réalisée |
| US#5 | Profil modifiable (login en lecture seule, mot de passe masqué, code postal numérique), boutons Valider et Se déconnecter | Réalisée |
| US#6 | Ajout d'un vêtement depuis le profil, catégorie non éditable détectée par l'IA à partir de l'image | Réalisée |

---

## Intelligence artificielle (US#6)

- **Modèle utilisé** : Gemini (`gemini-3.5-flash-lite`), appelé via l'API REST Google.
- **Principe** : l'utilisateur choisit une image, qui est envoyée à Gemini avec la consigne de répondre par
  un seul mot parmi : `Pantalon`, `Short`, `Haut`, `Veste`, `Robe`, `Chaussures`.
- **Résultat** : la réponse remplit automatiquement le champ **Catégorie**, qui n'est pas éditable.
- **Stockage des images ajoutées** : l'image est redimensionnée (600 px de large) puis enregistrée en
  **base64** directement dans Firestore (champ `imageUrl`).
- **Architecture** : la détection passe par une interface (`CategoryDetector`). Gemini pourrait être
  remplacé par un autre modèle sans modifier le formulaire.

---

## Images utilisées pour les vêtements du site

Les vêtements de la collection `clothes` utilisent les images suivantes (stockées par URL).

| Vêtement | Lien de l'image |
|----------|-----------------|
| Pantalon chino noir | https://www.tedwilliamsmenswear.com/cdn/shop/files/mtrs3112-buaa-1_942d6a5b-c5cf-4cc9-92f3-8000dd0d4e44-Photoroom.jpg?v=1761653132&width=1200 |
| Jean bleu | https://hips.hearstapps.com/hmg-prod/images/capture-2020-11-08-11-13-40-2-1604831116.png?crop=1xw:1xh;center,top |
| Chemise bleue | https://tse4.mm.bing.net/th/id/OIP.2_ZkD8-1NAgs_GCsdgWvngHaLH?r=0&w=2333&h=3500&rs=1&pid=ImgDetMain&o=7&rm=3 |
| Pull en laine | https://tse3.mm.bing.net/th/id/OIP.mdYKk-DyRqtAKpv-yRMoaQHaJ4?r=0&rs=1&pid=ImgDetMain&o=7&rm=3 |
| Short de sport | https://tse1.mm.bing.net/th/id/OIP.9sYnJfx60yeieKeEGiPzOQHaHa?r=0&rs=1&pid=ImgDetMain&o=7&rm=3 |
| Veste en jean | https://tse4.mm.bing.net/th/id/OIP.TsffyugvcgNbhsXtr3eCVgHaHu?r=0&rs=1&pid=ImgDetMain&o=7&rm=3 |
| T-shirt noir basique | https://tse1.mm.bing.net/th/id/OIP.CZIwlMXxvlL4qTYXUiSkqwHaH1?r=0&rs=1&pid=ImgDetMain&o=7&rm=3 |

### Vêtements ajoutés avec le formulaire (US#6, images importées)

Deux vêtements ont été ajoutés depuis l'application, avec une image importée depuis l'ordinateur. Leur
image est stockée en base64 (valeur commençant par `data:image/...`) et non par une URL.

| Vêtement | Image | Catégorie |
|----------|-------|-----------|
| Jean straight | Image importée (base64, format JPEG) | Pantalon |
| T-shirt blanc Lefties | Image importée (base64) | Haut |

---

## Structure du projet

```
lib/
  main.dart                       Point d'entrée, initialisation de Firebase
  firebase_options.dart           Configuration Firebase (généré par FlutterFire)
  config/secrets.dart             Clé Gemini (vide dans le dépôt)
  models/                         app_user.dart, clothing.dart
  services/                       auth, panier, vêtements, profil, détection de catégorie
  screens/                        login, accueil, acheter, détail, panier, profil, ajout
  widgets/clothing_image.dart     Affichage d'une image (URL ou base64)
  theme/app_theme.dart            Thème graphique de l'application
```

### Base de données (Cloud Firestore)

- **`users`** : `login`, `password`, `birthday`, `address`, `zipCode`, `city`, `cart` (liste d'identifiants
  de vêtements)
- **`clothes`** : `title`, `imageUrl`, `category`, `size`, `brand`, `price`
