import 'package:flutter/material.dart';

import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();
  double _ring = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Custom animation')),
    body: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: WavePainter(
              _controller,
              Colors.teal.withValues(alpha: 0.3),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () =>
                    setState(() => _ring = _ring == 0.75 ? 0.25 : 0.75),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _ring),
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => SizedBox(
                    width: 150,
                    height: 150,
                    child: CustomPaint(
                      painter: RingPainter(value),
                      child: Center(
                        child: Text(
                          '${(value * 100).round()} %',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text('Tap the ring'),
              const SizedBox(height: 32),
              SizedBox(
                width: 120,
                height: 40,
                child: CustomPaint(
                  painter: DotsPainter(_controller, Colors.teal),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
