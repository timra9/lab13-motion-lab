import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  static const _likedFrame = 75;
  static const _totalFrames = 180;

  bool _liked = false;
  SMITrigger? _trigger;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.animateTo(_likedFrame / _totalFrames);
    } else {
      _lottie.animateBack(0);
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      'State Machine 1',
    );
    if (controller == null) return;
    artboard.addController(controller);
    _trigger = controller.findSMI<SMITrigger>('Trigger 1');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: a like button exported as JSON'),
          GestureDetector(
            onTap: _toggleLike,
            child: SizedBox(
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedOpacity(
                    opacity: _liked ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.thumb_up_alt_outlined,
                      size: 72,
                      color: Colors.grey,
                    ),
                  ),
                  Lottie.asset(
                    'assets/lottie/thumbs-up.json',
                    controller: _lottie,
                    height: 200,
                    onLoaded: (composition) =>
                        _lottie.duration = composition.duration,
                  ),
                ],
              ),
            ),
          ),
          Center(child: Text(_liked ? 'Liked' : 'Tap to like')),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/little_machine.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: () => _trigger?.fire(),
              child: const Text('Fire the trigger'),
            ),
          ),
        ],
      ),
    );
  }
}
