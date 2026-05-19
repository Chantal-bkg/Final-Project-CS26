# Charte Graphique DumuniFaso

## Vision

DumuniFaso doit donner la sensation d'une application culinaire premium, fluide et chaleureuse: un lieu ou l'on decouvre des plats, restaurants, recettes, cours et experiences locales comme dans un e-commerce moderne, sans perdre l'authenticite burkinabe.

L'objectif visuel est un bloc unique: meme langage de cartes, memes espacements, memes boutons, memes etats, memes transitions. Chaque ecran doit sembler appartenir au meme produit, pas a une fonctionnalite separee.

## Direction Artistique

Le style doit etre:

- premium mais accessible;
- chaleureux sans etre trop orange;
- e-commerce fluide, avec des cartes lisibles et bien espacees;
- culinaire, local, vivant;
- sobre dans les interfaces de gestion restaurateur/formateur;
- plus emotionnel sur les ecrans de decouverte.

Mots-cles: chaleur, confiance, appetit, reservation, artisanat, fluidite, proximite.

## Palette Principale

La palette ne doit pas etre dominee par une seule teinte orange. L'orange reste la signature de marque, mais il est equilibre par ivoire, encre, vert feuille et accents or.

| Token | Couleur | Hex | Usage |
| --- | --- | --- | --- |
| `brandPrimary` | Orange braise | `#E65A1A` | CTA principal, actions fortes, selection active |
| `brandPrimaryDark` | Terre cuite profonde | `#B84216` | AppBar, titres sur fond clair, hover/pressed |
| `brandPrimarySoft` | Abricot doux | `#FFF0E6` | Background de badges, surfaces legeres |
| `brandGold` | Or epice | `#D99A2B` | Prix, details premium, etoiles, QR |
| `brandLeaf` | Vert feuille | `#2F7D4A` | Succes, fraicheur, communaute, disponibilite |
| `brandLeafSoft` | Vert menthe pale | `#EAF6EF` | Background succes, badges positifs |
| `brandInk` | Encre chaude | `#1C1714` | Texte principal |
| `brandMuted` | Taupe lisible | `#71675F` | Texte secondaire |
| `brandLine` | Ligne sable | `#E8DDD3` | Bordures fines, separateurs |
| `brandCanvas` | Ivoire chaud | `#FFF9F3` | Fond general de l'app |
| `brandSurface` | Blanc casse | `#FFFCF8` | Cartes, sheets, champs |
| `brandDanger` | Rouge piment | `#C93A2B` | Suppression, erreurs, annulation |
| `brandInfo` | Bleu nuit doux | `#2F5D7C` | Information neutre, messages systeme |

## Gradients

Les gradients doivent rester subtils. Eviter les grands fonds trop satures sur tous les ecrans.

### CTA Principal

`#E65A1A -> #D99A2B`

Usage: bouton de reservation, publier, enregistrer, continuer.

### Hero Culinaire

`#1C1714 0% -> rgba(28, 23, 20, 0.55) 45% -> rgba(230, 90, 26, 0.22) 100%`

Usage: overlay sur vraie image de plat/restaurant.

### Surface Premium

`#FFFCF8 -> #FFF4EA`

Usage: zones de fond legeres, headers secondaires, sections de decouverte.

## Typographie

L'app utilise actuellement `Georgia`, mais pour une experience e-commerce premium, il faut separer identite et lisibilite.

Recommandation:

- Titres marque/editorial: `Georgia` ou serif locale existante.
- Interface, cartes, formulaires: `Inter`, `Nunito Sans` ou `Roboto`.
- Chiffres/prix: police sans-serif en `700`.

Echelle:

| Usage | Taille | Poids | Ligne |
| --- | ---: | ---: | ---: |
| Hero title | 30-34 | 800/900 | 1.08 |
| Titre page | 24-28 | 800 | 1.15 |
| Titre section | 18-20 | 800 | 1.25 |
| Titre carte | 15-17 | 700 | 1.25 |
| Corps | 14-15 | 400/500 | 1.45 |
| Meta | 12-13 | 500/600 | 1.3 |
| Prix | 15-18 | 800 | 1.15 |

Regles:

- Pas de letter spacing negatif.
- Pas de texte hero dans des petites cartes.
- Les cartes doivent utiliser des titres courts et des metadonnees scannables.

## Espacements

Utiliser une grille de 4 px.

| Token | Valeur | Usage |
| --- | ---: | --- |
| `space2` | 2 | Ajustements fins |
| `space4` | 4 | Micro gap |
| `space8` | 8 | Icone + texte |
| `space12` | 12 | Padding compact |
| `space16` | 16 | Padding standard carte |
| `space20` | 20 | Sections mobiles |
| `space24` | 24 | Separation de blocs |
| `space32` | 32 | Grandes respirations |

