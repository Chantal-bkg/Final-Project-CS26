import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_catalog_service.dart';
import 'app_theme.dart';
import 'restaurant_owner_dashboard.dart';

class RestaurantOwnerRegistration extends StatefulWidget {
  const RestaurantOwnerRegistration({super.key});

  @override
  State<RestaurantOwnerRegistration> createState() =>
      _RestaurantOwnerRegistrationState();
}

class _RestaurantOwnerRegistrationState
    extends State<RestaurantOwnerRegistration> {
  final List<GlobalKey<FormState>> _formKeys = List.generate(
    3,
    (_) => GlobalKey<FormState>(),
  );
  int _currentStep = 0;
  bool _isLoading = false;
  final AppCatalogService _catalogService = AppCatalogService();

  // Controllers
  final TextEditingController _restaurantNameController =
      TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _neighborhoodController = TextEditingController();
  final TextEditingController _otherCityController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String _selectedCity = 'Ouagadougou';
  String _selectedSpecialty = 'Cuisine Traditionnelle';
  bool _acceptsTerms = false;

  @override
  void initState() {
    super.initState();
    // Pré-remplir l'email si l'utilisateur est déjà authentifié via le premier écran
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      _emailController.text = user.email!;
    }
  }

  @override
  void dispose() {
    _restaurantNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _neighborhoodController.dispose();
    _otherCityController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      appBar: AppBar(
        title: const Text(
          'Inscription Restaurateur',
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildProgressIndicator(),
              Expanded(
                child: Stepper(
                  currentStep: _currentStep,
                  onStepContinue: _onStepContinue,
                  onStepCancel: _onStepCancel,
                  controlsBuilder: _buildStepperControls,
                  steps: [
                    Step(
                      title: const Text('Informations du restaurant'),
                      content: Form(
                        key: _formKeys[0],
                        child: _buildRestaurantInfoStep(),
                      ),
                      isActive: _currentStep >= 0,
                      state: _currentStep > 0
                          ? StepState.complete
                          : StepState.indexed,
                    ),
                    Step(
                      title: const Text('Informations du propriétaire'),
                      content: Form(
                        key: _formKeys[1],
                        child: _buildOwnerInfoStep(),
                      ),
                      isActive: _currentStep >= 1,
                      state: _currentStep > 1
                          ? StepState.complete
                          : StepState.indexed,
                    ),
                    Step(
                      title: const Text('Sécurité et confirmation'),
                      content: Form(
                        key: _formKeys[2],
                        child: _buildSecurityStep(),
                      ),
                      isActive: _currentStep >= 2,
                      state: _currentStep > 2
                          ? StepState.complete
                          : StepState.indexed,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                  child: CircularProgressIndicator(color: Color(0xFFED7F10))),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.brandSurface,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: (_currentStep + 1) / 3,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.brandPrimary,
                  ),
                  minHeight: 8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Étape ${_currentStep + 1} sur 3',
            style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
          ),
        ],
      ),
    );
  }

  Widget _buildRestaurantInfoStep() {
    return Column(
      children: [
        _buildTextField(
          'Nom du restaurant',
          _restaurantNameController,
          Icons.restaurant,
          'Ex: Chez Manou',
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          'Ville',
          _selectedCity,
          _catalogService.burkinaCitiesStream(),
          (value) => setState(() => _selectedCity = value!),
        ),
        if (_selectedCity == 'Autre (saisir)') ...[
          const SizedBox(height: 16),
          _buildTextField(
            'Ville à saisir',
            _otherCityController,
            Icons.edit_location,
            'Ex: Ouahigouya',
          ),
        ],
        const SizedBox(height: 16),
        _buildTextField(
          'Quartier',
          _neighborhoodController,
          Icons.location_city,
          'Ex: Pissy, Koulouba, Tampouy',
        ),
        const SizedBox(height: 16),
        _buildTextField(
          'Adresse complète',
          _addressController,
          Icons.location_on,
          'Ex: Avenue Kwame N\'Krumah, Zone 1',
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          'Spécialité principale',
          _selectedSpecialty,
          _catalogService.restaurantSpecialties(),
          (value) => setState(() => _selectedSpecialty = value!),
        ),
      ],
    );
  }

  Widget _buildOwnerInfoStep() {
    return Column(
      children: [
        _buildTextField(
          'Nom complet du propriétaire',
          _ownerNameController,
          Icons.person,
          'Ex: Manou Ouédraogo',
        ),
        const SizedBox(height: 16),
        _buildTextField(
          'Téléphone',
          _phoneController,
          Icons.phone,
          'Ex: +226 70 12 34 56',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          'Email',
          _emailController,
          Icons.email,
          'Ex: contact@chezmanou.bf',
          keyboardType: TextInputType.emailAddress,
          // L'email peut être verrouillé si l'utilisateur est déjà créé dans FirebaseAuth
          enabled: FirebaseAuth.instance.currentUser == null,
        ),
      ],
    );
  }

  Widget _buildSecurityStep() {
    final bool isUserCreated = FirebaseAuth.instance.currentUser != null;
    return Column(
      children: [
        if (!isUserCreated) ...[
          _buildTextField(
            'Mot de passe',
            _passwordController,
            Icons.lock,
            'Minimum 8 caractères',
            obscureText: true,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            'Confirmer le mot de passe',
            _confirmPasswordController,
            Icons.lock_outline,
            'Retapez votre mot de passe',
            obscureText: true,
          ),
        ] else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              "Votre compte est déjà créé. Veuillez finaliser les détails de votre restaurant.",
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9E6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFFC107)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Checkbox(
                    value: _acceptsTerms,
                    onChanged: (value) =>
                        setState(() => _acceptsTerms = value!),
                    activeColor: const Color(0xFFED7F10),
                  ),
                  const Expanded(
                    child: Text(
                      'J\'accepte les conditions d\'utilisation et la politique de confidentialité',
                      style: TextStyle(fontSize: 13, color: Color(0xFF333333)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'En vous inscrivant, vous acceptez de respecter nos standards de qualité et nos règles de conduite pour les restaurateurs.',
                style: TextStyle(fontSize: 11, color: Color(0xFF666666)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint, {
    TextInputType? keyboardType,
    bool obscureText = false,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333)),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFFED7F10)),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade200,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFED7F10), width: 2),
            ),
          ),
          validator: (value) {
            if (!enabled) return null;
            if (value == null || value.isEmpty) {
              return 'Ce champ est requis';
            }
            if (label.contains('Email') && !value.contains('@')) {
              return 'Email invalide';
            }
            if (label.contains('Mot de passe') && value.length < 8) {
              return 'Minimum 8 caractères';
            }
            if (label.contains('Confirmer') &&
                value != _passwordController.text) {
              return 'Les mots de passe ne correspondent pas';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    Stream<List<String>>? source,
    Function(String?) onChanged,
  ) {
    if (source == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<List<String>>(
      stream: source,
      builder: (context, snapshot) {
        final items = snapshot.data?.isNotEmpty == true
            ? snapshot.data!
            : (label == 'Ville'
                ? <String>['Ouagadougou']
                : <String>['Cuisine Traditionnelle']);
        final selected = items.contains(value) ? value : items.first;

        if (selected != value) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              onChanged(selected);
            }
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selected,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.brandPrimary,
                  ),
                  items: items
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: onChanged,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStepperControls(BuildContext context, ControlsDetails details) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: details.onStepCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFED7F10),
                  side: const BorderSide(color: Color(0xFFED7F10)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Retour'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: details.onStepContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFED7F10),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_currentStep == 2 ? 'S\'inscrire' : 'Continuer'),
            ),
          ),
        ],
      ),
    );
  }

  void _onStepContinue() {
    if (_formKeys[_currentStep].currentState!.validate()) {
      if (_currentStep < 2) {
        setState(() => _currentStep++);
      } else {
        if (!_acceptsTerms) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Veuillez accepter les conditions d\'utilisation'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        _completeRegistration();
      }
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _completeRegistration() async {
    setState(() => _isLoading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;

      // Étape 1 : Créer le compte Auth si non existant (cas inscription directe)
      if (user == null) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
                email: _emailController.text.trim(),
                password: _passwordController.text);
        user = credential.user;
      }

      if (user == null) throw Exception("Échec de l'authentification");

      // Étape 2 : Créer/Mettre à jour le document 'users' (infos de base)
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': _ownerNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'role': 'restaurant',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Étape 3 : Créer le document 'profiles' (infos spécifiques restaurant)
      await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .set({
        'business_name': _restaurantNameController.text.trim(),
        'location': _addressController.text.trim(),
        'neighborhood': _neighborhoodController.text.trim(),
        'city': _selectedCity == 'Autre (saisir)'
            ? _otherCityController.text.trim()
            : _selectedCity,
        'specialty': _selectedSpecialty,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 32),
              SizedBox(width: 12),
              Text('Inscription réussie !'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Félicitations ${_ownerNameController.text} !'),
              const SizedBox(height: 12),
              Text(
                  'Votre restaurant "${_restaurantNameController.text}" a été inscrit avec succès.'),
              const SizedBox(height: 12),
              const Text(
                  'Vous allez être redirigé vers votre tableau de bord.'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Ferme le dialogue
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const RestaurantOwnerDashboard()),
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFED7F10)),
              child: const Text('Accéder au tableau de bord'),
            ),
          ],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'inscription: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
