import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'app_widgets.dart';

class AppAccess {
  static bool get isSignedIn => FirebaseAuth.instance.currentUser != null;

  static bool requireSignedIn(
    BuildContext context, {
    String message = 'Connectez-vous pour continuer.',
  }) {
    if (isSignedIn) return true;
    showSignInRequired(context, message: message);
    return false;
  }

  static void showSignInRequired(
    BuildContext context, {
    String message = 'Connectez-vous pour continuer.',
  }) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.pushNamed(context, '/login');
  }
}

class AuthRequiredView extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;

  const AuthRequiredView({
    super.key,
    this.title = 'Connexion requise',
    this.message = 'Créez un compte ou connectez-vous pour accéder à cet espace.',
    this.icon = Icons.lock_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return DumuniEmptyState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: 'Se connecter',
      onAction: () => Navigator.pushNamed(context, '/login'),
    );
  }
}

class RoleGate extends StatelessWidget {
  final List<String> allowedRoles;
  final String? role;
  final Widget child;
  final String message;

  const RoleGate({
    super.key,
    required this.allowedRoles,
    required this.role,
    required this.child,
    this.message = 'Cet espace est réservé à un autre type de compte.',
  });

  @override
  Widget build(BuildContext context) {
    if (role == null) {
      return const AuthRequiredView();
    }

    if (!allowedRoles.contains(role)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.brandSurface,
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              border: Border.all(color: AppColors.brandLine),
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.brandMuted, height: 1.4),
            ),
          ),
        ),
      );
    }

    return child;
  }
}

