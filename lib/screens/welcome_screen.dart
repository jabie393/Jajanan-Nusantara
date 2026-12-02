import 'package:flutter/material.dart';

import '../controllers/snack_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/batik_pattern_painter.dart';
import 'main_shell_screen.dart';

/// Welcome / Splash landing screen matching Screen 1 of the reference UI
/// with an organic tonal batik backdrop and seamless transparent hero tray.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.controller,
  });

  final SnackController controller;

  void _navigateToHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            MainShellScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Rich layered deep teal background.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0xFF0E6F73),
                  AppColors.primary,
                  Color(0xFF064649),
                ],
                stops: <double>[0.0, 0.45, 1.0],
              ),
            ),
          ),
          // Organic tonal batik motif isolated in a RepaintBoundary.
          const RepaintBoundary(
            child: CustomPaint(
              painter: BatikPatternPainter(),
            ),
          ),
          // Soft ambient vignette & warm center glow behind the tampah.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.14),
                radius: 0.72,
                colors: <Color>[
                  Color(0x28F2D479),
                  Color(0x000B666A),
                  Color(0x4A032A2D),
                ],
                stops: <double>[0.0, 0.55, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 18),
                  const _PartnerLogosPill(),
                  const Spacer(flex: 2),
                  // Refined editorial eyebrow heading.
                  const Text(
                    'Ensiklopedia\nDigital',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFF3F8F8),
                      fontSize: 18.5,
                      fontWeight: FontWeight.w500,
                      height: 1.32,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtle golden divider ornament.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 28,
                        height: 1,
                        color: const Color(0x66E5C158),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 11,
                          color: AppColors.accentGold,
                        ),
                      ),
                      Container(
                        width: 28,
                        height: 1,
                        color: const Color(0x66E5C158),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Warm golden display title.
                  RepaintBoundary(
                    child: ShaderMask(
                      shaderCallback: (Rect bounds) {
                        return const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            Color(0xFFFCE79A),
                            AppColors.accentGold,
                            Color(0xFFCCA034),
                          ],
                        ).createShader(bounds);
                      },
                      child: const Text(
                        'Jajanan\nNusantara',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          fontStyle: FontStyle.italic,
                          fontFamily: 'serif',
                          height: 1.06,
                          letterSpacing: 0.4,
                          shadows: <Shadow>[
                            Shadow(
                              color: Color(0x59032426),
                              offset: Offset(0, 4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Natural, soft-bordered region badge.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xF7FFFDF8),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0x80E5C158),
                        width: 1.1,
                      ),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x2B032629),
                          blurRadius: 12,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Jawa Timur\n(Se-Blitar Raya)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Transparent woven bamboo tray resting naturally on backdrop.
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          // Soft ground shadow beneath the tray.
                          Positioned(
                            bottom: 8,
                            child: Container(
                              width: 240,
                              height: 36,
                              decoration: const BoxDecoration(
                                gradient: RadialGradient(
                                  colors: <Color>[
                                    Color(0x66021D1F),
                                    Color(0x00021D1F),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 310,
                              maxHeight: 270,
                            ),
                            child: Image.asset(
                              'assets/images/illustrations/tampah_hero.png',
                              fit: BoxFit.contain,
                              cacheWidth: 680,
                              errorBuilder: (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) {
                                return const Icon(
                                  Icons.bakery_dining_rounded,
                                  color: AppColors.accentGold,
                                  size: 72,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Smooth pill-shaped "Masuk" action button.
                  SizedBox(
                    width: 184,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _navigateToHome(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFFDF9),
                        foregroundColor: AppColors.primaryDark,
                        elevation: 5,
                        shadowColor: const Color(0x45022326),
                        side: const BorderSide(
                          color: Color(0x66E5C158),
                          width: 1.1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            'Masuk',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(flex: 1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// White rounded capsule bar showcasing supporting institution logos in order:
/// Kementerian Kebudayaan | Dana Indonesiaraya | LPDP.
class _PartnerLogosPill extends StatelessWidget {
  const _PartnerLogosPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0x80E5C158),
          width: 1.1,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E032426),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              'assets/images/logos/logo_kemenbud.png',
              height: 25,
              cacheHeight: 96,
              fit: BoxFit.contain,
            ),
            const _LogoDivider(),
            Image.asset(
              'assets/images/logos/logo_dana_indonesiana.png',
              height: 24,
              cacheHeight: 96,
              fit: BoxFit.contain,
            ),
            const _LogoDivider(),
            Image.asset(
              'assets/images/logos/logo_lpdp.png',
              height: 22,
              cacheHeight: 96,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoDivider extends StatelessWidget {
  const _LogoDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.2,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0xFF6B777D),
    );
  }
}
