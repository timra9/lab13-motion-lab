import 'package:flutter/material.dart';

class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});

  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}

class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: AnimatedContainer(
              key: const ValueKey('box'),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              width: _big ? 220 : 100,
              height: _big ? 220 : 100,
              decoration: BoxDecoration(
                color: _big ? Colors.teal : Colors.orange,
                borderRadius: BorderRadius.circular(_big ? 48 : 8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: const Text('Hello, motion!'),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            height: 90,
            decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
            child: AnimatedAlign(
              alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              child: AnimatedPadding(
                padding: EdgeInsets.all(_big ? 4 : 24),
                duration: const Duration(milliseconds: 600),
                child: const FlutterLogo(size: 40),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 600),
              style: TextStyle(
                fontSize: _big ? 32 : 16,
                color: _big ? Colors.teal : Colors.grey,
                fontWeight: _big ? FontWeight.bold : FontWeight.normal,
              ),
              child: const Text('Animated text style'),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: Text(
                  '$_count',
                  key: ValueKey(_count),
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              ),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                tooltip: 'Increment',
                onPressed: () => setState(() => _count++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _big = !_big),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
