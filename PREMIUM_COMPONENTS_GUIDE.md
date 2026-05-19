# Guide des Composants Premium DumuniFaso

## Vue d'ensemble

L'application a été complètement refactorisée selon une approche **mobile-first premium** avec un système de design system cohérent et moderne.

### Fichiers principaux
- **app_theme.dart** — Thème Material3, couleurs, typographie, animations
- **premium_widgets.dart** — Composants UI généraux (boutons, inputs, cartes, états)
- **premium_auth_widgets.dart** — Composants spécifiques aux formulaires d'authentification
- **app_widgets.dart** — Composants rétrocompatibles + réexports des nouveaux

---

## Tokens de Design

### Couleurs
```dart
AppColors.brandPrimary       // Orange braise #E65A1A - CTA principal
AppColors.brandPrimaryDark   // Terre cuite #B84216 - Emphasis
AppColors.brandGold          // Or épicé #D99A2B - Prix & accent
AppColors.brandLeaf          // Vert feuille #2F7D4A - Succès
AppColors.brandDanger        // Rouge piment #C93A2B - Erreurs
AppColors.brandInk           // Encre chaude #1C1714 - Texte principal
AppColors.brandMuted         // Taupe #71675F - Texte secondaire
AppColors.brandSurface       // Blanc cassé #FFFCF8 - Cartes
AppColors.brandCanvas        // Ivoire #FFF9F3 - Fond global
```

### Espacements (multiples de 4px)
```dart
AppSpacing.xs    // 4px
AppSpacing.sm    // 8px
AppSpacing.md    // 12px
AppSpacing.lg    // 16px
AppSpacing.xl    // 20px
AppSpacing.xxl   // 24px
AppSpacing.xxxl  // 32px
```

### Rayons
```dart
AppRadius.xs     // 6px - Petits éléments
AppRadius.sm     // 8px - Chips, icônes
AppRadius.md     // 12px - Inputs, cartes compactes
AppRadius.lg     // 16px - Grandes cartes
AppRadius.xl     // 24px - Dialogs
AppRadius.pill   // 999px - Badges
```

### Animations
```dart
AppDurations.fast      // 120ms
AppDurations.normal    // 300ms
AppDurations.slow      // 500ms
AppDurations.verySlow  // 800ms

AppCurves.easeOutSmooth   // Cubic smooth
AppCurves.snappy          // Bounce back
```

---

## Composants Disponibles

### 1. BOUTONS PREMIUM

#### PremiumButton (Principal)
```dart
PremiumButton(
  label: 'Réserver une table',
  onPressed: () => _handleReservation(),
  icon: Icons.event_available_rounded,
  isLoading: _isLoading,
  isFullWidth: true,
)
```

#### SecondaryButton (Secondaire)
```dart
SecondaryButton(
  label: 'Voir le menu',
  onPressed: () => _showMenu(),
  icon: Icons.restaurant_menu_rounded,
  isFullWidth: true,
)
```

#### DangerButton (Suppression)
```dart
DangerButton(
  label: 'Annuler la réservation',
  onPressed: () => _cancelReservation(),
  isLoading: _isCancelling,
)
```

### 2. INPUTS PREMIUM

#### PremiumTextField
```dart
PremiumTextField(
  controller: _emailController,
  label: 'Adresse email',
  hint: 'votre@email.com',
  prefixIcon: Icons.alternate_email_rounded,
  keyboardType: TextInputType.emailAddress,
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Email requis';
    if (!value!.contains('@')) return 'Email invalide';
    return null;
  },
  onChanged: (value) => setState(() {}),
)
```

#### PremiumSelectField
```dart
PremiumSelectField(
  label: 'Sélectionnez votre rôle',
  value: _selectedRole,
  options: ['Client', 'Restaurateur', 'Formateur'],
  onChanged: (value) => setState(() => _selectedRole = value),
  hint: 'Choisir un rôle',
)
```

#### PremiumAuthField (Authentification)
```dart
PremiumAuthField(
  controller: _passwordController,
  label: 'Mot de passe',
  hint: 'Votre mot de passe',
  prefixIcon: Icons.lock_outline_rounded,
  obscureText: _obscurePassword,
  suffix: IconButton(
    icon: Icon(_obscurePassword 
      ? Icons.visibility_off_outlined 
      : Icons.visibility_outlined),
    onPressed: () => setState(() => 
      _obscurePassword = !_obscurePassword),
  ),
  validator: (value) => 
    value?.isEmpty ?? true ? 'Mot de passe requis' : null,
)
```

### 3. CARTES PREMIUM

