import 'package:final_project/app_shell.dart';
import 'package:final_project/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:math' as math;
import 'restaurant_owner_registration.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp();
  await initializeDateFormatting('fr_FR', null);
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Immersive status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const MyApp());
}

// ==================== BRAND CONSTANTS ====================
class DumuniBrand {
  // Couleurs identitaires — Nouvelle palette Orange
  static const Color primary = AppColors.brandPrimary;
  static const Color primaryDark = AppColors.brandPrimaryDark;
  static const Color primaryLight = Color(0xFFF57C00);
  static const Color accent = AppColors.brandGold;
  static const Color accentDeep = Color(0xFFFFB74D);
  static const Color sandLight = AppColors.brandPrimarySoft;
  static const Color leafGreen = AppColors.brandLeaf;
  static const Color leafLight = Color(0xFF43A047);
  static const Color sand = AppColors.brandCanvas;
  static const Color darkText = AppColors.brandInk;
  static const Color grey = AppColors.brandMuted;

  static const LinearGradient fireGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.brandPrimary,
      AppColors.brandPrimaryDark,
      AppColors.brandGold,
      Color(0xFFFFB74D),
      AppColors.brandPrimarySoft,
    ],
    stops: [0.0, 0.25, 0.5, 0.75, 1.0],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [AppColors.brandPrimary, AppColors.brandGold],
  );

  static BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
          color: primary.withValues(alpha: 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8)),
      BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2)),
    ],
  );
}

// ==================== APP ====================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DumuniFaso',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/app': (_) => const AppShell(),
      },
      home: const SplashScreen(),
    );
  }
}

// ==================== ANIMATED PATTERN PAINTER ====================
class AfricanPatternPainter extends CustomPainter {
  final double progress;
  AfricanPatternPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    const step = 60.0;
    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        final offset =
            Offset(x + math.sin(progress * math.pi * 2 + y * 0.02) * 5, y);
        final path = Path()
          ..moveTo(offset.dx, offset.dy - 22)
          ..lineTo(offset.dx + 16, offset.dy)
          ..lineTo(offset.dx, offset.dy + 22)
          ..lineTo(offset.dx - 16, offset.dy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }

    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 7; i++) {
      final angle = progress * math.pi * 2 + i * math.pi * 2 / 7;
      final r = size.width * (0.28 + i * 0.04);
      final cx = size.width * 0.5 + math.cos(angle) * r;
      final cy = size.height * 0.42 + math.sin(angle) * r * 0.55;
      canvas.drawCircle(Offset(cx, cy), 18 + i * 7.0, circlePaint);
    }

    final sparkles = [
      Offset(size.width * 0.12, size.height * 0.18),
      Offset(size.width * 0.88, size.height * 0.22),
      Offset(size.width * 0.25, size.height * 0.72),
      Offset(size.width * 0.78, size.height * 0.65),
      Offset(size.width * 0.5, size.height * 0.10),
      Offset(size.width * 0.65, size.height * 0.88),
      Offset(size.width * 0.08, size.height * 0.52),
      Offset(size.width * 0.92, size.height * 0.48),
    ];
    for (int i = 0; i < sparkles.length; i++) {
      final twinkle = (math.sin(progress * math.pi * 4 + i * 1.3) + 1) / 2;
      final sp = Paint()
        ..color = Colors.white.withValues(alpha: 0.08 + twinkle * 0.20)
        ..style = PaintingStyle.fill;
      final sr = 2.5 + twinkle * 3.5;
      canvas.drawCircle(sparkles[i], sr, sp);
      final lp = Paint()
        ..color = Colors.white.withValues(alpha: 0.06 + twinkle * 0.12)
        ..strokeWidth = 1.0;
      canvas.drawLine(sparkles[i].translate(-sr * 2, 0),
          sparkles[i].translate(sr * 2, 0), lp);
      canvas.drawLine(sparkles[i].translate(0, -sr * 2),
          sparkles[i].translate(0, sr * 2), lp);
    }

    final wp = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (int w = 0; w < 3; w++) {
      final wavePath = Path();
      wavePath.moveTo(0, size.height * (0.76 + w * 0.06));
      for (double x = 0; x <= size.width; x += 8) {
        final y = size.height * (0.76 + w * 0.06) +
            math.sin((x / size.width) * math.pi * 3 +
                    progress * math.pi * 2 +
                    w) *
                11;
        wavePath.lineTo(x, y);
      }
      canvas.drawPath(wavePath, wp);
    }
  }

  @override
  bool shouldRepaint(AfricanPatternPainter old) => old.progress != progress;
}

