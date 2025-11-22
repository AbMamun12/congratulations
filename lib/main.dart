import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HolidayView(
        holidayName: 'Victory Day',
        date: DateTime.now(),
      ),
    );
  }
}



class HolidayView extends StatefulWidget {
  final String holidayName;
  final DateTime date;

  const HolidayView({
    Key? key,
    required this.holidayName,
    required this.date,
  }) : super(key: key);

  @override
  State<HolidayView> createState() => _HolidayViewState();
}

class _HolidayViewState extends State<HolidayView> with TickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;
  final List<Color> _confettiColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_scaleController);

    _scaleController.repeat();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 600;
        final double iconSize = isSmallScreen ? 100 : 150;

        return Stack(
          children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue[100]!,
                    Colors.blue[50]!,
                  ],
                ),
              ),
            ),

            // Confetti Animation
            CustomPaint(
              painter: ConfettiPainter(
                _confettiController,
                colors: _confettiColors,
              ),
              child: Container(),
            ),

            // Main Content
            SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isSmallScreen ? 16.0 : 32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Holiday Icon with Animation
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),


                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.2),
                              spreadRadius: 5,
                              blurRadius: 15,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.celebration,
                          size: iconSize,
                          color: Colors.amber,
                        ),
                      ),
                    ),

                    SizedBox(height: isSmallScreen ? 24 : 40),

                    // Holiday Message Card
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        maxWidth: isSmallScreen ? double.infinity : 600,
                      ),
                      padding: EdgeInsets.all(isSmallScreen ? 24 : 32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            spreadRadius: 0,
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Happy Holiday!',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 28 : 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.holidayName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 20 : 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue[600],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            DateFormat('EEEE, MMMM d, yyyy').format(widget.date),
                            style: TextStyle(
                              fontSize: isSmallScreen ? 16 : 18,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 24),
                          Text(
                            'Enjoy your day off! 🎉',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 18 : 20,
                              color: Colors.grey[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'We look forward to seeing you back at work tomorrow!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Custom Painter for Confetti Animation
class ConfettiPainter extends CustomPainter {
  final Animation<double> _animation;
  final List<Color> colors;
  final List<Confetti> _confetti = [];
  static const int numberOfConfetti = 50;

  ConfettiPainter(this._animation, {required this.colors}) : super(repaint: _animation) {
    final random = math.Random();
    for (int i = 0; i < numberOfConfetti; i++) {
      _confetti.add(
        Confetti(
          color: colors[random.nextInt(colors.length)],
          position: Offset(
            random.nextDouble() * 400,
            random.nextDouble() * -400,
          ),
          speed: 2 + random.nextDouble() * 4,
          angle: random.nextDouble() * 2 * math.pi,
          size: 8 + random.nextDouble() * 8,
          rotation: random.nextDouble() * 2 * math.pi,
        ),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var confetti in _confetti) {
      final progress = _animation.value;
      final offsetY = confetti.position.dy + progress * size.height * confetti.speed;
      final offsetX = confetti.position.dx +
          math.sin(progress * 2 * math.pi + confetti.angle) * 50;

      final position = Offset(
        (offsetX % size.width),
        (offsetY % size.height),
      );

      paint.color = confetti.color;
      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(confetti.rotation + progress * 2 * math.pi);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: confetti.size,
          height: confetti.size,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class Confetti {
  final Color color;
  final Offset position;
  final double speed;
  final double angle;
  final double size;
  final double rotation;

  Confetti({
    required this.color,
    required this.position,
    required this.speed,
    required this.angle,
    required this.size,
    required this.rotation,
  });
}