#### RestaurantCard
```dart
RestaurantCard(
  imageUrl: 'https://example.com/restaurant.jpg',
  name: 'Restaurant Dumuni',
  specialty: 'Cuisine burkinabé traditionnelle',
  location: 'Ouagadougou, 1.2 km',
  rating: 4.8,
  reviewCount: 143,
  isFavorite: _isFavorite,
  onTap: () => _navigateToDetail(),
  onFavoriteTap: () => _toggleFavorite(),
)
```

#### DishCard
```dart
DishCard(
  imageUrl: 'https://example.com/dish.jpg',
  name: 'Riz sauce arachide',
  restaurant: 'Restaurant Dumuni',
  price: '2,500 CFA',
  isFavorite: _isFavorite,
  onTap: () => _showDishDetail(),
  onFavoriteTap: () => _toggleFavorite(),
)
```

### 4. ÉTATS UI

#### LoadingState
```dart
Center(
  child: LoadingState(
    message: 'Chargement des restaurants...',
  ),
)
```

#### EmptyState
```dart
EmptyState(
  icon: Icons.restaurant_menu_rounded,
  title: 'Aucun restaurant',
  message: 'Aucun restaurant ne correspond à votre recherche.',
  actionLabel: 'Modifier les filtres',
  onAction: () => _resetFilters(),
)
```

#### ErrorState
```dart
ErrorState(
  message: 'Erreur lors du chargement des restaurants.\nVérifiez votre connexion.',
  actionLabel: 'Réessayer',
  onRetry: () => _retryLoad(),
)
```

#### SuccessState
```dart
SuccessState(
  title: 'Réservation confirmée!',
  message: 'Votre réservation a été enregistrée avec succès.',
  actionLabel: 'Afficher la réservation',
  onAction: () => _showReservation(),
)
```

### 5. COMPOSANTS D'AUTHENTIFICATION

#### PremiumAuthSheet
```dart
PremiumAuthSheet(
  topTag: 'Connexion premium',
  title: 'Bienvenue',
  subtitle: 'Accédez à votre compte pour continuer.',
  child: Form(
    key: _formKey,
    child: Column(
      children: [
        PremiumAuthField(
          controller: _emailController,
          label: 'Email',
          hint: 'votre@email.com',
          prefixIcon: Icons.email_outlined,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumAuthField(
          controller: _passwordController,
          label: 'Mot de passe',
          hint: 'Votre mot de passe',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: true,
        ),
      ],
    ),
  ),
)
```

#### PremiumDemoTile
```dart
PremiumDemoTile(
  title: 'Mode Client',
  subtitle: 'client@dumunifaso.bf',
  icon: Icons.person_outline_rounded,
  color: AppColors.brandLeaf,
  onTap: () => _selectDemoAccount('client'),
)
```

#### PremiumAuthActionButton
```dart
PremiumAuthActionButton(
  label: 'Se connecter',
  icon: Icons.login_rounded,
  onPressed: () => _handleLogin(),
  isLoading: _isLoading,
)
```

### 6. UTILITAIRES

#### PremiumBadge
```dart
PremiumBadge(
  label: 'Ouvert',
  backgroundColor: AppColors.brandLeafSoft,
  textColor: AppColors.brandLeaf,
  icon: Icons.check_circle_rounded,
)
```

#### PremiumDivider
```dart
PremiumDivider(label: 'ou', padding: EdgeInsets.symmetric(vertical: AppSpacing.lg))
```

#### VSpacer / HSpacer
```dart
const VSpacer()        // SizedBox avec hauteur std
const VSpacer(32)      // SizedBox avec hauteur personnalisée
const HSpacer(16)      // SizedBox avec largeur
```

---

## Exemples Complets

### Formulaire de Login Premium

```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    try {
      // Votre logique de login
      await Future.delayed(const Duration(seconds: 2));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connexion réussie!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Connexion', style: AppTextStyles.pageTitle),
              const VSpacer(AppSpacing.md),
              Text(
                'Accédez à votre compte pour continuer',
                style: AppTextStyles.bodySmall,
              ),
              const VSpacer(AppSpacing.xxl),
              
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    PremiumAuthField(
                      controller: _emailController,
                      label: 'Adresse email',
                      hint: 'votre@email.com',
                      prefixIcon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value?.isEmpty ?? true) 
                          return 'Email requis';
                        if (!value!.contains('@')) 
                          return 'Email invalide';
                        return null;
                      },
                    ),
                    const VSpacer(AppSpacing.lg),
                    
                    PremiumAuthField(
                      controller: _passwordController,
                      label: 'Mot de passe',
                      hint: 'Votre mot de passe',
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscurePassword,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                      validator: (value) =>
                        value?.isEmpty ?? true 
                          ? 'Mot de passe requis' 
                          : null,
                    ),
                  ],
                ),
              ),
              
              const VSpacer(AppSpacing.xxl),
              
              PremiumAuthActionButton(
                label: 'Se connecter',
                icon: Icons.login_rounded,
                onPressed: _handleLogin,
                isLoading: _isLoading,
              ),
              
              const VSpacer(AppSpacing.lg),
              
              PremiumAuthBottomPrompt(
                prompt: 'Pas encore de compte?',
                action: 'Créer un compte',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### Liste de Restaurants avec États

```dart
class RestaurantsScreen extends StatefulWidget {
  const RestaurantsScreen({super.key});

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  final _searchController = TextEditingController();
  List<Restaurant> _restaurants = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      // Simuler le chargement
      await Future.delayed(const Duration(seconds: 2));
      
