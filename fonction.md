# Audit fonctionnel et produit - DumuniFaso

## Vue d'ensemble

DumuniFaso a une base produit solide: l'application ne se limite pas à afficher des restaurants ou des recettes, elle couvre déjà un écosystème culinaire complet autour de la cuisine burkinabè. On y trouve la découverte de plats, les restaurants, les menus du jour, les recettes, les cours, la communauté, les réservations, le chat, les notifications, les favoris, les QR codes et des espaces dédiés aux restaurateurs et formateurs.

La principale force de l'app est donc son ambition produit. La principale faiblesse est que cette richesse n'est pas encore totalement transformée en parcours simple, fluide et cohérent pour l'utilisateur mobile. Aujourd'hui, l'app donne parfois l'impression d'une collection de modules puissants, alors que son potentiel est de devenir une expérience unique: découvrir un plat, comprendre son histoire, trouver où le manger, réserver, partager et revenir.

## Forces de l'application

### 1. Positionnement clair et différenciant

L'app a une identité forte: cuisine burkinabè, restaurants locaux, recettes, apprentissage et communauté. C'est un positionnement plus spécifique et plus mémorable qu'une app générique de livraison ou de recettes.

Ce qui fonctionne bien:

- l'ancrage local donne une vraie personnalité au produit;
- la combinaison restaurants + recettes + apprentissage crée une valeur plus riche;
- le thème culinaire peut générer de l'émotion, de la récurrence et du bouche-à-oreille;
- la cible peut inclure clients, restaurateurs, formateurs et passionnés de cuisine.

### 2. Large couverture fonctionnelle

L'app contient déjà beaucoup de briques importantes:

- accueil de découverte;
- liste de restaurants avec filtres;
- détails restaurant;
- recettes et plats;
- détails recette;
- favoris;
- réservations;
- QR code et menu du jour;
- gestion restaurateur;
- ajout de plats;
- apprentissage et tutoriels;
- communauté;
- groupes, posts, commentaires;
- chat;
- notifications;
- profil utilisateur.

C'est une excellente base pour construire une plateforme culinaire complète.

### 3. Début de design system

Le projet possède déjà des fondations UI:

- `AppColors`;
- `AppSpacing`;
- `AppRadius`;
- `AppShadows`;
- `AppTextStyles`;
- `DumuniScaffold`;
- `DumuniCard`;
- `DumuniSearchBar`;
- `DumuniPrimaryButton`;
- `DumuniSecondaryButton`;
- `DumuniEmptyState`;
- `DumuniSkeletonList`;
- `DumuniBottomSheet`.

Cela permet de standardiser progressivement les écrans sans tout refaire en une seule fois.

### 4. Navigation principale plus saine

Le shell principal utilise maintenant un `IndexedStack`, ce qui est une bonne base pour une app mobile premium. Les onglets principaux gardent leur état et la navigation est plus prévisible.

Les sections principales sont:

- Accueil;
- Explorer;
- Restaurants;
- Favoris;
- Profil.

Cette structure est plus claire que des navigations qui empilent des pages à chaque changement d'onglet.

### 5. Potentiel restaurateur réel

L'espace restaurateur apporte une vraie valeur métier:

- gestion de profil restaurant;
- ajout de plats;
- menu du jour;
- QR code;
- réservations;
- visibilité dans l'app.

C'est important car l'app peut devenir utile des deux côtés: clients et professionnels.

### 6. QR code et menu du jour

Le QR code est une très bonne fonctionnalité produit. Il peut devenir un point d'entrée naturel dans les restaurants physiques: le client scanne, voit le menu du jour, découvre les plats, puis peut sauvegarder, commenter ou réserver une prochaine visite.

Le flux a été consolidé autour de la source Firestore:

`profiles/{restaurantId}/dailyMenus/{yyyy-MM-dd}`

C'est une bonne direction car elle réduit les incohérences entre ce que le restaurateur publie et ce que le client voit.

## Faiblesses actuelles

### 1. Parcours utilisateur encore trop fragmenté

L'app contient plusieurs univers: restaurants, recettes, cours, communauté, réservations, chat. Mais ces univers ne se parlent pas encore assez.

Exemples:

- une recette ne suggère pas forcément les restaurants qui servent ce plat;
- un restaurant ne valorise pas encore assez ses plats, son menu du jour, ses tutoriels et ses avis comme un tout;
- la communauté peut publier du contenu, mais elle devrait référencer plus directement un plat ou un restaurant;
- les favoris existent, mais doivent devenir une collection personnelle unifiée.

Impact UX:

L'utilisateur peut explorer, mais il ne sent pas toujours le fil conducteur. Il faut transformer les modules en parcours.

### 2. Données Firebase trop dispersées dans les widgets

Beaucoup d'écrans interrogent Firestore directement. Cela rend l'app plus difficile à maintenir, tester et faire évoluer.

Risques:

