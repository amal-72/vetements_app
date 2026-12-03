# Vêtements App

Application Flutter Web (Firebase Cloud Firestore) pour acheter des vêtements.  
TP2 MIAGE - EMSI.

## Lancer le projet

1. `flutter pub get`
2. Renseigner la clé Gemini dans `lib/config/secrets.dart` (`geminiKey`).  
   La clé est fournie séparément dans le mail de rendu.
3. `flutter run -d chrome`

Sans clé Gemini, tout fonctionne sauf la détection automatique de la catégorie dans le formulaire d'ajout d'un vêtement (US#6).

## Comptes de test

| Login | Password |
| Alice | 1234 |
| bob   | 5678 |

Attention aux majuscules : le login est sensible à la casse.

## Fonctionnalités

- [x] US#1 : Login (vérification en base, application stable si échec ou champs vides)
- [x] US#2 : Liste des vêtements (BottomNavigationBar Acheter / Panier / Profil)
- [x] US#3 : Détail d'un vêtement et ajout au panier (en base)
- [x] US#4 : Panier avec total général et suppression par la croix
- [x] US#5 : Profil modifiable (login en lecture seule, password masqué, code postal numérique), bouton Valider et Se déconnecter
- [x] US#6 : Ajout d'un vêtement avec détection IA de la catégorie

## Choix techniques

- **Base de données** : Cloud Firestore, collections `users` et `clothes`.
- **IA (US#6)** : API Gemini (modèle `gemini-3.5-flash-lite`). L'image est envoyée au modèle, qui renvoie une catégorie parmi : Pantalon, Short, Haut, Veste, Robe, Chaussures. Le champ Catégorie est non éditable et rempli automatiquement.
- **Images ajoutées** : redimensionnées puis stockées en base64 dans Firestore.
- **Architecture** : `models/`, `services/`, `screens/`, `widgets/`, `theme/`. La détection de catégorie passe par une interface (`CategoryDetector`), ce qui permet de remplacer Gemini par un autre modèle sans modifier le formulaire.