      if (mounted) {
        setState(() {
          _restaurants = [
            Restaurant(
              id: '1',
              name: 'Restaurant Dumuni',
              imageUrl: 'https://example.com/img1.jpg',
              specialty: 'Cuisine burkinabé',
              location: 'Ouagadougou, 1.2 km',
              rating: 4.8,
              reviewCount: 143,
            ),
            // ... plus de restaurants
          ];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Erreur lors du chargement des restaurants';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: PremiumSearchBar(
                controller: _searchController,
                hintText: 'Chercher un restaurant...',
                onChanged: (value) => setState(() {}),
              ),
            ),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const LoadingState(message: 'Chargement des restaurants...');
    }

    if (_error != null) {
      return ErrorState(
        message: _error!,
        onRetry: _loadRestaurants,
      );
    }

    if (_restaurants.isEmpty) {
      return EmptyState(
        icon: Icons.restaurant_menu_rounded,
        title: 'Aucun restaurant',
        message: 'Aucun restaurant ne correspond à votre recherche.',
        actionLabel: 'Réinitialiser',
        onAction: _loadRestaurants,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      itemCount: _restaurants.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final restaurant = _restaurants[index];
        return RestaurantCard(
          imageUrl: restaurant.imageUrl,
          name: restaurant.name,
          specialty: restaurant.specialty,
          location: restaurant.location,
          rating: restaurant.rating,
          reviewCount: restaurant.reviewCount,
          onTap: () => _openRestaurantDetail(restaurant),
          onFavoriteTap: () => _toggleFavorite(restaurant),
        );
      },
    );
  }

  void _openRestaurantDetail(Restaurant restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantDetailScreen(restaurant: restaurant),
      ),
    );
  }

  void _toggleFavorite(Restaurant restaurant) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${restaurant.name} ajouté aux favoris')),
    );
  }
}
```

---

## Micro-interactions

Tous les boutons et cartes incluent des **micro-interactions fluides**:
- **Scale**: 0.98 sur pression
- **Durée**: 120ms (AppDurations.fast)
- **Courbe**: Cubic ease-out

```dart
// Automatique dans _Pressable helper
_Pressable(
  onTap: () => print('Clicked'),
  scale: 0.98,  // Optionnel
  child: MyWidget(),
)
```

---

## Bonnes Pratiques

### ✅ À Faire

1. **Utiliser les tokens de design** pour la cohérence
2. **Importer depuis premium_widgets.dart** pour les nouveaux composants
3. **Appliquer les états UI** (Loading, Empty, Error, Success)
4. **Respecter les espacements** de la grille 4px
5. **Utiliser les animations natives** pour la fluidité

### ❌ À Éviter

1. ❌ Hardcoder les couleurs
2. ❌ Utiliser des padding/margin aléatoires
3. ❌ Mélanger des styles différents
4. ❌ Créer des rayons non standards
5. ❌ Ignorer les états de chargement

---

## Migration depuis l'ancien système

Les anciens noms restent disponibles pour compatibilité:

```dart
// Ancien
DumuniPrimaryButton()  → PremiumButton()
DumuniSecondaryButton() → SecondaryButton()
DumuniCard()           → PremiumCard()
DumuniSearchBar()      → PremiumSearchBar()

// Ancien (Auth)
_AuthField            → PremiumAuthField
_AuthSheet            → PremiumAuthSheet
_AuthPrimaryActionButton → PremiumAuthActionButton
```

---

## Questions Fréquentes

**Q: Comment ajouter une ombre à une carte?**
A: Utilisez le paramètre `elevation` dans `PremiumCard()`.

**Q: Comment personnaliser les couleurs?**
A: Modifiez les tokens dans `AppColors` dans `app_theme.dart`.

**Q: Quelle durée d'animation utiliser?**
A: Utilisez `AppDurations` (fast: 120ms, normal: 300ms, slow: 500ms).

**Q: Comment créer un nouveau composant?**
A: Étendez d'un composant existant ou créez un Widget personnalisé en respectant la palette de couleurs.

---

Vous êtes prêt à créer une expérience premium et fluide! 🚀