Regle generale: sur mobile, garder `16` horizontal pour les listes, `20` pour les pages detail, `24` pour les modals.

## Rayons

Pour un rendu premium e-commerce, eviter les rayons trop ronds partout.

| Token | Valeur | Usage |
| --- | ---: | --- |
| `radius8` | 8 | Chips, petits boutons, champs compacts |
| `radius12` | 12 | Cartes produit, inputs, tabs |
| `radius16` | 16 | Grandes cartes, bottom sheets |
| `radius24` | 24 | Dialogs importants, onboarding |
| `pill` | 999 | Badges, filtres, avatar chips |

Regle: les cartes e-commerce principales utilisent `12` ou `16`, pas `28/30`.

## Ombres

Les ombres doivent etre douces, basses, et coherentes.

| Token | Valeur |
| --- | --- |
| `shadowCard` | `0 8 24 rgba(28, 23, 20, 0.08)` |
| `shadowFloating` | `0 14 32 rgba(28, 23, 20, 0.14)` |
| `shadowPressed` | `0 4 12 rgba(28, 23, 20, 0.10)` |

Regles:

- Pas d'ombre noire forte.
- Pas d'ombre sur chaque micro-element.
- Une carte produit peut avoir une ombre douce + une bordure `brandLine`.

## Cartes Premium E-Commerce

Les cartes sont le coeur de l'experience: restaurant, plat, recette, tutoriel, reservation.

### Carte Restaurant

Structure:

1. Image ratio `16:10`, pleine largeur.
2. Badge en haut gauche: `Ouvert`, `Ferme`, `Populaire`.
3. Favori en haut droit dans bouton rond translucide.
4. Titre restaurant.
5. Specialite + ville.
6. Note + avis + distance ou temps.
7. CTA discret: `Voir menu`, `Reserver`.

Style:

- fond `brandSurface`;
- rayon `16`;
- padding interne `14-16`;
- image clippee avec rayon haut `16`;
- hauteur stable pour eviter les sauts;
- prix ou gamme en `brandGold`.

### Carte Plat / Recette

Structure:

1. Image `4:3`.
2. Badge categorie.
3. Nom du plat.
4. Restaurant ou origine.
5. Prix ou temps de preparation.
6. Favori.

Style:

- grille 2 colonnes possible;
- titre max 2 lignes;
- prix visible en bas;
- CTA secondaire sur detail, pas dans toutes les cartes.

### Carte Reservation

Structure:

1. Statut colore.
2. Restaurant.
3. Date + heure.
4. Nombre de personnes.
5. QR code / code court.
6. Action: annuler, voir detail, contacter.

Statuts:

- `pending`: `brandGold`;
- `confirmed`: `brandLeaf`;
- `cancelled`: `brandDanger`;
- `completed`: `brandMuted`.

## Boutons

### Bouton Principal

Usage: reserver, publier, enregistrer, continuer.

Style:

- hauteur `52-56`;
- rayon `12`;
- gradient `brandPrimary -> brandGold`;
- texte blanc `700`;
- icone a gauche si action concrete;
- etat loading avec spinner blanc.

### Bouton Secondaire

Usage: voir menu, contacter, filtrer.

Style:

- fond `brandPrimarySoft`;
- texte `brandPrimaryDark`;
- bordure `brandLine`;
- hauteur `44-48`;
- rayon `12`.

### Bouton Danger

Usage: supprimer, annuler reservation.

Style:

- fond leger `#FDECEA`;
- texte `brandDanger`;
- confirmation avant action destructive.

## Navigation

La navigation doit soutenir un produit unifie.

Navigation principale recommandee:

- Accueil
- Explorer
- Restaurants
- Favoris
- Profil

Les modules Recettes, Apprentissage, Communaute doivent etre accessibles depuis `Explorer`, ou comme sections integrees dans l'accueil.

Regles:

- Bottom navigation fixe avec labels visibles.
- Drawer reserve aux actions secondaires: dashboard restaurateur, formateur, parametres, deconnexion.
- Detail restaurant, recette, reservation, chat restent en pages poussees.

## Ecrans

### Accueil

Objectif: donner le fil conducteur.

Ordre recommande:

1. Hero avec recherche globale: "Que voulez-vous manger aujourd'hui ?"
2. Categories rapides: Plats, Restaurants, Recettes, Cours.
3. Restaurants proches / populaires.
4. Menus du jour.
5. Recettes populaires.
6. Activite communaute.

### Restaurants

Objectif: e-commerce discovery.

Doit contenir:

- recherche sticky;
- filtres horizontaux;
- tri: populaire, proche, note, ouvert;
- cartes coherentes;
- empty state avec action.

### Detail Restaurant

Objectif: convertir vers reservation/contact/menu.

Doit contenir:

- hero image reel;
- infos principales visibles sans scroll excessif;
- barre action sticky: reserver, message, appeler;
- tabs: menu, infos, avis, photos;
- menu du jour mis en avant avant le menu complet.

