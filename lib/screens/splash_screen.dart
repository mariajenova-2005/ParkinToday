import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import 'auth_screen.dart';
import 'main_shell.dart';

// ── Palette (ported exactly from the RN splash) ──
const Color _kCyan = Color(0xFF00B4D8);
const Color _kSlate = Color(0xFF222A30);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Phase 1: pin drop + fingerprint lines drawing themselves
  late final AnimationController _pinCtrl;
  late final Animation<double> _pinTranslateY;

  late final AnimationController _p1Ctrl, _p2Ctrl, _p3Ctrl;
  late final Animation<double> _p1Progress, _p2Progress, _p3Progress;

  // Phase 2: logo settles + brand text reveals + loading dots pulse
  late final AnimationController _logoCtrl;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoTranslateY;

  late final AnimationController _textCtrl;
  late final Animation<double> _textOpacity;
  late final Animation<double> _textTranslateY;

  late final AnimationController _dotCtrl;
  late final Animation<double> _dotOpacity;
  late final Animation<double> _dotScale;

  // Phase 3: exit zoom + fade
  late final AnimationController _exitCtrl;
  late final Animation<double> _exitScale;
  late final Animation<double> _exitOpacity;

  @override
  void initState() {
    super.initState();

    // Pin drop — bouncy spring-like settle
    _pinCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _pinTranslateY = Tween<double>(begin: -400, end: 0).animate(CurvedAnimation(parent: _pinCtrl, curve: Curves.elasticOut));

    // Fingerprint lines self-draw, staggered
    _p1Ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _p2Ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _p3Ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _p1Progress = CurvedAnimation(parent: _p1Ctrl, curve: Curves.easeOutQuad);
    _p2Progress = CurvedAnimation(parent: _p2Ctrl, curve: Curves.easeOutQuad);
    _p3Progress = CurvedAnimation(parent: _p3Ctrl, curve: Curves.easeOutQuad);

    // Logo settles slightly smaller and shifts up to make room for the brand text
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _logoScale = Tween<double>(begin: 1.0, end: 0.85).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeInOut));
    _logoTranslateY = Tween<double>(begin: 0.0, end: -25.0).animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeInOut));

    // Brand text reveal
    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _textOpacity = CurvedAnimation(parent: _textCtrl, curve: Curves.easeInOut);
    _textTranslateY = Tween<double>(begin: 40.0, end: 0.0).animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutQuad));

    // Loading dots pulse once
    _dotCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _dotOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _dotCtrl, curve: const Interval(0.0, 250 / 650)));
    _dotScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 250),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 200),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 200),
    ]).animate(_dotCtrl);

    // Exit — zoom forward + fade
    _exitCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _exitScale = Tween<double>(begin: 1.0, end: 1.1).animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeOutCubic));
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeOutCubic));

    _runSequence();
  }

  Future<void> _runSequence() async {
    // Phase 1: The Build-Up (0.0s – 1.2s)
    _pinCtrl.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _p1Ctrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) _p2Ctrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _p3Ctrl.forward();
    });

    // Phase 2: The Text Reveal (1.2s – 2.0s)
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      _logoCtrl.forward();
      _textCtrl.forward();
      _dotCtrl.forward();
    });

    // Phase 3: Transition to App (2.0s – 2.5s)
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    final appState = context.read<AppState>();
    final locationFuture = appState.determinePosition();

    await _exitCtrl.forward().orCancel;
    if (!mounted) return;

    await locationFuture;
    if (!appState.isInitialized) {
      await Future.doWhile(() => Future.delayed(const Duration(milliseconds: 100)).then((_) => !appState.isInitialized));
    }
    if (!mounted) return;

    final target = appState.isLoggedIn ? const MainShell() : const AuthScreen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => target,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _p3Ctrl.dispose();
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _dotCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  Widget _dash(double width) => Container(
        width: width,
        height: 3,
        decoration: BoxDecoration(color: _kCyan, borderRadius: BorderRadius.circular(1.5)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSlate,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _pinCtrl, _p1Ctrl, _p2Ctrl, _p3Ctrl, _logoCtrl, _textCtrl, _dotCtrl, _exitCtrl,
        ]),
        builder: (context, _) {
          return Opacity(
            opacity: _exitOpacity.value,
            child: Transform.scale(
              scale: _exitScale.value,
              child: Center(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // ── Logo cluster (fingerprint + pin + dots) ──
                      Transform.translate(
                        offset: Offset(0, _logoTranslateY.value),
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(color: _kCyan.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: const Size(150, 150),
                                  painter: _FingerprintPainter(p1: _p1Progress.value, p2: _p2Progress.value, p3: _p3Progress.value, color: _kCyan),
                                ),
                                Positioned(
                                  left: 88,
                                  top: 82,
                                  child: Transform.rotate(
                                    angle: 0,
                                    child: Transform.translate(
                                      offset: Offset(0, _pinTranslateY.value),
                                      child: CustomPaint(size: const Size(28, 28), painter: _PinPainter(fill: _kCyan, hole: _kSlate)),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 114,
                                  top: 85,
                                  child: Opacity(
                                    opacity: _dotOpacity.value,
                                    child: Transform.scale(scale: _dotScale.value, child: _dash(8)),
                                  ),
                                ),
                                Positioned(
                                  left: 115,
                                  top: 92,
                                  child: Opacity(
                                    opacity: _dotOpacity.value,
                                    child: Transform.scale(scale: _dotScale.value, child: _dash(6)),
                                  ),
                                ),
                                Positioned(
                                  left: 124,
                                  top: 92,
                                  child: Opacity(
                                    opacity: _dotOpacity.value,
                                    child: Transform.scale(scale: _dotScale.value, child: _dash(6)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // ── Brand text reveal, positioned just below the logo ──
                      Positioned(
                        top: 155,
                        left: -50,
                        width: 250,
                        height: 50,
                        child: ClipRect(
                          child: Center(
                            child: Opacity(
                              opacity: _textOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, _textTranslateY.value),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'ParkIn',
                                        style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5),
                                      ),
                                      TextSpan(
                                        text: 'Today',
                                        style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w900, color: _kCyan, letterSpacing: -0.5),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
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
    );
  }
}

/// Draws the fingerprint-style "P" mark stroke-by-stroke, ported from the
/// RN splash's inline SVG paths (200x200 viewBox, rendered at 150x150).
class _FingerprintPainter extends CustomPainter {
  final double p1, p2, p3;
  final Color color;
  const _FingerprintPainter({required this.p1, required this.p2, required this.p3, required this.color});

  static Path _path1() => Path()
    ..moveTo(90, 145)
    ..lineTo(90, 75)
    ..arcToPoint(const Offset(105, 90), radius: const Radius.circular(15), largeArc: true, clockwise: true)
    ..lineTo(90, 90);

  static Path _path2() => Path()
    ..moveTo(75, 135)
    ..lineTo(75, 75)
    ..arcToPoint(const Offset(115, 102), radius: const Radius.circular(30), largeArc: true, clockwise: true);

  static Path _path3() => Path()
    ..moveTo(105, 160)
    ..arcToPoint(const Offset(60, 115), radius: const Radius.circular(45), largeArc: false, clockwise: true)
    ..lineTo(60, 75)
    ..arcToPoint(const Offset(125, 110), radius: const Radius.circular(45), largeArc: true, clockwise: true);

  Path _partial(Path full, double progress) {
    final result = Path();
    if (progress <= 0) return result;
    final metrics = full.computeMetrics().toList();
    double total = 0;
    for (final m in metrics) {
      total += m.length;
    }
    double target = total * progress.clamp(0.0, 1.0);
    for (final m in metrics) {
      if (target <= 0) break;
      final take = target > m.length ? m.length : target;
      result.addPath(m.extractPath(0, take), Offset.zero);
      target -= take;
    }
    return result;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    canvas.drawPath(_partial(_path1(), p1), paint);
    canvas.drawPath(_partial(_path2(), p2), paint);
    canvas.drawPath(_partial(_path3(), p3), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FingerprintPainter oldDelegate) =>
      oldDelegate.p1 != p1 || oldDelegate.p2 != p2 || oldDelegate.p3 != p3 || oldDelegate.color != color;
}

/// Map-pin teardrop shape with a "hole" matching the background, ported
/// exactly from the RN splash's inline SVG path (24x24 viewBox).
class _PinPainter extends CustomPainter {
  final Color fill;
  final Color hole;
  const _PinPainter({required this.fill, required this.hole});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    final path = Path()
      ..moveTo(12, 2)
      ..cubicTo(8.13, 2, 5, 5.13, 5, 9)
      ..cubicTo(5, 14.25, 12, 22, 12, 22)
      ..cubicTo(12, 22, 19, 14.25, 19, 9)
      ..cubicTo(19, 5.13, 15.87, 2, 12, 2)
      ..close();

    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawCircle(const Offset(12, 9), 3.5, Paint()..color = hole);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PinPainter oldDelegate) => oldDelegate.fill != fill || oldDelegate.hole != hole;
}
