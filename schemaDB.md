# SchemaDB - Architecture des donnees DumuniFaso

## 1) Vision d'architecture

DumuniFaso utilise:
- `Firebase Auth` pour l'authentification (email/password, sessions, reset password).
- `Cloud Firestore` pour les donnees metier (utilisateurs, restaurants, plats, reservations, favoris, posts, chat, notifications).
- `Cloudinary` pour le stockage et la diffusion des fichiers (images principalement), a la place de Firebase Storage.

Objectif:
- Firebase gere l'identite + les donnees relationnelles.
- Cloudinary gere les assets (upload, CDN, transformations d'image, optimisation).

---

## 2) Authentification (Firebase Auth)

### Provider actuel
- Email / mot de passe.

### Mapping Auth -> Firestore
- `auth.uid` est la cle primaire de l'utilisateur dans `users/{uid}`.
- Les donnees profil et role sont dupliquees dans Firestore pour la logique metier.

### Flux standard
1. Inscription via Firebase Auth.
2. Creation/merge du document `users/{uid}`.
3. Si role `restaurant` ou `formateur`, creation/merge de `profiles/{uid}`.

---

## 3) Modele Firestore (collections)

## `users/{uid}`
Donnees de base utilisateur (source applicative principale cote profil).

Champs recommandes:
- `uid: string` (optionnel car deja dans l'ID)
- `name: string`
- `email: string`
- `phone: string`
- `role: string` (`client | restaurant | formateur | admin`)
- `avatar: string` (URL Cloudinary)
- `isActive: bool`
- `createdAt: timestamp`
- `updatedAt: timestamp`
- `lastLoginAt: timestamp`

## `profiles/{uid}`
Profil etendu pour entites visibles dans l'app (surtout restaurants/formateurs).

Champs recommandes:
- `ownerId: string` (uid)
- `role: string` (`restaurant | formateur`)
- `business_name: string`
- `description: string`
- `specialty: string`
- `city: string`
- `location: string`
- `address: string`
- `phone: string`
- `isOpen: bool`
- `rating: number`
- `reviews: number`
- `priceRange: string`
- `image: string` (cover URL Cloudinary)
- `gallery: string[]` (URLs Cloudinary)
- `features: string[]`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Sous-collection:
- `profiles/{restaurantId}/dailyMenus/{yyyy-MM-dd}`

Champs `dailyMenus`:
- `date: timestamp`
- `items: array<object>` avec:
  - `dishId: string?`
  - `name: string`
  - `price: number`
  - `description: string?`
  - `image: string?` (Cloudinary URL)
  - `isAvailable: bool`
- `updatedAt: timestamp`

## `dishes/{dishId}`
Catalogue plats/menus.

Champs recommandes:
- `name: string`
- `description: string`
- `price: number`
- `category: string`
- `restaurantId: string` (uid/profile id)
- `restaurantName: string`
- `city: string`
- `isAvailable: bool`
- `image: string` (Cloudinary URL)
- `tags: string[]`
- `createdAt: timestamp`
- `updatedAt: timestamp`

## `tutorials/{tutorialId}` et/ou `learning_tutorials/{id}`
Contenus d'apprentissage.

Champs recommandes:
- `title: string`
- `description: string`
- `instructorId: string`
- `instructorName: string`
- `durationMin: number`
- `level: string`
- `image: string` (Cloudinary URL)
- `videoUrl: string?` (Cloudinary video URL ou externe)
- `createdAt: timestamp`
- `updatedAt: timestamp`

Note: idealement fusionner vers une seule collection (`tutorials`) pour reduire la complexite.

## `reservations/{reservationId}`
Reservations client -> restaurant.

Champs recommandes:
- `userId: string`
- `userName: string`
- `restaurantId: string`
- `restaurantName: string`
- `date: timestamp`
- `time: string`
- `guests: number`
- `specialRequest: string?`
- `status: string` (`pending | confirmed | cancelled | completed`)
- `createdAt: timestamp`
- `updatedAt: timestamp`
- `cancelledAt: timestamp?`
- `confirmedAt: timestamp?`

## `favorites/{uid}`
Favoris centralises par utilisateur.

Champs (document racine):
- `restaurants: string[]`
- `recipes: string[]`
- `tutorials: string[]`
- `updatedAt: timestamp`

Sous-collections detail:
- `favorites/{uid}/restaurantDetails/{restaurantId}`
- `favorites/{uid}/recipeDetails/{recipeId}`
- `favorites/{uid}/tutorialDetails/{tutorialId}`

Ces sous-collections peuvent contenir un snapshot leger pour affichage rapide:
- `name/title`
- `image`
- `city/category`
- `savedAt`

## `community_posts/{postId}`
Publications communautaires.

Champs recommandes:
- `userId: string`
- `user: string`
- `avatar: string` (Cloudinary URL)
- `type: string` (`dish | recipe | restaurant | experience`)
- `text: string`
- `image: string?` (Cloudinary URL)
- `location: string?`
- `restaurantName: string?`
- `likesCount: number`
- `commentsCount: number`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Sous-collection:
- `community_posts/{postId}/comments/{commentId}`

Champs `comments`:
- `userId`, `user`, `avatar`, `text`, `createdAt`

## `community_groups/{groupId}`
Groupes communautaires (si actives).

Champs:
- `name`, `description`, `image`, `memberCount`, `createdAt`, `updatedAt`

## `conversations/{conversationId}`
Messagerie privee.

Champs recommandes:
- `participants: string[]` (uids)
- `participantNames: map`
- `lastMessage: string`
- `lastMessageType: string` (`text | image`)
- `lastMessageAt: timestamp`
- `lastMessageSenderId: string`
- `createdAt: timestamp`
- `updatedAt: timestamp`

Sous-collections:
- `conversations/{conversationId}/messages/{messageId}`
- `conversations/{conversationId}/typing/{uid}`

Champs `messages`:
- `senderId`, `senderName`, `type`, `text`, `imageUrl`, `createdAt`, `isRead`

## `notifications/{notificationId}`
Notifications utilisateur.

Champs recommandes:
- `userId: string`
- `type: string`
- `title: string`
- `body: string`
- `imageUrl: string?` (Cloudinary URL)
- `data: map` (ids metier)
- `isRead: bool`
- `createdAt: timestamp`

Option existante dans le code:
- `notifications/{restaurantId}/restaurantNotifications/{id}` (canal interne restaurant)

---

## 4) Strategie Cloudinary (sans Firebase Storage)

Tous les champs media (`image`, `avatar`, `gallery[]`, `imageUrl`) stockent des URLs Cloudinary.

## Dossiers Cloudinary recommandes
- `dumunifaso/avatars/`
- `dumunifaso/restaurants/`
- `dumunifaso/dishes/`
- `dumunifaso/tutorials/`
- `dumunifaso/community/`
- `dumunifaso/chat/`

## Format de donnee media recommande dans Firestore
Au lieu d'une simple string, vous pouvez migrer progressivement vers un objet:
- `media: {`
- `  url: string,`
- `  publicId: string,`
- `  width: number?,`
- `  height: number?,`
- `  format: string?,`
- `  bytes: number?,`
- `  provider: "cloudinary"`
- `}`

Pour compatibilite immediate avec le code actuel, gardez `image: string` puis ajoutez `imageMeta` plus tard.

## Upload flow recommande
1. App demande un `signature payload` a un backend securise (Cloud Function ou backend Node).
2. Backend signe la requete Cloudinary (timestamp, folder, public_id).
3. App upload direct vers Cloudinary.
4. App recupere `secure_url` + `public_id`.
5. App enregistre ces informations dans Firestore.

Important:
- Eviter l'upload non signe en production.
- Ne jamais exposer `API_SECRET` dans l'app mobile.

## Suppression / remplacement
- Quand une image est remplacee, supprimer l'ancien `public_id` via backend pour eviter les fichiers orphelins.
- Planifier un job de nettoyage periodique (assets non references en DB).

---

## 5) Index Firestore recommandes

A creer (minimum):
- `profiles`: `role ASC, city ASC`
- `profiles`: `role ASC, specialty ASC`
- `dishes`: `restaurantId ASC, createdAt DESC`
- `dishes`: `category ASC, createdAt DESC`
- `reservations`: `userId ASC, createdAt DESC`
- `reservations`: `restaurantId ASC, date ASC`
- `community_posts`: `createdAt DESC`
- `community_posts`: `type ASC, createdAt DESC`
- `conversations`: `participants ARRAY_CONTAINS, lastMessageAt DESC`
- `notifications`: `userId ASC, createdAt DESC`

---

## 6) Regles de securite (principes)

## Firestore rules - principes
- Un utilisateur lit/modifie `users/{uid}` seulement si `request.auth.uid == uid` (sauf admin).
- `profiles/{uid}` modifiable seulement par le proprietaire ou admin.
- `dishes` modifiable seulement par le restaurant proprietaire (`restaurantId == request.auth.uid`) ou admin.
- `reservations`:
  - creation par client connecte;
  - lecture par client proprietaire ou restaurant cible;
  - update statut par restaurant cible (ou admin), pas par n'importe qui.
- `favorites/{uid}` accessible uniquement au proprietaire.
- `community_posts`:
  - creation utilisateur connecte;
  - edition/suppression auteur ou admin.
- `conversations/messages` accessibles uniquement aux participants.
- `notifications` lisibles par proprietaire `userId`.

## Cloudinary security - principes
- Signature serveur obligatoire pour upload sensible.
- Limiter formats (`jpg`, `png`, `webp`), taille max et dossier cible.
- Utiliser transformations Cloudinary pour miniatures (performance mobile).

---

## 7) Conventions de donnees

- IDs Firestore: auto-id pour contenu (`dishes`, `reservations`, `posts`, `messages`).
- IDs utilisateurs/profils: `uid` Firebase Auth.
- Dates: toujours `FieldValue.serverTimestamp()` pour `createdAt/updatedAt`.
- Champs de statut: enum string normalisee (`pending`, `confirmed`, etc.).
- Denormalisation maitrisée: stocker `restaurantName`, `userName` pour lecture rapide.

---

## 8) Plan de migration Firebase Storage -> Cloudinary

1. Introduire un service media unique (`MediaService`) pour centraliser upload/delete.
2. Remplacer les uploads Firebase Storage dans:
- `add_dish_screen.dart`
- `community_screen.dart`
- `learning_screen.dart`
3. Continuer a lire les URLs existantes (compatibilite).
4. Migrer les anciens assets si necessaire (script batch) et mettre a jour les URLs en DB.
5. Supprimer progressivement la dependance `firebase_storage` du projet.

---

## 9) Resume decisionnel

- Oui a Firebase pour auth + DB transactionnelle + temps reel.
- Oui a Cloudinary pour tous les fichiers medias.
- Firestore stocke uniquement les metadonnees media + URLs CDN.
- Architecture cible: simple, scalable, moins couteuse en bande passante mobile, meilleure qualite d'image percue.