### Recettes

Objectif: inspirer puis relier a l'ecosysteme.

Chaque recette doit proposer:

- ingredients;
- etapes;
- restaurants qui servent ce plat;
- tutoriels lies;
- bouton favoris.

### Communaute

Objectif: preuve sociale, pas reseau social separe.

Les posts doivent pouvoir etre lies a:

- un plat;
- un restaurant;
- une recette;
- une reservation/experience.

## Formulaires

Style:

- champs fond `brandSurface`;
- bordure `brandLine`;
- focus `brandPrimary`;
- rayon `12`;
- hauteur minimum `52`;
- labels clairs au-dessus du champ;
- messages d'erreur courts et humains.

Regles:

- Ne pas afficher les erreurs techniques Firebase directement.
- Desactiver le bouton pendant chargement.
- Garder les valeurs saisies si une erreur survient.

## Etats UI

### Chargement

Preferer:

- skeleton cards;
- shimmer leger ivoire;
- loaders seulement pour actions courtes.

### Vide

Un etat vide doit contenir:

- icone simple;
- message utile;
- action suivante.

Exemple: "Aucun menu publie aujourd'hui" + bouton "Ajouter un plat au menu".

### Erreur

Une erreur doit etre:

- lisible;
- non technique;
- recuperable.

Exemple: "Impossible de charger le menu. Verifiez votre connexion puis reessayez."

## Interactions

Micro-interactions recommandees:

- pression bouton: scale `0.98`, duree `120ms`;
- changement favori: scale + couleur rouge piment;
- changement onglet: transition `easeOutCubic`;
- ajout au panier/menu/favori: SnackBar flottant;
- reservation reussie: confirmation avec QR et action suivante.

Regles:

- Pas d'animations longues sur les ecrans utilitaires.
- Les animations de fond doivent rester rares.
- Les transitions doivent aider l'utilisateur, pas decorer gratuitement.

## Images

Les images portent la valeur premium.

Regles:

- utiliser de vraies images de plats/restaurants;
- eviter les images trop sombres ou floues;
- appliquer un overlay seulement sur les hero;
- prevoir placeholders coherents avec fond `brandPrimarySoft`;
- ratio stable pour toutes les cartes.

Ratios:

- restaurant card: `16:10`;
- plat card: `4:3`;
- hero detail: `16:9`;
- avatar/profil: carre ou cercle.

## Iconographie

Utiliser des icones Material coherentes:

- restaurant: `restaurant_menu_rounded`;
- reservation: `event_available_rounded`;
- favoris: `favorite_rounded`;
- message: `chat_bubble_outline_rounded`;
- localisation: `location_on_rounded`;
- apprentissage: `school_rounded`;
- QR: `qr_code_2_rounded`.

Regle: les icones doivent soutenir l'action, pas remplacer un libelle critique.

## Ton Editorial

Le texte doit etre direct, chaleureux, premium.

Preferer:

- "Reserver une table"
- "Voir le menu du jour"
- "Ajouter aux favoris"
- "Publier le menu"
- "Continuer"

Eviter:

- messages techniques;
- textes trop longs dans les cartes;
- emojis dans les interfaces principales premium.

## Tokens Flutter Recommandes

```dart
class AppColors {
  static const brandPrimary = Color(0xFFE65A1A);
  static const brandPrimaryDark = Color(0xFFB84216);
  static const brandPrimarySoft = Color(0xFFFFF0E6);
  static const brandGold = Color(0xFFD99A2B);
  static const brandLeaf = Color(0xFF2F7D4A);
  static const brandLeafSoft = Color(0xFFEAF6EF);
  static const brandInk = Color(0xFF1C1714);
  static const brandMuted = Color(0xFF71675F);
  static const brandLine = Color(0xFFE8DDD3);
  static const brandCanvas = Color(0xFFFFF9F3);
  static const brandSurface = Color(0xFFFFFCF8);
  static const brandDanger = Color(0xFFC93A2B);
  static const brandInfo = Color(0xFF2F5D7C);
}

class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}
```

## Regles De Cohesion

1. Une seule palette pour toute l'app.
2. Une seule logique de cartes.
3. Une seule navigation principale.
4. Une seule maniere d'afficher chargement, vide, erreur et succes.
5. Les features doivent se connecter entre elles: plat, restaurant, recette, reservation, communaute.
6. Les dashboards doivent etre plus denses et sobres que les ecrans de decouverte.
7. Chaque ecran doit avoir une action principale evidente.

## Priorite D'Application

1. Creer `app_theme.dart` depuis cette charte.
2. Remplacer les couleurs hardcodees.
3. Creer les composants communs: card, button, search, filter, empty state.
4. Refaire les cartes restaurants et plats.
5. Refaire la navigation principale.
6. Harmoniser les ecrans detail et reservation.

