import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  static const _pages = <Widget>[
    Inbox(key: ValueKey('inbox')),
    Starred(key: ValueKey('starred')),
    Onboarding(key: ValueKey('onboarding')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _pages[_tab],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.tour), label: 'Onboarding'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var i = 1; i <= 5; i++)
        OpenContainer(
          closedBuilder: (context, open) => Material(
            type: MaterialType.transparency,
            child: ListTile(title: Text('Message $i'), onTap: open),
          ),
          openBuilder: (context, close) => Scaffold(
            appBar: AppBar(title: Text('Message $i')),
            body: const Center(child: Text('The tile grew into this page.')),
          ),
        ),
    ],
  );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  static const _steps = [
    ('Welcome', 'Motion Lab shows ten kinds of animation.'),
    ('Move', 'Tweens, springs and controllers move values over time.'),
    ('Play', 'Pick a demo from the list and try it.'),
  ];

  int _step = 0;
  bool _back = false;

  void _go(int step) => setState(() {
    _back = step < _step;
    _step = step;
  });

  @override
  Widget build(BuildContext context) {
    final (title, text) = _steps[_step];
    return Column(
      children: [
        Expanded(
          child: PageTransitionSwitcher(
            reverse: _back,
            transitionBuilder: (child, primary, secondary) =>
                SharedAxisTransition(
                  animation: primary,
                  secondaryAnimation: secondary,
                  transitionType: SharedAxisTransitionType.horizontal,
                  child: child,
                ),
            child: Center(
              key: ValueKey(_step),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Step ${_step + 1} of ${_steps.length}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(text, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            OutlinedButton(
              onPressed: _step == 0 ? null : () => _go(_step - 1),
              child: const Text('Back'),
            ),
            FilledButton(
              onPressed: _step == _steps.length - 1
                  ? null
                  : () => _go(_step + 1),
              child: const Text('Next'),
            ),
          ],
        ),
        TextButton(
          onPressed: () => showModal<void>(
            context: context,
            configuration: const FadeScaleTransitionConfiguration(),
            builder: (context) => AlertDialog(
              title: const Text('Fade and scale'),
              content: const Text(
                'A dialog with the Material fade-scale motion.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          child: const Text('Show dialog'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
