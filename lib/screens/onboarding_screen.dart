import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/dash_settings_provider.dart';
import '../providers/obd_provider.dart';
import '../utils/app_localizations.dart';
import '../widget/vehicle_selection_panel.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _showCinematic = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      setState(() => _showCinematic = false);
    });
  }

  void _nextPage() {
    if (_currentPage == 2) {
      _finishOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    if (!mounted) return;
    final settings = context.read<DashSettingsProvider>();
    settings.setTutorialActive(
      true,
    ); // Start the dashboard part of the tutorial
    settings.setTutorialStep(0);
    widget.onFinish();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_showCinematic) {
      return const _BootCinematic();
    }

    final loc = AppLocalizations.of(context);
    final themeColor = const Color(0xFF00E5FF);
    final settings = context.watch<DashSettingsProvider>();
    final obdProvider = context.read<ObdProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF050608),
      body: Stack(
        children: [
          Positioned.fill(child: _PremiumBackground(color: themeColor)),

          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (idx) => setState(() => _currentPage = idx),
            children: [
              _buildVehicleSelectionPage(loc, themeColor, settings),
              _buildModeSelectionPage(loc, themeColor, settings, obdProvider),
              _buildLanguagePage(loc, themeColor, settings),
            ],
          ),

          Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => _buildDot(i, themeColor)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: _currentPage == index ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? color : Colors.white24,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildModeSelectionPage(
    AppLocalizations loc,
    Color themeColor,
    DashSettingsProvider settings,
    ObdProvider obdProvider,
  ) {
    final isSpanish = loc.language == Language.spanish;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.settings_input_component_rounded,
                color: themeColor,
                size: 36,
              ),
              const SizedBox(height: 12),
              Text(
                isSpanish ? 'ELIGE TU MODO' : 'CHOOSE YOUR MODE',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              _SelectionCard(
                label: 'OBD2',
                icon: Icons.bluetooth_connected_rounded,
                isSelected: !settings.isNoObdMode,
                onTap: () {
                  settings.toggleNoObdMode(false);
                  obdProvider.stopGpsMode();
                },
              ),
              const SizedBox(height: 10),
              _SelectionCard(
                label: 'GPS',
                icon: Icons.location_on_rounded,
                isSelected: settings.isNoObdMode,
                onTap: () {
                  settings.toggleNoObdMode(true);
                  obdProvider.toggleGpsMode();
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _nextPage,
                child: Text(isSpanish ? 'CONTINUAR' : 'CONTINUE'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleSelectionPage(
    AppLocalizations loc,
    Color themeColor,
    DashSettingsProvider settings,
  ) {
    final isSpanish = loc.language == Language.spanish;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        child: Column(
          children: [
            Text(
              isSpanish ? 'ELIGE TU VEHÍCULO' : 'CHOOSE YOUR VEHICLE',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isSpanish
                  ? 'Incluidos en la app. Puedes cambiarlo después en Garaje.'
                  : 'Included in the app. You can change it later in Garage.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: VehicleSelectionPanel(
                selected: settings.selectedVehicle,
                catalog: settings.availableVehicles,
                onSelect: settings.selectVehicle,
                colorHex: settings.vehicleColorHex,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _nextPage,
              child: Text(isSpanish ? 'CONTINUAR' : 'CONTINUE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguagePage(
    AppLocalizations loc,
    Color themeColor,
    DashSettingsProvider settings,
  ) {
    final isSpanish = loc.language == Language.spanish;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language_rounded, color: themeColor, size: 36),
              const SizedBox(height: 12),
              Text(
                isSpanish ? 'SELECCIONA TU IDIOMA' : 'SELECT YOUR LANGUAGE',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              _LangOption(
                label: 'ESPAÑOL',
                isSelected: settings.language == Language.spanish,
                onTap: () => settings.setLanguage(Language.spanish),
              ),
              const SizedBox(height: 10),
              _LangOption(
                label: 'ENGLISH',
                isSelected: settings.language == Language.english,
                onTap: () => settings.setLanguage(Language.english),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _nextPage,
                child: Text(isSpanish ? 'COMENZAR' : 'START'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BootCinematic extends StatefulWidget {
  const _BootCinematic();

  @override
  State<_BootCinematic> createState() => _BootCinematicState();
}

class _BootCinematicState extends State<_BootCinematic>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _needle;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _jitter;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _needle = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutExpo)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 45,
      ),
    ]).animate(_controller);
    _jitter = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.025), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.025, end: -0.02), weight: 50),
      TweenSequenceItem(tween: Tween(begin: -0.02, end: 0.0), weight: 25),
    ]).animate(_controller);

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.35, curve: Curves.easeIn),
    );

    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.05, 0.55, curve: Curves.easeOutBack),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030508),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 350,
                  height: 250,
                  child: CustomPaint(
                    painter: _BootGaugePainter(
                      progress: (_needle.value + _jitter.value).clamp(0.0, 1.0),
                    ),
                  ),
                ),
                Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/icons/dashcore_v2.png', width: 130),
                        const SizedBox(height: 20),
                        const Text(
                          'DASHCORE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BootGaugePainter extends CustomPainter {
  final double progress;
  const _BootGaugePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.82);
    final radius = size.width * 0.40;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = Colors.white.withOpacity(0.08);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF00E5FF).withOpacity(0.72)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    final active = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF00E5FF);

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, math.pi * 1.15, math.pi * 0.70, false, base);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        math.pi * 1.15,
        math.pi * 0.70 * progress,
        false,
        glow,
      );
      canvas.drawArc(
        rect,
        math.pi * 1.15,
        math.pi * 0.70 * progress,
        false,
        active,
      );
    }

    final angle = math.pi * 1.15 + (math.pi * 0.70 * progress);
    final tip =
        center + Offset(math.cos(angle), math.sin(angle)) * (radius - 10);
    final needle = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, tip, needle);
    canvas.drawCircle(center, 5, Paint()..color = const Color(0xFF00E5FF));
  }

  @override
  bool shouldRepaint(covariant _BootGaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PremiumBackground extends StatefulWidget {
  final Color color;
  const _PremiumBackground({required this.color});
  @override
  State<_PremiumBackground> createState() => _PremiumBackgroundState();
}

class _PremiumBackgroundState extends State<_PremiumBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(_controller.value * 0.5, _controller.value * 0.2),
            radius: 2.0,
            colors: [widget.color.withOpacity(0.08), Colors.transparent],
          ),
        ),
      ),
    );
  }
}

class _SelectionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  const _SelectionCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const themeColor = Color(0xFF00E5FF);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? themeColor.withOpacity(0.1)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? themeColor : Colors.white10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? themeColor : Colors.white24,
              size: 30,
            ),
            const SizedBox(width: 20),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangOption extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _LangOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF00E5FF);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 250,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withOpacity(0.1)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? activeColor : Colors.white10),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