- incohérences de collections;
- duplication de logique;
- erreurs silencieuses;
- difficulté à changer le modèle de données;
- écrans trop longs et plus fragiles.

Direction recommandée:

- `RestaurantRepository`;
- `DishRepository`;
- `DailyMenuRepository`;
- `ReservationRepository`;
- `UserRepository`;
- `CommunityRepository`;
- `LearningRepository`.

### 3. Design encore inégal selon les écrans

Certains écrans utilisent les tokens premium, d'autres gardent encore des couleurs ou styles codés directement: vieux bronze, verts différents, gris variés, rayons incohérents, boutons différents.

Impact:

- l'app peut sembler moins premium;
- les utilisateurs ressentent des changements de langage entre les sections;
- la marque perd en cohérence.

Il faut migrer écran par écran vers les composants communs et les tokens de `app_theme.dart`.

### 4. Accueil très riche mais potentiellement chargé

L'accueil a beaucoup d'entrées et d'animations. C'est visuellement intéressant, mais sur mobile il faut éviter que l'utilisateur se sente noyé.

À surveiller:

- longueur de page;
- répétition de cartes;
- priorité des actions;
- lisibilité des sections;
- temps de chargement;
- poids des images.

L'accueil devrait répondre vite à trois questions:

- Qu'est-ce que je peux manger aujourd'hui?
- Où puis-je le trouver?
- Quelle action puis-je faire maintenant?

### 5. Recherche et filtres encore basiques

Les filtres actuels sont utiles, mais une app culinaire premium pourrait aller plus loin:

- distance;
- ouvert maintenant;
- menu du jour disponible;
- prix;
- note;
- plat recherché;
- cuisine traditionnelle/moderne;
- réservation possible;
- populaire cette semaine.

La recherche devrait aussi traverser plusieurs types de contenus: plats, restaurants, recettes, cours.

### 6. Réservation à rendre plus rassurante

La réservation existe, mais elle gagnerait à devenir un vrai flux en étapes.

Flux recommandé:

1. Choisir date et heure.
2. Choisir le nombre de personnes.
3. Ajouter contact ou note.
4. Confirmer.
5. Recevoir un statut clair et un code/QR.

Il faut aussi clarifier les statuts:

- en attente;
- confirmée;
- annulée;
- terminée.

### 7. Favoris à transformer en collection personnelle

Les favoris ne doivent pas être seulement des coeurs. Ils peuvent devenir une vraie bibliothèque personnelle.

Améliorations possibles:

- collection unifiée: restaurants, plats, recettes, cours;
- tri par type;
- filtres;
- notes personnelles;
- "à tester";
- "déjà goûté";
- "à cuisiner";
- réservations à venir associées.

### 8. Communauté pas encore assez connectée au produit

La communauté est une bonne idée, mais elle doit renforcer la découverte culinaire au lieu de devenir un réseau social séparé.

À améliorer:

- poster à propos d'un plat réel;
- poster à propos d'un restaurant réel;
- afficher les posts liés sur les pages restaurant/plat;
- créer des groupes autour de thèmes: tô, riz gras, grillades, street food, cuisine familiale;
- permettre aux restaurants de répondre ou remercier.

### 9. Apprentissage à mieux intégrer

Les cours et tutoriels peuvent devenir un différenciateur très fort, surtout pour les plats traditionnels.

Mais il faut mieux connecter:

- recette -> tutoriel;
- tutoriel -> plat;
- plat -> restaurants qui le servent;
- formateur -> profil crédible;
- progression utilisateur -> cours suivis.

### 10. Dette technique visible

`flutter analyze` remonte encore beaucoup d'alertes. La plupart ne bloquent pas l'exécution, mais elles indiquent une dette qui peut impacter la stabilité.

Types de problèmes:

- `BuildContext` utilisé après `await`;
- `withOpacity` déprécié;
- `print` en production;
- variables/champs inutilisés;
- erreurs parfois trop techniques affichées à l'utilisateur;
- test par défaut Flutter encore présent.

Impact:

- comportements étranges après navigation rapide;
- logs peu propres;
- maintenance plus lente;
- moins de confiance avant publication.

## Améliorations prioritaires

### Priorité 1 - Finaliser le langage visuel commun

Objectif: donner l'impression d'un seul produit premium.

Actions:

- remplacer progressivement les couleurs hardcodées par `AppColors`;
- remplacer les rayons libres par `AppRadius`;
- utiliser `DumuniCard`, `DumuniPrimaryButton`, `DumuniSecondaryButton`, `DumuniEmptyState`, `DumuniSkeletonList`;
- standardiser les AppBars;
- harmoniser les cards restaurant, recette, réservation et tutoriel;
- limiter les grands arrondis à quelques cas spéciaux;
- garder le vert pour succès/confiance, le rouge pour danger, l'or pour prix/premium.

### Priorité 2 - Créer un parcours de découverte unifié

Objectif: faire passer l'utilisateur d'un plat à une action.

Parcours recommandé:

