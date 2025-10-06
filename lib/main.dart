import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'dart:math' as math;
import 'app_theme.dart';
import 'results_page.dart';
import 'splash_screen.dart';
import 'theme_toggle_widget.dart';
import 'virus_total_service.dart';
import 'google_safe_browsing_service.dart';
import 'ip_geolocation_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Security Scanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const SplashScreen(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  bool _isButtonHovered = false;

  late AnimationController _fadeAnimationController;
  late AnimationController _liquidAnimationController;
  late AnimationController _shakeAnimationController;
  late AnimationController _pulseAnimationController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _liquidAnimation;
  late Animation<double> _shakeAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeAnimationController, curve: Curves.easeIn),
    );
    _fadeAnimationController.forward();

    _liquidAnimationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    _liquidAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _liquidAnimationController, curve: Curves.easeInOut),
    );

    _shakeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _shakeAnimationController, curve: Curves.elasticIn),
    );

    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseAnimationController, curve: Curves.easeOut),
    );
  }

  void _triggerShake() {
    _shakeAnimationController.forward(from: 0.0);
  }

  void _triggerPulse() {
    _pulseAnimationController.forward(from: 0.0).then((_) {
      _pulseAnimationController.reverse();
    });
  }

  void _triggerHaptic() {
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 375;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ThemeToggleWidget(
              isDark: isDark,
              onToggle: () {
                _triggerHaptic();
                MyApp.of(context)?.toggleTheme();
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _liquidAnimation,
            builder: (context, child) {
              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [
                            const Color(0xFF1A1A2E),
                            const Color(0xFF16213E),
                            const Color(0xFF0F3460),
                          ]
                        : [
                            AppTheme.primaryGreen.withValues(
                                alpha: 0.05 + (_liquidAnimation.value * 0.08)),
                            AppTheme.accentGreen.withValues(
                                alpha: 0.02 + (_liquidAnimation.value * 0.06)),
                            Colors.white.withValues(alpha: 0.95),
                          ],
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 20 : 24,
                ),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      SizedBox(height: screenHeight * 0.08),
                      GestureDetector(
                        onTap: _triggerPulse,
                        child: AnimatedBuilder(
                          animation: Listenable.merge(
                              [_liquidAnimation, _pulseAnimation]),
                          builder: (context, child) {
                            return Transform.scale(
                              scale: (1.0 + (_liquidAnimation.value * 0.12)) *
                                  _pulseAnimation.value,
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      AppTheme.primaryGreen,
                                      AppTheme.accentGreen,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryGreen.withValues(
                                          alpha: 0.3 +
                                              (_liquidAnimation.value * 0.4)),
                                      blurRadius:
                                          20 + (_liquidAnimation.value * 20),
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.shield_outlined,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      Text(
                        'Security Scanner',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 26 : 32,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppTheme.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'Detect threats before they reach you',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 14 : 16,
                          color:
                              isDark ? Colors.white70 : AppTheme.textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: screenHeight * 0.06),
                      AnimatedBuilder(
                        animation: Listenable.merge(
                            [_liquidAnimation, _shakeAnimation]),
                        builder: (context, child) {
                          double shakeOffset = 0;
                          if (_shakeAnimationController.isAnimating) {
                            shakeOffset =
                                math.sin(_shakeAnimation.value * math.pi * 3) *
                                    10;
                          }

                          return Transform.translate(
                            offset: Offset(shakeOffset, 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(
                                  sigmaX: 8 + (_liquidAnimation.value * 12),
                                  sigmaY: 8 + (_liquidAnimation.value * 12),
                                ),
                                child: Container(
                                  padding:
                                      EdgeInsets.all(isSmallScreen ? 20 : 24),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [
                                              AppTheme.darkCard.withValues(
                                                  alpha: 0.7 +
                                                      (_liquidAnimation.value *
                                                          0.1)),
                                              AppTheme.darkCard.withValues(
                                                  alpha: 0.6 +
                                                      (_liquidAnimation.value *
                                                          0.1)),
                                            ]
                                          : [
                                              Colors.white.withValues(
                                                  alpha: 0.7 +
                                                      (_liquidAnimation.value *
                                                          0.1)),
                                              Colors.white.withValues(
                                                  alpha: 0.6 +
                                                      (_liquidAnimation.value *
                                                          0.1)),
                                            ],
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: isDark
                                          ? AppTheme.primaryGreen
                                              .withValues(alpha: 0.3)
                                          : Colors.white.withValues(
                                              alpha: 0.8 +
                                                  (_liquidAnimation.value *
                                                      0.1)),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                            alpha: isDark ? 0.3 : 0.05),
                                        blurRadius:
                                            20 + (_liquidAnimation.value * 10),
                                        offset: Offset(0,
                                            10 + (_liquidAnimation.value * 5)),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppTheme.darkCardSecondary
                                              : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.primaryGreen
                                                  .withValues(alpha: 0.1),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: TextField(
                                          controller: _urlController,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: isDark
                                                ? Colors.white
                                                : AppTheme.textPrimary,
                                          ),
                                          decoration: InputDecoration(
                                            hintText:
                                                'Enter URL, IP, or Domain',
                                            hintStyle: TextStyle(
                                              color: isDark
                                                  ? Colors.white54
                                                  : AppTheme.textSecondary
                                                      .withValues(alpha: 0.6),
                                            ),
                                            prefixIcon: Icon(
                                              Icons.link_rounded,
                                              color: AppTheme.primaryGreen,
                                              size: 24,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              borderSide: BorderSide.none,
                                            ),
                                            filled: true,
                                            fillColor: isDark
                                                ? AppTheme.darkCardSecondary
                                                : Colors.white,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 18,
                                            ),
                                          ),
                                          textDirection: TextDirection.ltr,
                                        ),
                                      ),
                                      SizedBox(height: isSmallScreen ? 18 : 20),
                                      MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        onEnter: (_) => setState(
                                            () => _isButtonHovered = true),
                                        onExit: (_) => setState(
                                            () => _isButtonHovered = false),
                                        child: AnimatedBuilder(
                                          animation: _liquidAnimation,
                                          builder: (context, child) {
                                            return AnimatedScale(
                                              scale:
                                                  _isButtonHovered ? 1.03 : 1.0,
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              curve: Curves.easeOut,
                                              child: Container(
                                                height: isSmallScreen ? 54 : 58,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment(
                                                      -1.0 +
                                                          (_liquidAnimation
                                                                  .value *
                                                              0.5),
                                                      -1.0,
                                                    ),
                                                    end: Alignment(
                                                      1.0 -
                                                          (_liquidAnimation
                                                                  .value *
                                                              0.5),
                                                      1.0,
                                                    ),
                                                    colors: [
                                                      AppTheme.primaryGreen,
                                                      AppTheme.accentGreen,
                                                      AppTheme.primaryGreen,
                                                    ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: AppTheme
                                                          .primaryGreen
                                                          .withValues(
                                                              alpha: 0.3 +
                                                                  (_liquidAnimation
                                                                          .value *
                                                                      0.4)),
                                                      blurRadius: 15 +
                                                          (_liquidAnimation
                                                                  .value *
                                                              20),
                                                      offset: Offset(
                                                          0,
                                                          8 +
                                                              (_liquidAnimation
                                                                      .value *
                                                                  4)),
                                                    ),
                                                  ],
                                                ),
                                                child: ElevatedButton(
                                                  onPressed: _isLoading
                                                      ? null
                                                      : _scanUrl,
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    shadowColor:
                                                        Colors.transparent,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              16),
                                                    ),
                                                  ),
                                                  child: _isLoading
                                                      ? const HeartbeatLoader()
                                                      : Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            const Icon(
                                                              Icons.radar,
                                                              color:
                                                                  Colors.white,
                                                              size: 22,
                                                            ),
                                                            const SizedBox(
                                                                width: 10),
                                                            Text(
                                                              'Scan Now',
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isSmallScreen
                                                                        ? 17
                                                                        : 18,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .white,
                                                                letterSpacing:
                                                                    0.5,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: screenHeight * 0.04),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _scanUrl() async {
    if (_urlController.text.trim().isEmpty) {
      _triggerShake();
      _triggerHaptic();
      return;
    }

    _triggerHaptic();
    setState(() {
      _isLoading = true;
    });

    try {
      final url = _urlController.text.trim();
      Map<String, dynamic> combinedData = {};

      print('🔍 [1/3] Checking with VirusTotal...');
      final vtResult = await VirusTotalService.scanUrl(url);
      if (vtResult != null) {
        combinedData['virusTotal'] = VirusTotalService.parseResults(vtResult);
      }

      print('🔍 [2/3] Checking with Google Safe Browsing...');
      final googleResult = await GoogleSafeBrowsingService.checkUrl(url);
      combinedData['googleSafeBrowsing'] = googleResult;

      print('🔍 [3/3] Getting Geolocation Data...');
      final geoResult = await IpGeolocationService.getLocationData(url);
      if (geoResult != null) {
        combinedData['geolocation'] = geoResult;
      }

      print('✅ All scans completed!');
      print('📊 Combined Results: $combinedData');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
      HapticFeedback.mediumImpact();

      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => ResultsPage(
            url: url,
            scanData: combinedData,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = 0.0;
            const end = 1.0;
            const curve = Curves.easeInOutCubic;

            var scaleTween = Tween<double>(begin: 0.8, end: 1.0)
                .chain(CurveTween(curve: curve));
            var fadeTween = Tween<double>(begin: begin, end: end);

            return FadeTransition(
              opacity: animation.drive(fadeTween),
              child: ScaleTransition(
                scale: animation.drive(scaleTween),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      HapticFeedback.heavyImpact();
      _triggerShake();
      print('❌ Error scanning URL: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _fadeAnimationController.dispose();
    _liquidAnimationController.dispose();
    _shakeAnimationController.dispose();
    _pulseAnimationController.dispose();
    _urlController.dispose();
    super.dispose();
  }
}

class HeartbeatLoader extends StatefulWidget {
  const HeartbeatLoader({super.key});

  @override
  State<HeartbeatLoader> createState() => _HeartbeatLoaderState();
}

class _HeartbeatLoaderState extends State<HeartbeatLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 40,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: HeartbeatPainter(_controller.value),
          );
        },
      ),
    );
  }
}

class HeartbeatPainter extends CustomPainter {
  final double animationValue;

  HeartbeatPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final width = size.width;
    final height = size.height;
    final centerY = height / 2;
    final progress = animationValue * width;

    path.moveTo(0, centerY);

    for (double x = 0; x < width; x += 1) {
      final offsetX = (x - progress) % width;
      double y = centerY;

      if (offsetX > width * 0.25 && offsetX < width * 0.3) {
        y = centerY +
            ((offsetX - width * 0.25) / (width * 0.05)) * height * 0.2;
      } else if (offsetX >= width * 0.3 && offsetX < width * 0.34) {
        y = centerY +
            height * 0.2 -
            ((offsetX - width * 0.3) / (width * 0.04)) * height * 0.8;
      } else if (offsetX >= width * 0.34 && offsetX < width * 0.4) {
        y = centerY -
            height * 0.6 +
            ((offsetX - width * 0.34) / (width * 0.06)) * height * 1.1;
      } else if (offsetX >= width * 0.4 && offsetX < width * 0.46) {
        y = centerY +
            height * 0.5 -
            ((offsetX - width * 0.4) / (width * 0.06)) * height * 0.6;
      } else if (offsetX >= width * 0.46 && offsetX < width * 0.52) {
        y = centerY -
            height * 0.1 +
            ((offsetX - width * 0.46) / (width * 0.06)) * height * 0.1;
      }

      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(HeartbeatPainter oldDelegate) {
    return animationValue != oldDelegate.animationValue;
  }
}
