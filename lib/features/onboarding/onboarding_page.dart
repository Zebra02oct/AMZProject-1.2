import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/login_page.dart';
import '../../services/api_service.dart';
import '../auth/auth_service.dart';
import '../welcome/welcome_page.dart';
import '../../core/app_colors.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.authService,
    required this.apiService,
  });

  final AuthService authService;
  final ApiService apiService;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Page View
          PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            children: [
              _WelcomePage(),
              _QrCodeFeaturePage(),
              _GpsFeaturePage(),
            ],
          ),

          // Bottom Navigation (Dots + Buttons)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 20,
                left: 20,
                right: 20,
                top: 20,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withAlpha(0),
                    Colors.white.withAlpha(200),
                    Colors.white,
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dots Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        width: _currentPage == index ? 32 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage == index
                              ? AppColors.primaryBlue
                              : AppColors.primaryBlueLight.withAlpha(100),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Navigation Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Skip Button (hanya di halaman 1 & 2)
                      if (_currentPage < 2)
                        TextButton(
                          onPressed: () {
                            _pageController.jumpToPage(2);
                          },
                          child: const Text(
                            'Lewati',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 60),

                      // Next/Get Started Button
                      if (_currentPage < 2)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryBlueLight,
                                AppColors.primaryBlue,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withAlpha(100),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOut,
                                );
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Text(
                                      'Selanjutnya',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward, size: 16),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryBlueLight,
                                AppColors.primaryBlue,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withAlpha(100),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () async {
                                // Capture context sebelum async operation
                                final nav = Navigator.of(context);

                                // Mark onboarding as completed
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setBool('has_seen_onboarding', true);

                                if (mounted) {
                                  // Kembali ke welcome page supaya alur baru dipakai
                                  nav.pushReplacement(
                                    MaterialPageRoute(
                                      builder: (ctx) => WelcomePage(
                                        onGetStarted: () {
                                          Navigator.of(ctx).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (_) => LoginPage(
                                                authService: widget.authService,
                                                apiService: widget.apiService,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Text(
                                      'Mulai Sekarang',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============= PAGE 1: WELCOME =============

class _WelcomePage extends StatefulWidget {
  @override
  State<_WelcomePage> createState() => __WelcomePageState();
}

class __WelcomePageState extends State<_WelcomePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _rotateAnimation = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlueDark,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),

          // Animated Icon
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Transform.rotate(
                  angle: _rotateAnimation.value,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha(25),
                      border: Border.all(
                        color: Colors.white.withAlpha(50),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.waving_hand,
                      size: 70,
                      color: AppColors.primaryBlueLight,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 48),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  Colors.white,
                  Colors.white.withAlpha(200),
                ],
              ).createShader(bounds),
              child: const Text(
                'Selamat Datang di QuickPresence!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                  height: 1.4,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Ucapkan selamat tinggal pada absen manual. Rasakan cara baru yang lebih cepat dan modern untuk mencatat kehadiranmu di sekolah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withAlpha(220),
                height: 1.6,
              ),
            ),
          ),

          const Spacer(),
        ],
      ),
    );
  }
}

// ============= PAGE 2: QR CODE FEATURE =============

class _QrCodeFeaturePage extends StatefulWidget {
  @override
  State<_QrCodeFeaturePage> createState() => __QrCodeFeaturePageState();
}