// ==================== SPLASH SCREEN ====================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _patternCtrl;
  late AnimationController _pulseCtrl;

  late Animation<double> _fade;
  late Animation<double> _imageScale;
  late Animation<double> _textSlide;
  late Animation<double> _textFade;
  late Animation<double> _btnSlide;
  late Animation<double> _float;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _mainCtrl = AnimationController(
        duration: const Duration(milliseconds: 2000), vsync: this);
    _floatCtrl = AnimationController(
        duration: const Duration(milliseconds: 3200), vsync: this)
      ..repeat(reverse: true);
    _patternCtrl =
        AnimationController(duration: const Duration(seconds: 12), vsync: this)
          ..repeat();
    _pulseCtrl = AnimationController(
        duration: const Duration(milliseconds: 1600), vsync: this)
      ..repeat(reverse: true);

    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut)));
    _imageScale = Tween<double>(begin: 0.55, end: 1.0).animate(CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack)));
    _textSlide = Tween<double>(begin: 50, end: 0).animate(CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOutCubic)));
    _textFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOut)));
    _btnSlide = Tween<double>(begin: 70, end: 0).animate(CurvedAnimation(
        parent: _mainCtrl,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic)));
    _float = Tween<double>(begin: -14, end: 14)
        .animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));
    _pulse = Tween<double>(begin: 1.0, end: 1.06)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _mainCtrl.forward();
  }

  @override
  void dispose() {
    _mainCtrl.dispose();
    _floatCtrl.dispose();
    _patternCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: DumuniBrand.fireGradient),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _patternCtrl,
              builder: (_, __) => CustomPaint(
                painter: AfricanPatternPainter(progress: _patternCtrl.value),
                size: size,
              ),
            ),
            Positioned(
              top: -60,
              right: -60,
              child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => Transform.scale(
                  scale: _pulse.value,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        Colors.white.withValues(alpha: 0.12),
                        Colors.transparent,
                      ]),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                width: 360,
                height: 360,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.transparent,
                  ]),
                ),
              ),
            ),
            Positioned(
              top: size.height * 0.38,
              right: 24,
              child: AnimatedBuilder(
                animation: _floatCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(0, _float.value * 0.4),
                  child: Column(
                    children: List.generate(
                        5,
                        (i) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: DumuniBrand.accent
                                      .withValues(alpha: 0.6 - i * 0.1),
                                ),
                              ),
                            )),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: size.height * 0.52,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_mainCtrl, _floatCtrl]),
                      builder: (_, child) => Transform.translate(
                        offset: Offset(0, _float.value),
                        child: Opacity(
                          opacity: _fade.value,
                          child: Transform.scale(
                            scale: _imageScale.value,
                            child: child,
                          ),
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseCtrl,
                            builder: (_, __) => Container(
                              width: size.width * 0.65 * _pulse.value,
                              height: size.width * 0.65 * _pulse.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(colors: [
                                  DumuniBrand.accent.withValues(alpha: 0.25),
                                  Colors.transparent,
                                ]),
                              ),
                            ),
                          ),
                          Image.asset('assets/images/imge2.png',
                              fit: BoxFit.contain, width: double.infinity),
                        ],
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _mainCtrl,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _textSlide.value),
                      child: Opacity(opacity: _textFade.value, child: child),
                    ),
                    child: Column(
                      children: [
                        _DumuniLogo(size: 56),
                        const SizedBox(height: 6),
                        Container(
                          width: 48,
                          height: 3,
                          decoration: BoxDecoration(
                            color: DumuniBrand.accent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Saveurs authentiques du Burkina Faso',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                            letterSpacing: 0.8,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                offset: const Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  AnimatedBuilder(
                    animation: _mainCtrl,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _btnSlide.value),
                      child: Opacity(opacity: _textFade.value, child: child),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          _GlowButton(
                            label: 'Découvrir',
                            icon: Icons.explore_rounded,
                            onPressed: () async {
                              await FirebaseAuth.instance.signOut();
                              if (context.mounted) {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const AppShell()));
                              }
                            },
                          ),
                          const SizedBox(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedBuilder(
                                animation: _pulseCtrl,
                                builder: (_, child) => Transform.scale(
                                  scale: 0.97 + _pulse.value * 0.03,
                                  child: child,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    // Utilisation d'un fond sombre léger pour faire ressortir le blanc pur
                                    color: Colors.black.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('🇧🇫',
                                          style: TextStyle(fontSize: 16)),
                                      SizedBox(width: 10),
                                      Text(
                                        'Fait avec ♥ au Burkina Faso',
                                        style: TextStyle(
                                          color: Colors
                                              .white, // Blanc pur : fini le flou !
                                          fontSize:
                                              13, // Taille optimisée pour la netteté
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== GLOW BUTTON WIDGET ====================
class _GlowButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _GlowButton(
      {required this.label, required this.icon, required this.onPressed});

  @override
  State<_GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<_GlowButton>
    with TickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late AnimationController _shimmerCtrl;
  late AnimationController _glowCtrl;
  late Animation<double> _scale;
  late Animation<double> _shimmer;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        duration: const Duration(milliseconds: 120), vsync: this);
    _scale = Tween<double>(begin: 1.0, end: 0.95)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));

    _shimmerCtrl = AnimationController(
        duration: const Duration(milliseconds: 1800), vsync: this)
      ..repeat(reverse: false);
    _shimmer = Tween<double>(begin: -1.5, end: 2.5).animate(
        CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut));

    _glowCtrl = AnimationController(
        duration: const Duration(milliseconds: 1400), vsync: this)
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.35, end: 0.65)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    _shimmerCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_scale, _shimmer, _glow]),
        builder: (_, __) => Transform.scale(
          scale: _scale.value,
          child: Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFFB74D),
                  Color(0xFFFF9800),
                  Color(0xFFF57C00)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: DumuniBrand.accent.withValues(alpha: _glow.value),
                  blurRadius: 28,
                  spreadRadius: 2,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Transform.translate(
                      offset: Offset(_shimmer.value * 300, 0),
                      child: Transform(
                        transform: Matrix4.skewX(-0.3),
                        child: Container(
                          width: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.label,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF3E1A00),
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                          child: Icon(widget.icon,
                              color: const Color(0xFF3E1A00), size: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== LOGO WIDGET ====================
class _DumuniLogo extends StatelessWidget {
  final double size;
  const _DumuniLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
          shadows: const [
            Shadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
          ],
        ),
        children: [
          TextSpan(
            text: 'Dumuni',
            style: TextStyle(
                fontSize: size,
                color: Colors.white,
                fontWeight: FontWeight.w900),
          ),
          TextSpan(
            text: 'F',
            style: TextStyle(
                fontSize: size,
                color: DumuniBrand.accent,
                fontWeight: FontWeight.w900),
          ),
          TextSpan(
            text: 'aso',
            style: TextStyle(
                fontSize: size,
                color: Colors.white,
                fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _DumuniLogoColored extends StatelessWidget {
  final double size;
  const _DumuniLogoColored({required this.size});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'Dumuni',
            style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w900,
                color: DumuniBrand.primary),
          ),
          TextSpan(
            text: 'F',
            style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w900,
                color: DumuniBrand.leafGreen),
          ),
          TextSpan(
            text: 'aso',
            style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.w900,
                color: DumuniBrand.primary),
          ),
        ],
      ),
    );
  }
}

