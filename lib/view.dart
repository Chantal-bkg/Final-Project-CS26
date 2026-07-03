import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const FasoFoodApp());
}

class FasoFoodApp extends StatelessWidget {
  const FasoFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FasoFood',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
      home: const FasoFoodSplashScreen(),
    );
  }
}

class FasoFoodSplashScreen extends StatefulWidget {
  const FasoFoodSplashScreen({super.key});

  @override
  State<FasoFoodSplashScreen> createState() => _FasoFoodSplashScreenState();
}

class _FasoFoodSplashScreenState extends State<FasoFoodSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFC6690D), // Orange foncé
                Color(0xFFED7F10), // Orange principal
                Color(0xFFFFA142), // Orange clair
                Color(0xFFFFA000), // Orange doré
                Color(0xFFFFB300), // Jaune-orange
                Color(0xFFD4E157), // Jaune-vert
                Color(0xFF9CCC65), // Vert clair
                Color(0xFF66BB6A), // Vert moyen
                Color(0xFF4CAF50), // Vert
                Color(0xFF388E3C), // Vert foncé saturé en bas
              ],
              stops: [0.0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.65, 0.8, 0.9, 1.0],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const Spacer(flex: 5),

                  // Logo marmite
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: CustomPaint(
                        size: const Size(120, 120),
                        painter: FasoFoodPotPainter(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Titre FasoFood
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: const Text(
                      'FasoFood',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Sous-titre
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: const Text(
                      'Goûtez à la richesse culinaire\ndu Burkina Faso',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),

                  const Spacer(flex: 6),

                  // Bouton Explorer
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Bienvenue sur FasoFood !'),
                                backgroundColor: Color(0xFF4CAF50),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFED7F10),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Explorer',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Painter pour la marmite FasoFood
class FasoFoodPotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // ========== COUVERCLE BLANC ==========
    paint.color = const Color(0xFFFFFBF0);

    // Ellipse du couvercle
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, centerY - 22),
        width: 75,
        height: 20,
      ),
      paint,
    );

    // Bouton jaune du couvercle
    paint.color = const Color(0xFFFFD54F);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, centerY - 30),
        width: 18,
        height: 12,
      ),
      paint,
    );

    // Reflet sur bouton
    paint.color = const Color(0xFFFFE082);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX - 2, centerY - 32),
        width: 8,
        height: 4,
      ),
      paint,
    );

    // ========== POIGNÉES MARRON ==========
    paint.color = const Color(0xFF8D6E63);

    // Poignée gauche
    final leftHandle = Path();
    leftHandle.moveTo(centerX - 35, centerY - 3);
    leftHandle.cubicTo(
      centerX - 48, centerY - 5,
      centerX - 50, centerY + 3,
      centerX - 48, centerY + 10,
    );
    leftHandle.cubicTo(
      centerX - 46, centerY + 15,
      centerX - 38, centerY + 15,
      centerX - 35, centerY + 8,
    );
    leftHandle.close();
    canvas.drawPath(leftHandle, paint);

    // Point sur poignée gauche
    paint.color = const Color(0xFF6D4C41);
    canvas.drawCircle(Offset(centerX - 46, centerY + 3), 2.5, paint);

    // Poignée droite
    paint.color = const Color(0xFF8D6E63);
    final rightHandle = Path();
    rightHandle.moveTo(centerX + 35, centerY - 3);
    rightHandle.cubicTo(
      centerX + 48, centerY - 5,
      centerX + 50, centerY + 3,
      centerX + 48, centerY + 10,
    );
    rightHandle.cubicTo(
      centerX + 46, centerY + 15,
      centerX + 38, centerY + 15,
      centerX + 35, centerY + 8,
    );
    rightHandle.close();
    canvas.drawPath(rightHandle, paint);

    // Point sur poignée droite
    paint.color = const Color(0xFF6D4C41);
    canvas.drawCircle(Offset(centerX + 46, centerY + 3), 2.5, paint);

    // ========== PARTIE ORANGE DU POT ==========
    paint.color = const Color(0xFFED7F10);

    final orangePart = Path();
    orangePart.moveTo(centerX - 35, centerY - 12);
    orangePart.lineTo(centerX - 33, centerY + 6);
    orangePart.lineTo(centerX + 33, centerY + 6);
    orangePart.lineTo(centerX + 35, centerY - 12);
    orangePart.close();
    canvas.drawPath(orangePart, paint);

    // Ombre partie orange
    paint.color = const Color(0xFFC6690D);
    final orangeShadow = Path();
    orangeShadow.moveTo(centerX - 33, centerY - 10);
    orangeShadow.lineTo(centerX - 31, centerY + 4);
    orangeShadow.lineTo(centerX - 26, centerY + 4);
    orangeShadow.lineTo(centerX - 28, centerY - 10);
    orangeShadow.close();
    canvas.drawPath(orangeShadow, paint);

    // ========== PARTIE VERTE DU POT ==========
    paint.color = const Color(0xFF4CAF50);

    final greenPart = Path();
    greenPart.moveTo(centerX - 33, centerY + 6);
    greenPart.quadraticBezierTo(
      centerX - 35, centerY + 22,
      centerX - 29, centerY + 35,
    );
    greenPart.lineTo(centerX + 29, centerY + 35);
    greenPart.quadraticBezierTo(
      centerX + 35, centerY + 22,
      centerX + 33, centerY + 6,
    );
    greenPart.close();
    canvas.drawPath(greenPart, paint);

    // Ombre partie verte
    paint.color = const Color(0xFF388E3C);
    final greenShadow = Path();
    greenShadow.moveTo(centerX - 31, centerY + 8);
    greenShadow.quadraticBezierTo(
      centerX - 33, centerY + 20,
      centerX - 27, centerY + 33,
    );
    greenShadow.lineTo(centerX - 22, centerY + 33);
    greenShadow.quadraticBezierTo(
      centerX - 28, centerY + 20,
      centerX - 26, centerY + 8,
    );
    greenShadow.close();
    canvas.drawPath(greenShadow, paint);

    // ========== ÉTOILE JAUNE ==========
    paint.style = PaintingStyle.fill;
    paint.color = const Color.fromARGB(255, 233, 168, 28);

    _drawStar(
      canvas,
      centerX,
      centerY + 6,
      5,
      12,
      5,
      paint,
    );

    // Contour vert de l'étoile
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.2;
    paint.color = const Color(0xFF4CAF50);
    _drawStar(
      canvas,
      centerX,
      centerY + 6,
      5,
      12,
      5,
      paint,
    );

    // Reflet sur couvercle
    paint.style = PaintingStyle.fill;
    paint.color = Colors.white.withOpacity(0.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX - 8, centerY - 25),
        width: 22,
        height: 5,
      ),
      paint,
    );
  }

  void _drawStar(Canvas canvas, double x, double y, int points,
      double outerRadius, double innerRadius, Paint paint) {
    final path = Path();
    final angle = math.pi / points;

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final currentAngle = i * angle - math.pi / 2;
      final dx = x + radius * math.cos(currentAngle);
      final dy = y + radius * math.sin(currentAngle);

      if (i == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}