class __QrCodeFeaturePageState extends State<_QrCodeFeaturePage>
    with TickerProviderStateMixin {
  late AnimationController _phoneController;
  late AnimationController _scanController;
  late Animation<double> _phoneSlide;
  late Animation<double> _scanPulse;

  @override
  void initState() {
    super.initState();

    _phoneController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _phoneSlide = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(parent: _phoneController, curve: Curves.easeOut),
    );

    _scanController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _scanPulse = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );

    _phoneController.forward();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlueDark,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),

          // Animated Phone with QR Code
          AnimatedBuilder(
            animation: _phoneController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _phoneSlide.value),
                child: child,
              );
            },
            child: SizedBox(
              height: 300,
              width: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Phone frame
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(50),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          // Status bar
                          Container(
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(14),
                                topRight: Radius.circular(14),
                              ),
                            ),
                          ),
                          // Camera view
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlueDark,
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(14),
                                  bottomRight: Radius.circular(14),
                                ),
                              ),
                              child: Center(
                                child: AnimatedBuilder(
                                  animation: _scanController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _scanPulse.value,
                                      child: Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColors.primaryBlueLight,
                                            width: 2,
                                          ),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.qr_code_2,
                                          color: AppColors.primaryBlueLight,
                                          size: 50,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Scan line animation
                  AnimatedBuilder(
                    animation: _scanController,
                    builder: (context, child) {
                      return Positioned(
                        top: 60 + (60 * _scanController.value),
                        left: 16,
                        right: 16,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryBlueLight.withAlpha(0),
                                AppColors.primaryBlueLight,
                                AppColors.primaryBlueLight.withAlpha(0),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Text(
              'Presensi dalam Sekejap Mata ⚡',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Cukup buka aplikasi dan arahkan kameramu ke QR Code dari guru. Presensi otomatis tercatat kurang dari 3 detik!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withAlpha(200),
                height: 1.6,
              ),
            ),
          ),

          const Spacer(),
        ],
      ),
    );
  }
}

// ============= PAGE 3: GPS FEATURE =============

class _GpsFeaturePage extends StatefulWidget {
  @override
  State<_GpsFeaturePage> createState() => __GpsFeaturePageState();
}

class __GpsFeaturePageState extends State<_GpsFeaturePage>
    with TickerProviderStateMixin {
  late AnimationController _mapController;
  late AnimationController _pinController;
  late Animation<double> _mapFade;
  late Animation<double> _pinBounce;

  @override
  void initState() {
    super.initState();

    _mapController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _mapFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _mapController, curve: Curves.easeIn),
    );

    _pinController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _pinBounce = Tween<double>(begin: 0.0, end: 15.0).animate(
      CurvedAnimation(parent: _pinController, curve: Curves.easeInOut),
    );

    _mapController.forward();
  }

  @override
  void dispose() {
    _mapController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlueDark,
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),

          // Animated Map/Location
          SizedBox(
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Map background
                FadeTransition(
                  opacity: _mapFade,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primaryBlueLight.withAlpha(100),
                          AppColors.primaryBlueDark.withAlpha(200),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.primaryBlueLight.withAlpha(100),
                        width: 2,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _GridPainter(),
                    ),
                  ),
                ),

                // Bouncing pin
                AnimatedBuilder(
                  animation: _pinController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -_pinBounce.value),
                      child: child,
                    );
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryBlueLight,
                          AppColors.primaryBlue,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withAlpha(100),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),

                // Ripple effect
                ...List.generate(
                  2,
                  (index) => AnimatedBuilder(
                    animation: _pinController,
                    builder: (context, child) {
                      final progress = _pinController.value;
                      final delayedProgress =
                          (progress - (index * 0.3)).clamp(0.0, 1.0);

                      return Container(
                        width: 60 + (delayedProgress * 80),
                        height: 60 + (delayedProgress * 80),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryBlue
                                .withAlpha((255 * (1 - delayedProgress)).toInt()),
                            width: 2,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Text(
              'Akurat & Tepat Sasaran 📍',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Dilengkapi dengan verifikasi lokasi cerdas untuk memastikan kamu benar-benar berada di area kelas saat sesi dimulai.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withAlpha(200),
                height: 1.6,
              ),
            ),
          ),

          const Spacer(),
        ],
      ),
    );
  }
}

// Custom painter untuk grid effect
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primaryBlueLight.withAlpha(50)
      ..strokeWidth = 1;

    const gridSize = 20.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw grid lines
    for (double i = 0; i <= size.width; i += gridSize) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    for (double i = 0; i <= size.height; i += gridSize) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }

    // Draw concentric circles
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(
        center,
        (radius / 3) * i,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}