// ==================== AUTH SERVICE ====================
class AuthService {
  Future<Map<String, dynamic>> registerUser({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'email-already-in-use':
          msg = 'Cet email est déjà utilisé';
          break;
        case 'invalid-email':
          msg = 'Email invalide';
          break;
        case 'weak-password':
          msg = 'Mot de passe trop faible (min. 6 caractères)';
          break;
        case 'network-request-failed':
          msg = 'Erreur réseau';
          break;
        default:
          msg = e.message ?? 'Erreur d\'inscription';
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }

    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {'success': false, 'message': 'Uid introuvable'};

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return {'success': true, 'uid': uid, 'message': 'Inscription réussie'};
    } on FirebaseException catch (e) {
      return {
        'success': false,
        'message': 'Erreur Firestore: ${e.message ?? e.code}'
      };
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'user-not-found':
          msg = 'Aucun compte avec cet email';
          break;
        case 'wrong-password':
          msg = 'Mot de passe incorrect';
          break;
        case 'invalid-credential':
          msg = 'Email ou mot de passe incorrect';
          break;
        case 'invalid-email':
          msg = 'Email invalide';
          break;
        case 'user-disabled':
          msg = 'Compte désactivé';
          break;
        default:
          msg = e.message ?? 'Erreur de connexion';
      }
      return {'success': false, 'message': msg};
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }

    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return {'success': false, 'message': 'Connexion échouée'};

    try {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        return {
          'success': true,
          'userData': doc.data() as Map<String, dynamic>,
          'message': 'Connexion réussie'
        };
      }
      return {'success': false, 'message': 'Données utilisateur introuvables'};
    } catch (e) {
      return {'success': false, 'message': 'Erreur récupération: $e'};
    }
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();
  User? getCurrentUser() => FirebaseAuth.instance.currentUser;
  bool isUserLoggedIn() => FirebaseAuth.instance.currentUser != null;
}

