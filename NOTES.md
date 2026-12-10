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

## Part 2 - Implicit and tween animations

**T4 - `Curves.easeOutBack` on `AnimatedAlign`:** it makes the logo overshoot the target a little (past the right edge position) and then settle back, like a spring; `AnimatedPadding` and `AnimatedDefaultTextStyle` use the same `_big` flag and ease normally.

**T5 - `AnimatedSwitcher` with and without `ValueKey(count)`:** mid-transition (150 ms after a tap) the screen with the key contains both the old `0` and the new `1` and two `FadeTransition`s: the two children cross-fade. After removing the key there is only the `1` and one `FadeTransition`: `AnimatedSwitcher` compares the old and new child by type and key, sees the same type and no key, decides it is the same widget being updated, and the number just changes with no animation.

**Tap the FAB twice quickly while the box is growing. Does it jump, restart or turn around?**
It turns around smoothly. Measured widths: 160.0 at the moment of the second tap, 160.0 right after it, 156.6 100 ms later, 146.1 after 200 ms, ending at 100. An implicit animation always starts from the value that is on screen now, not from the old begin value and not from the end.

**Change `begin: 0` to `begin: 0.5` in the tween demo. When is `begin` used, and when is it ignored?**
Measured with a small probe: the first frame shows 0.500 and then animates to the end value (0.250 after 500 ms, 0.000 settled): `begin` is used only on the first build. After a tap the new animation starts from the current value (0.100 after 100 ms of a 1 s linear run to 1.0), so `begin` is ignored from then on.

**Which curve in T6 makes the logo go past its end point and come back? Is it still a tween between two values?**
`elasticOut`. Yes: the tween still goes from 0 to 1 (begin and end do not change); the curve transforms the time so that its output goes above 1 and returns, and the tween extrapolates past the end.
