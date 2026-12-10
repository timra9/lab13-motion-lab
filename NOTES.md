# Lab 13 Notes

## Part 1 - Setup and the ten types

**Open docs.flutter.dev/ui/animations and find the decision tree. Write down its first question.**
The tree ("The animation decision tree", by Emily Fortuna, Flutter team) starts with: "Is my animation more like a drawing? Does my animation involve layout movement far beyond standard primitives like rows and columns?" If yes it leads to an animation framework (Rive / Lottie) when a design team draws it, or to `CustomPainter`; if no it goes on to text, "always forwards", single child, and finally to an implicit `AnimatedFoo` widget or a `FooTransition`.

**Look at the table in T2. Which three rows are really uses of a controller (explicit) even though you may never create one yourself?**
- 3 · Pre-canned: `OpenContainer` and `FadeThroughTransition` run controllers that live inside the `animations` package.
- 8 · Shared element: the `Hero` flight is driven by the route's own `AnimationController` (the page transition).
- 10 · Animated list: `AnimatedList` creates a controller for every inserted or removed item.

(Lottie / Rive also have a ticker inside the player, and Physics needs a controller too, but there you create it yourself.)

**Set `timeDilation = 5.0` and open a demo from the list. Which built-in animation that you did not write also became slow?**
The page transition of `MaterialPageRoute`. Measured with a widget test: opening a demo took 31 frames of 16 ms with `timeDilation = 1.0` and 143 frames with `5.0`. The ink ripple on the list tile is slowed too: `timeDilation` slows every ticker in the app.