// ==================== LOGIN SCREEN ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  late AnimationController _bgCtrl;
  late AnimationController _contentCtrl;
  late Animation<double> _headerFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _contentFade;

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(duration: const Duration(seconds: 14), vsync: this)
          ..repeat();
    _contentCtrl = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _headerFade = CurvedAnimation(
      parent: _contentCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    final slideAnimation = CurvedAnimation(
      parent: _contentCtrl,
      curve: const Interval(0.22, 1.0, curve: Curves.easeOutCubic),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(slideAnimation);
    _contentFade = CurvedAnimation(
      parent: _contentCtrl,
      curve: const Interval(0.22, 1.0, curve: Curves.easeOut),
    );
    _contentCtrl.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _bgCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final result = await _authService.loginUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    setState(() => _isLoading = false);
    if (!mounted) return;

    if (result['success']) {
      final userData = result['userData'] as Map<String, dynamic>;
      final userRole = userData['role'].toString();
      _showSuccessDialog(
        account: {
          'name': userData['name'],
          'role': userRole,
          'restaurant': userData['restaurant'] ?? '',
        },
        userData: userData,
      );
    } else {
      _showErrorDialog('Connexion impossible', result['message'].toString());
    }
  }

  void _showSuccessDialog({
    required Map<String, dynamic> account,
    required Map<String, dynamic> userData,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.brandLeafSoft,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.brandLeaf),
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.brandLeaf,
                  size: 40,
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              const Text('Connexion reussie', style: AppTextStyles.pageTitle),
              const SizedBox(height: AppSpacing.space8),
              Text(
                (account['name'] ?? 'Bienvenue').toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.brandMuted,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.space20),
              SizedBox(
                width: double.infinity,
                child: _AuthPrimaryActionButton(
                  label: 'Continuer',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => (account['role'] == 'restaurant' ||
                                account['role'] == 'formateur')
                            ? AppShell(userData: userData)
                            : const AppShell(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECEA),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.brandDanger),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.brandDanger,
                  size: 38,
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              Text(title, style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.space8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.brandMuted,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.space20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Reessayer',
                  style: TextStyle(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScreenScaffold(
      backgroundController: _bgCtrl,
      header: FadeTransition(
        opacity: _headerFade,
        child: _AuthHeroHeader(
          badge: 'Connexion premium',
          title: 'Reprenez votre parcours culinaire la ou vous l avez laisse.',
          subtitle:
              'Accedez a vos favoris, reservations, messages et recommandations.',
          onBack: () => Navigator.pop(context),
        ),
      ),
      body: SlideTransition(
        position: _contentSlide,
        child: FadeTransition(
          opacity: _contentFade,
          child: _AuthSheet(
            topTag: 'Se connecter',
            title: 'Heureux de vous revoir',
            subtitle:
                'Une experience mobile soignee pour reserver, sauvegarder et discuter sans friction.',
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AuthField(
                    controller: _emailController,
                    label: 'Adresse email',
                    hint: 'votre@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.alternate_email_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez renseigner votre email';
                      }
                      if (!value.contains('@')) {
                        return 'Adresse email invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthField(
                    controller: _passwordController,
                    label: 'Mot de passe',
                    hint: 'Votre mot de passe',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    validator: (value) => value == null || value.isEmpty
                        ? 'Veuillez renseigner votre mot de passe'
                        : null,
                    suffix: IconButton(
                      tooltip: _obscurePassword
                          ? 'Afficher le mot de passe'
                          : 'Masquer le mot de passe',
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _showErrorDialog(
                        'Mot de passe oublie',
                        'Cette action sera reliee a un vrai flux de reinitialisation dans une prochaine iteration.',
                      ),
                      child: const Text('Mot de passe oublie ?'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  _AuthInfoPanel(
                    title: 'Connexion reelle',
                    subtitle:
                        'Utilisez votre compte DumuniFaso pour retrouver vos favoris, reservations et espaces metier.',
                    child: const Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.brandLeaf,
                          size: 20,
                        ),
                        SizedBox(width: AppSpacing.space8),
                        Expanded(
                          child: Text(
                            'Les comptes de demonstration ont ete retires pour garder un workflow 100% coherent avec vos donnees Firebase.',
                            style: AppTextStyles.meta,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space20),
                  _AuthPrimaryActionButton(
                    label: 'Entrer dans DumuniFaso',
                    icon: Icons.login_rounded,
                    isLoading: _isLoading,
                    onPressed: _login,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthBottomPrompt(
                    prompt: 'Pas encore de compte ?',
                    action: 'Creer un compte',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== REGISTER SCREEN ====================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  bool _isLoading = false;
  String? _selectedRole = 'client';

  late AnimationController _bgCtrl;
  late AnimationController _contentCtrl;
  late Animation<double> _headerFade;
  late Animation<Offset> _contentSlide;
  late Animation<double> _contentFade;

  final List<Map<String, dynamic>> _roles = const [
    {
      'value': 'client',
      'label': 'Client',
      'icon': Icons.favorite_border_rounded,
      'description': 'Sauvegarder, reserver, decouvrir',
      'color': AppColors.brandLeaf,
    },
    {
      'value': 'restaurant',
      'label': 'Restaurant',
      'icon': Icons.storefront_rounded,
      'description': 'Publier vos plats et menus',
      'color': AppColors.brandPrimaryDark,
    },
    {
      'value': 'formateur',
      'label': 'Formateur',
      'icon': Icons.school_rounded,
      'description': 'Partager vos tutoriels',
      'color': AppColors.brandInfo,
    },
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(duration: const Duration(seconds: 14), vsync: this)
          ..repeat();
    _contentCtrl = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _headerFade = CurvedAnimation(
      parent: _contentCtrl,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    final slideAnimation = CurvedAnimation(
      parent: _contentCtrl,
      curve: const Interval(0.22, 1.0, curve: Curves.easeOutCubic),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(slideAnimation);
    _contentFade = CurvedAnimation(
      parent: _contentCtrl,
      curve: const Interval(0.22, 1.0, curve: Curves.easeOut),
    );
    _contentCtrl.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _bgCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      _showSnack('Veuillez accepter les conditions', AppColors.brandGold);
      return;
    }
    if (_selectedRole == null) {
      _showSnack('Veuillez selectionner un role', AppColors.brandGold);
      return;
    }

    setState(() => _isLoading = true);
    final result = await _authService.registerUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      role: _selectedRole!,
    );
    setState(() => _isLoading = false);
    if (!mounted) return;

    if (result['success']) {
      if (_selectedRole == 'restaurant') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const RestaurantOwnerRegistration(),
          ),
        );
      } else {
        _showSnack('Inscription reussie', AppColors.brandLeaf);
        Navigator.pop(context);
      }
    } else {
      _showSnack(
        'Erreur: ${result['message']}',
        AppColors.brandDanger,
      );
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScreenScaffold(
      backgroundController: _bgCtrl,
      header: FadeTransition(
        opacity: _headerFade,
        child: _AuthHeroHeader(
          badge: 'Creer votre espace',
          title:
              'Entrez dans un univers culinaire plus chaleureux et plus fluide.',
          subtitle:
              'Choisissez votre role puis creez un compte pense pour le mobile et l action rapide.',
          onBack: () => Navigator.pop(context),
        ),
      ),
      body: SlideTransition(
        position: _contentSlide,
        child: FadeTransition(
          opacity: _contentFade,
          child: _AuthSheet(
            topTag: 'Inscription',
            title: 'Ouvrir un compte DumuniFaso',
            subtitle:
                'Une base propre pour reserver, publier, apprendre ou faire rayonner votre adresse.',
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AuthSectionLabel('Je suis'),
                  const SizedBox(height: AppSpacing.space8),
                  _AuthRoleSelector(
                    roles: _roles,
                    selectedRole: _selectedRole,
                    onSelected: (value) =>
                        setState(() => _selectedRole = value),
                  ),
                  const SizedBox(height: AppSpacing.space20),
                  _AuthField(
                    controller: _nameController,
                    label: 'Nom complet',
                    hint: 'Votre nom complet',
                    prefixIcon: Icons.badge_rounded,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Ce champ est requis'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthField(
                    controller: _phoneController,
                    label: 'Telephone',
                    hint: '+226 XX XX XX XX',
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_iphone_rounded,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Ce champ est requis'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthField(
                    controller: _emailController,
                    label: 'Adresse email',
                    hint: 'votre@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.alternate_email_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ce champ est requis';
                      }
                      if (!value.contains('@')) {
                        return 'Adresse email invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthField(
                    controller: _passwordController,
                    label: 'Mot de passe',
                    hint: 'Minimum 6 caracteres',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ce champ est requis';
                      }
                      if (value.length < 6) {
                        return 'Minimum 6 caracteres';
                      }
                      return null;
                    },
                    suffix: IconButton(
                      tooltip: _obscurePassword
                          ? 'Afficher le mot de passe'
                          : 'Masquer le mot de passe',
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthField(
                    controller: _confirmPasswordController,
                    label: 'Confirmer le mot de passe',
                    hint: 'Retapez votre mot de passe',
                    prefixIcon: Icons.verified_user_outlined,
                    obscureText: _obscureConfirmPassword,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ce champ est requis';
                      }
                      if (value != _passwordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                    suffix: IconButton(
                      tooltip: _obscureConfirmPassword
                          ? 'Afficher la confirmation'
                          : 'Masquer la confirmation',
                      onPressed: () => setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      ),
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthTermsRow(
                    value: _acceptTerms,
                    onChanged: (value) =>
                        setState(() => _acceptTerms = value ?? false),
                  ),
                  const SizedBox(height: AppSpacing.space20),
                  _AuthPrimaryActionButton(
                    label: 'Creer mon compte',
                    icon: Icons.person_add_alt_1_rounded,
                    isLoading: _isLoading,
                    onPressed: _register,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  _AuthBottomPrompt(
                    prompt: 'Vous avez deja un compte ?',
                    action: 'Se connecter',
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthScreenScaffold extends StatelessWidget {
  final AnimationController backgroundController;
  final Widget header;
  final Widget body;

  const _AuthScreenScaffold({
    required this.backgroundController,
    required this.header,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.brandCanvas,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: backgroundController,
            builder: (_, __) {
              final t = backgroundController.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(math.cos(t * math.pi * 2) * 0.5, -1),
                    end: Alignment(math.sin(t * math.pi * 2) * 0.5, 1),
                    colors: const [
                      AppColors.brandInk,
                      AppColors.brandPrimaryDark,
                      AppColors.brandPrimary,
                    ],
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: backgroundController,
            builder: (_, __) => CustomPaint(
              painter:
                  AfricanPatternPainter(progress: backgroundController.value),
              size: size,
            ),
          ),
          Positioned(
            top: -80,
            right: -50,
            child: _AuthGlowOrb(
              size: 200,
              color: AppColors.brandGold.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            top: 180,
            left: -70,
            child: _AuthGlowOrb(
              size: 170,
              color: AppColors.brandLeaf.withValues(alpha: 0.12),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  const SizedBox(height: AppSpacing.space20),
                  body,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthHeroHeader extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  const _AuthHeroHeader({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: 'Retour',
          child: IconButton(
            tooltip: 'Retour',
            onPressed: onBack,
            icon: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space12,
            vertical: AppSpacing.space8,
          ),
          decoration: BoxDecoration(
            color: AppColors.brandLeaf.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Text(
            badge,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space16),
        const _DumuniLogoColored(size: 30),
        const SizedBox(height: AppSpacing.space16),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            height: 1.08,
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.82),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _AuthSheet extends StatelessWidget {
  final String topTag;
  final String title;
  final String subtitle;
  final Widget child;

  const _AuthSheet({
    required this.topTag,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space24),
      decoration: BoxDecoration(
        gradient: AppGradients.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.brandLine),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandInk.withValues(alpha: 0.10),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8,
            ),
            decoration: BoxDecoration(
              color: AppColors.brandPrimarySoft,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              topTag,
              style: const TextStyle(
                color: AppColors.brandPrimaryDark,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space16),
          Text(title, style: AppTextStyles.pageTitle),
          const SizedBox(height: AppSpacing.space8),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.brandMuted,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.space24),
          child,
        ],
      ),
    );
  }
}

class _AuthInfoPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _AuthInfoPanel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: AppColors.brandSurface,
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        border: Border.all(color: AppColors.brandLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.cardTitle),
          const SizedBox(height: AppSpacing.space4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.brandMuted,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          child,
        ],
      ),
    );
  }
}

class _AuthDemoTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _AuthDemoTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.space12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            border: Border.all(color: AppColors.brandLine),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.cardTitle),
                    const SizedBox(height: AppSpacing.space2),
                    Text(subtitle, style: AppTextStyles.meta),
                  ],
                ),
              ),
              const Icon(
                Icons.touch_app_rounded,
                color: AppColors.brandMuted,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AuthSectionLabel(label),
        const SizedBox(height: AppSpacing.space8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(prefixIcon),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

class _AuthSectionLabel extends StatelessWidget {
  final String label;

  const _AuthSectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.brandInk,
        fontSize: 13.5,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _AuthRoleSelector extends StatelessWidget {
  final List<Map<String, dynamic>> roles;
  final String? selectedRole;
  final ValueChanged<String> onSelected;

  const _AuthRoleSelector({
    required this.roles,
    required this.selectedRole,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: roles.map((role) {
        final isSelected = selectedRole == role['value'];
        final color = role['color'] as Color;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onSelected(role['value'].toString()),
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              child: Ink(
                padding: const EdgeInsets.all(AppSpacing.space16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.14)
                      : AppColors.brandSurface,
                  borderRadius: BorderRadius.circular(AppRadius.radius16),
                  border: Border.all(
                    color: isSelected ? color : AppColors.brandLine,
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.18)
                            : AppColors.brandCanvas,
                        borderRadius: BorderRadius.circular(AppRadius.radius12),
                      ),
                      child: Icon(
                        role['icon'] as IconData,
                        color: isSelected ? color : AppColors.brandMuted,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            role['label'].toString(),
                            style: const TextStyle(
                              color: AppColors.brandInk,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            role['description'].toString(),
                            style: const TextStyle(
                              color: AppColors.brandMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? color : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? color : AppColors.brandLine,
                          width: 1.4,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 16,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AuthTermsRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _AuthTermsRow({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.translate(
          offset: const Offset(-6, -6),
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.brandPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radius8),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  color: AppColors.brandMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
                children: [
                  TextSpan(text: 'J accepte les '),
                  TextSpan(
                    text: 'Conditions d utilisation',
                    style: TextStyle(
                      color: AppColors.brandPrimaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(text: ' et la '),
                  TextSpan(
                    text: 'Politique de confidentialite',
                    style: TextStyle(
                      color: AppColors.brandPrimaryDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthPrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isLoading;

  const _AuthPrimaryActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppGradients.cta,
          borderRadius: BorderRadius.circular(AppRadius.radius16),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandPrimary.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radius16),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.3,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: AppSpacing.space8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AuthBottomPrompt extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback onTap;

  const _AuthBottomPrompt({
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(
            prompt,
            style: const TextStyle(
              color: AppColors.brandMuted,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: const TextStyle(
                color: AppColors.brandPrimaryDark,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthGlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AuthGlowOrb({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}
