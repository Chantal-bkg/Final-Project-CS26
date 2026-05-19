import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_access.dart';
import 'app_shell.dart';
import 'app_theme.dart';
import 'app_widgets.dart';
import 'premium_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _currentUser;
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  bool _isEditing = false;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _businessNameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    setState(() {
      _currentUser = user;
      _isLoading = true;
    });

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final profileDoc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .get();

      if (!mounted) {
        return;
      }

      final userData = userDoc.data() ?? <String, dynamic>{};
      final profileData = profileDoc.data() ?? <String, dynamic>{};

      setState(() {
        _userData = userData;
        _profileData = profileData;
        _nameController.text = (userData['name'] ?? '').toString();
        _phoneController.text = (userData['phone'] ?? '').toString();
        _emailController.text =
            (userData['email'] ?? user.email ?? '').toString();
        _businessNameController.text =
            (profileData['business_name'] ?? '').toString();
        _descriptionController.text =
            (profileData['description'] ?? '').toString();
        _locationController.text = (profileData['location'] ?? '').toString();
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de charger le profil: $e'),
          backgroundColor: AppColors.brandDanger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_currentUser == null) {
      return;
    }
    setState(() => _isLoading = true);

    try {
      final userRole = (_userData?['role'] ?? 'client').toString();
      final batch = FirebaseFirestore.instance.batch();
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid);

      batch.set(
        userRef,
        {
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'email': _emailController.text.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      if (userRole != 'client') {
        final profileRef = FirebaseFirestore.instance
            .collection('profiles')
            .doc(_currentUser!.uid);
        batch.set(
          profileRef,
          {
            'business_name': _businessNameController.text.trim(),
            'description': _descriptionController.text.trim(),
            'location': _locationController.text.trim(),
            'role': userRole,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      await batch.commit();
      if (!mounted) {
        return;
      }

      setState(() {
        _isEditing = false;
        _userData = {
          ...?_userData,
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'email': _emailController.text.trim(),
        };
        _profileData = {
          ...?_profileData,
          'business_name': _businessNameController.text.trim(),
          'description': _descriptionController.text.trim(),
          'location': _locationController.text.trim(),
        };
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil mis a jour avec succes'),
          backgroundColor: AppColors.brandLeaf,
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la mise a jour: $e'),
          backgroundColor: AppColors.brandDanger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoading && _currentUser == null) {
      return Scaffold(
        backgroundColor: AppColors.brandCanvas,
        appBar: AppBar(title: const Text('Mon Profil')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: AuthRequiredView(
            title: 'Profil reserve aux membres',
            message:
                'Connectez-vous pour gerer vos coordonnees, votre espace et vos informations de compte.',
            icon: Icons.lock_outline_rounded,
          ),
        ),
      );
    }

    final userRole = (_userData?['role'] ?? 'client').toString();
    final roleLabel = _roleLabel(userRole);
    final userName = (_userData?['name'] ?? 'Utilisateur').toString();
    final userEmail = (_userData?['email'] ?? _currentUser?.email ?? '').toString();
    final businessName = (_profileData?['business_name'] ?? '').toString();
    final description = (_profileData?['description'] ?? '').toString();
    final location = (_profileData?['location'] ?? '').toString();

    return DumuniScaffold(
      title: 'Mon Profil',
      actions: [
        if (!_isLoading)
          IconButton(
            tooltip: _isEditing ? 'Fermer edition' : 'Modifier',
            icon: Icon(
              _isEditing ? Icons.close_rounded : Icons.edit_note_rounded,
            ),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          ),
      ],
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.brandPrimary),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _ProfileHero(
                  userName: userName,
                  userEmail: userEmail,
                  roleLabel: roleLabel,
                  businessName: businessName,
                ),
                const SizedBox(height: AppSpacing.xl),
                _SectionTitle(
                  title: 'Identite',
                  subtitle:
                      'Des informations claires, scannables et faciles a mettre a jour sur mobile.',
                ),
                const SizedBox(height: AppSpacing.md),
                PremiumCard(
                  child: Column(
                    children: [
                      _buildField(
                        controller: _nameController,
                        label: 'Nom complet',
                        hint: 'Votre nom complet',
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildField(
                        controller: _phoneController,
                        label: 'Telephone',
                        hint: '+226 XX XX XX XX',
                        icon: Icons.phone_iphone_rounded,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _buildField(
                        controller: _emailController,
                        label: 'Adresse email',
                        hint: 'votre@email.com',
                        icon: Icons.alternate_email_rounded,
                        keyboardType: TextInputType.emailAddress,
                        enabled: false,
                      ),
                    ],
                  ),
                ),
                if (userRole != 'client') ...[
                  const SizedBox(height: AppSpacing.xl),
                  _SectionTitle(
                    title:
                        userRole == 'restaurant' ? 'Vitrine metier' : 'Signature formateur',
                    subtitle:
                        'Ce bloc alimente vos ecrans publics et vos parcours premium.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PremiumCard(
                    child: Column(
                      children: [
                        _buildField(
                          controller: _businessNameController,
                          label: userRole == 'restaurant'
                              ? 'Nom du restaurant'
                              : 'Nom de votre espace',
                          hint: userRole == 'restaurant'
                              ? 'Le nom visible de votre adresse'
                              : 'Le nom visible de votre profil formateur',
                          icon: userRole == 'restaurant'
                              ? Icons.storefront_rounded
                              : Icons.school_rounded,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildField(
                          controller: _locationController,
                          label: 'Localisation',
                          hint: 'Ville, quartier, adresse',
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildField(
                          controller: _descriptionController,
                          label: 'Description',
                          hint:
                              'Une phrase claire pour expliquer votre univers et votre savoir-faire',
                          icon: Icons.notes_rounded,
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                _SectionTitle(
                  title: 'Resume',
                  subtitle:
                      'Une lecture rapide de votre position dans le produit.',
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _InsightCard(
                        icon: Icons.badge_rounded,
                        title: 'Role',
                        value: roleLabel,
                        accent: AppColors.brandPrimaryDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _InsightCard(
                        icon: Icons.location_city_rounded,
                        title: 'Zone',
                        value: location.isEmpty ? 'A definir' : location,
                        accent: AppColors.brandLeaf,
                      ),
                    ),
                  ],
                ),
                if (_isEditing) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: SecondaryButton(
                            label: 'Annuler',
                            onPressed: () {
                              setState(() => _isEditing = false);
                              _loadUserData();
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: PremiumButton(
                            label: 'Enregistrer',
                            icon: Icons.check_rounded,
                            onPressed: _updateProfile,
                            isFullWidth: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                _SectionTitle(
                  title: 'Compte',
                  subtitle:
                      'Actions sensibles regroupees dans une zone propre et lisible.',
                ),
                const SizedBox(height: AppSpacing.md),
                PremiumCard(
                  child: Column(
                    children: [
                      _ActionTile(
                        icon: Icons.lock_reset_rounded,
                        title: 'Reinitialiser le mot de passe',
                        subtitle: 'Recevoir un email de reinitialisation',
                        onTap: _changePassword,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _ActionTile(
                        icon: Icons.logout_rounded,
                        title: 'Se deconnecter',
                        subtitle: 'Quitter cet appareil en toute securite',
                        accent: AppColors.brandGold,
                        onTap: _signOut,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _ActionTile(
                        icon: Icons.delete_forever_rounded,
                        title: 'Supprimer le compte',
                        subtitle:
                            'Retirer votre compte et vos documents associes',
                        accent: AppColors.brandDanger,
                        onTap: _deleteAccount,
                      ),
                    ],
                  ),
                ),
                if (description.isNotEmpty && !_isEditing) ...[
                  const SizedBox(height: AppSpacing.xl),
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Apercu public', style: AppTextStyles.cardTitle),
                        const SizedBox(height: AppSpacing.sm),
                        Text(description, style: AppTextStyles.body),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool enabled = true,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final canEdit = enabled && _isEditing;
    return TextField(
      controller: controller,
      enabled: canEdit,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: canEdit ? AppColors.brandSurface : AppColors.brandPrimarySoft,
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'restaurant':
        return 'Restaurateur';
      case 'formateur':
        return 'Formateur';
      default:
        return 'Client';
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) {
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AppShell()),
      (route) => false,
    );
  }

  Future<void> _changePassword() async {
    final email = _currentUser?.email;
    if (email == null) {
      return;
    }
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Email de reinitialisation envoye'),
        backgroundColor: AppColors.brandLeaf,
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final user = _currentUser;
    if (user == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Supprimer le compte'),
            content: const Text(
              'Cette action retire vos documents de profil et tente de supprimer votre compte. Elle peut exiger une reconnexion recente.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Supprimer',
                  style: TextStyle(color: AppColors.brandDanger),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('profiles').doc(user.uid).delete();
    } catch (_) {}
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
    } catch (_) {}

    try {
      await user.delete();
      if (!mounted) {
        return;
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AppShell()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'requires-recent-login'
                ? 'Reconnectez-vous puis recommencez pour supprimer le compte.'
                : 'Suppression impossible: ${e.message ?? e.code}',
          ),
          backgroundColor: AppColors.brandDanger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}

class _ProfileHero extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String roleLabel;
  final String businessName;

  const _ProfileHero({
    required this.userName,
    required this.userEmail,
    required this.roleLabel,
    required this.businessName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppGradients.cta,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.floating,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: Colors.white,
            child: Text(
              userName.isEmpty ? 'U' : userName[0].toUpperCase(),
              style: const TextStyle(
                color: AppColors.brandPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                if (businessName.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    businessName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  userEmail,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    roleLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTextStyles.meta),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;

  const _InsightCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: AppTextStyles.meta),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTextStyles.cardTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color accent;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent = AppColors.brandPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.subtitle),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: AppTextStyles.meta),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.brandMuted,
            ),
          ],
        ),
      ),
    );
  }
}