1. Découvrir un plat.
2. Lire sa recette ou son histoire.
3. Voir les restaurants qui le servent.
4. Consulter le menu du jour.
5. Réserver ou contacter.
6. Sauvegarder ou partager.
7. Publier une expérience dans la communauté.

Actions:

- ajouter des restaurants suggérés dans les détails recette;
- ajouter des plats associés sur les pages restaurant;
- afficher les posts communauté liés à un restaurant ou un plat;
- créer une recherche globale multi-contenu.

### Priorité 3 - Structurer les repositories

Objectif: rendre les données fiables et faciles à maintenir.

Repositories à créer:

- `RestaurantRepository`;
- `DishRepository`;
- `DailyMenuRepository` déjà initié;
- `ReservationRepository`;
- `FavoritesRepository`;
- `CommunityRepository`;
- `LearningRepository`;
- `UserRepository`.

Chaque repository devrait centraliser:

- noms des collections;
- mapping des documents;
- requêtes;
- gestion des erreurs;
- transformations de données.

### Priorité 4 - Repenser les favoris

Objectif: créer une vraie valeur de rétention.

Améliorations:

- écran "Ma collection";
- catégories: restaurants, plats, recettes, cours;
- filtres rapides;
- statut personnel: à tester, aimé, déjà goûté, à cuisiner;
- suggestions basées sur les favoris;
- lien avec réservations à venir.

### Priorité 5 - Renforcer réservation et confiance

Objectif: rendre l'action commerciale plus rassurante.

Actions:

- réservation en étapes;
- récapitulatif clair avant confirmation;
- statut visible;
- notifications côté client et restaurateur;
- possibilité de contacter le restaurant;
- annulation encadrée;
- historique propre dans "Mes réservations".

### Priorité 6 - Rendre le QR code plus stratégique

Objectif: faire du QR un point d'entrée premium dans le restaurant.

Améliorations:

- afficher menu du jour + plats populaires;
- badge "mis à jour aujourd'hui";
- CTA "réserver une prochaine fois";
- CTA "sauvegarder ce restaurant";
- CTA "donner un avis";
- possibilité de partager le menu;
- mode client très rapide, sans obligation de compte pour consulter.

### Priorité 7 - Nettoyer la dette technique

Objectif: augmenter la stabilité et préparer la publication.

Actions:

- corriger les `BuildContext` après `await`;
- remplacer `withOpacity` par `withValues`;
- remplacer `print` par `debugPrint` ou un logger;
- retirer les champs inutilisés;
- remplacer le test Flutter par défaut par un test adapté à DumuniFaso;
- créer quelques tests de services/repositories;
- documenter le modèle Firestore.

## Roadmap recommandée

### Phase 1 - Cohérence et stabilité

Durée indicative: courte.

Objectifs:

- finir le design system;
- migrer les écrans principaux;
- réduire les alertes `flutter analyze`;
- documenter Firestore.

Écrans prioritaires:

- Accueil;
- Restaurants;
- Détail restaurant;
- Recettes;
- Détail recette;
- Favoris;
- Réservations;
- QR/Menu du jour.

### Phase 2 - Parcours produit unifié

Durée indicative: moyenne.

Objectifs:

- connecter recettes, restaurants, menus, réservations et communauté;
- ajouter recommandations croisées;
- rendre la recherche globale;
- transformer les favoris en collection.

### Phase 3 - Expérience restaurateur

Durée indicative: moyenne.

Objectifs:

- dashboard plus clair;
- onboarding restaurateur;
- gestion menu/plats plus rapide;
- suivi réservations;
- statistiques simples: vues, favoris, réservations, plats populaires.

### Phase 4 - Premium et rétention

Durée indicative: continue.

Objectifs:

- micro-interactions;
- skeleton loaders partout;
- notifications utiles;
- avis et preuves sociales;
- personnalisation selon goûts;
- recommandations "à proximité" ou "populaire aujourd'hui".

## Indicateurs à suivre

Pour savoir si l'app progresse vraiment, il faut mesurer:

- nombre de restaurants actifs;
- nombre de menus du jour publiés;
- taux de scan QR -> consultation menu;
- taux consultation restaurant -> réservation;
- nombre de favoris par utilisateur;
- nombre de posts liés à un plat ou restaurant;
- rétention à 7 jours;
- temps de chargement des écrans principaux;
- erreurs Firestore ou exceptions utilisateur.

## Conclusion

DumuniFaso a déjà la matière d'une vraie plateforme culinaire locale. Le potentiel est fort parce que l'app peut relier trois mondes: manger, apprendre et partager.

Le prochain grand saut n'est pas d'ajouter encore plus de fonctionnalités. Le plus important est de rendre l'expérience plus lisible, plus connectée et plus cohérente. Si chaque écran pousse naturellement vers le parcours "découvrir -> comprendre -> trouver -> réserver -> sauvegarder -> partager", l'app gagnera en clarté, en valeur et en sensation premium.

