import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _spring = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _fall = AnimationController(vsync: this);
  late final AnimationController _bounce = AnimationController.unbounded(
    vsync: this,
  );
  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(
    Alignment.center,
  );

  @override
  void initState() {
    super.initState();
    _spring.addListener(
      () => setState(() => _dragAlignment = _animation.value),
    );
    _fall.addStatusListener((status) {
      if (status == AnimationStatus.completed) _hop();
    });
  }

  @override
  void dispose() {
    _spring.dispose();
    _fall.dispose();
    _bounce.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _animation = _spring.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _spring.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _drop() {
    _bounce.stop();
    _bounce.value = 0;
    _fall.value = 0;
    _fall.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  void _hop() {
    const spring = SpringDescription(mass: 1, stiffness: 120, damping: 6);
    _bounce.animateWith(SpringSimulation(spring, 0, 0, 3.0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring and gravity')),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _spring.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: Listenable.merge([_fall, _bounce]),
              builder: (context, _) {
                final lifted = math.max(0.0, _bounce.value);
                return Align(
                  alignment: Alignment(-0.8, -1 + 2 * _fall.value - 2 * lifted),
                  child: const CircleAvatar(
                    key: ValueKey('ball'),
                    radius: 16,
                    backgroundColor: Colors.orange,
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _drop,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}
