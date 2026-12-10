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

## Part 3 - Explicit, staggered and physics animations

T8: the explicit demo has a `Slider` bound to `_controller.value` (dragging 150 px set it to 70 %), a "Repeat reverse" button (`repeat(reverse: true)`) and a status text from `addStatusListener`. T9: five tiles slide in one after another (at 300 ms the tiles were at x = -272, -481, then off screen; settled at 72). T10: the physics demo has a Drop button: a bounded controller runs `GravitySimulation(2.0, 0, 1, 0)` (the ball reaches the bottom after 1 s), its `completed` status starts a `SpringSimulation` on a second, unbounded controller that lifts the ball back up and settles it. The State uses `TickerProviderStateMixin` because it owns three controllers (card spring, fall, bounce). Measured: the ball falls from y = 72 to 584, hops up to 490, lands again and settles at 584.

**Press Repeat, comment out `_controller.dispose()` and go back. What error appears, and which line of yours causes it?**
In the widget test (Repeat, then remove the screen):
`_ExplicitDemoState#932ea(ticker active) was disposed with an active Ticker. _ExplicitDemoState created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was called on the mixin, that Ticker was still active.` It is caused by the missing `_controller.dispose()` in `dispose()`: the controller owns the ticker, and the ticker was still running when the State was thrown away (in release it would leak and keep ticking).

**Change `damping: 12` to `damping: 30`. Describe the difference. Which damping gives no overshoot at all?**
Simulating the spring (stiffness 180, mass 1, from 0 to 1 with a release velocity): with damping 12 the value peaks at 1.208 (overshoots 21 % past the end and comes back, "wobbly"); with damping 30 it peaks at exactly 1.000 and just glides in (slightly faster to settle: about 1.15 s against 1.52 s). Critical damping is 2 × √(180 × 1) = 26.83, so any damping of 26.83 or more gives no overshoot (above that it is overdamped and slower to arrive).

**Which two parts of the staggered animation run at the same time? Change the intervals so every part runs strictly after the previous one.**
The width (`Interval(0.25, 0.6)`) and the border radius (`Interval(0.5, 0.8)`) overlap between 0.5 and 0.6. Strictly in sequence: opacity `Interval(0.0, 0.25)`, width `Interval(0.25, 0.5)`, radius `Interval(0.5, 0.75)`, color `Interval(0.75, 1.0)`.

**Why does the sample use `AnimatedBuilder` and not `setState` inside an `addListener`?**
With `AnimatedBuilder` only its `builder` runs on each frame, so only that subtree is rebuilt (here the `Opacity` + `Container`). With `setState` in a listener the whole `State.build` runs on every frame: the `Scaffold`, the app bar and the button as well. (The physics demo does use `setState` in a listener, because the whole alignment of the card depends on it; the falling ball uses `AnimatedBuilder` so that it does not rebuild the card each frame.)

## Part 4 - Hero, Material motion and animated lists

T12: each grid box has a label; both Hero children are wrapped in `ClipRRect` with the same radius (16), and a second Hero `title-$i` carries the label inside a transparent `Material`, so the text keeps its style during the flight. T13: the pre-canned demo has a third tab with a three-step onboarding (`SharedAxisTransition`, horizontal; Back plays it in reverse) and a button that opens a dialog with `showModal` and `FadeScaleTransitionConfiguration`. T14: the shopping list: a new item slides in from the right (`SlideTransition`, `Offset(1, 0)` to zero), a removed row fades and shrinks while still showing its own name with "removing…", Clear all removes a row every 80 ms (measured: the counter shows 2, 1, 0 items at 1, 81 and 161 ms), the count is below the list and an empty list shows "Your shopping list is empty".

**Deviation from the sheet:** the sample `OpenContainer` with a bare `ListTile` printed 5 debug errors at startup ("ListTile background color or ink splashes may be invisible: the ListTile is wrapped in a ColoredBox"), because `OpenContainer` puts a `ColoredBox` between the tile and the nearest `Material`. The tile is now wrapped in `Material(type: MaterialType.transparency)`, as the message suggests; after that the whole demo runs with 0 errors.

**T14 point 5 - the same screen with `AnimatedGrid` in two columns: what changed in the code?**
The data and the add / remove logic stay the same. Changes: `AnimatedList` becomes `AnimatedGrid` with its own `GlobalKey<AnimatedGridState>`, and it needs a required `gridDelegate` (`SliverGridDelegateWithFixedCrossAxisCount`, 2 columns); `itemBuilder`, `insertItem` and `removeItem` have the same signatures. The behaviour differs, though: in the list the next row slides up smoothly while the removed one shrinks (Rice at y 307, then 267 after 175 ms, then 227), because `SizeTransition` frees space. In the grid every cell has a fixed size from the delegate, so `SizeTransition` frees nothing: Rice stayed at y 397 during the whole removal and then jumped to its new cell (420, 147) at the end. For a grid a scale or fade is the better exit animation.

**Give two Heroes on the same screen the same tag. What error appears, and at what moment?**
`There are multiple heroes that share the same tag within a subtree. Within each subtree for which heroes are to be animated (i.e. a PageRoute subtree), each Hero must have a unique non-null tag.` It does not appear when the screen is built (checked: no error after the first frame), only when a navigation starts and Flutter looks for heroes to fly.

**Why does `removeItem` need a builder for the removed item, when the item is already gone from `_items`?**
The list has to keep showing something while the row animates out, and `_items` no longer has the data. The builder draws that last frame sequence (here with the name and "removing…") from the removed object, which is why the code keeps the removed item in a local variable.

**`FadeThroughTransition` or `SharedAxisTransition`: which tells the user that two screens are next to each other in space? Where would you use each?**
`SharedAxisTransition`: it slides along an axis, which says "this is the next / previous step". I use it for the onboarding steps (and would for drill-down settings). `FadeThroughTransition` is for screens that are not related to each other in space, such as switching between the Inbox and Starred bottom-navigation tabs.
