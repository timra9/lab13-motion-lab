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

## Part 5 - Custom and designer-made animations

**Sources and licences of the bundled files**

| File | Source | Licence |
|---|---|---|
| `assets/lottie/thumbs-up.json` (43,075 bytes) | LottieFiles free animation "Thumbs Up" by pratyush das (`https://lottiefiles.com/14595-thumbs-up`, which redirects to `https://lottiefiles.com/free-animation/thumbs-up-fZvvrpBqTL`). The file was taken from the example assets of the MIT-licensed `xvrh/lottie-flutter` repository: `https://github.com/xvrh/lottie-flutter/blob/master/example/assets/14595-thumbs-up.json` | The LottieFiles page says "Free to use under the Lottie Simple License" (`https://lottiefiles.com/page/license`) |
| `assets/rive/little_machine.riv` (17,522 bytes) | The official Rive example file from `rive-app/rive-flutter`: `https://github.com/rive-app/rive-flutter/blob/master/example/assets/little_machine.riv`. It has the state machine `State Machine 1` with one trigger input, `Trigger 1` | MIT (licence of the `rive-app/rive-flutter` repository) |

Both files were downloaded on 10 December 2026 from the public repositories above. The Rive file comes from Rive's own example repository, not from the Rive Community marketplace; the Lottie file was not compared byte for byte with LottieFiles' own download.

**T16 / T17:** `RingPainter` (grey track plus teal arc from the top with `StrokeCap.round`, animated to 0.75 with `TweenAnimationBuilder` and `Curves.easeOutCubic`, the percentage in the middle; tapping the ring toggles 0.75 and 0.25) and `DotsPainter` (radius of dot i is `8 + 5 * sin((progress + i / 3) * 2π)`, repainting from the same repeating controller as the wave). **T18:** the Lottie like button: the first tap plays the file forward, the second tap plays it back. **Deviation:** the file is a "pop" animation (layer `Thumbsup_AnimOn` runs frames 0 to 80, then `Thumbsup_AnimOff` makes the thumb leave again until frame 184), so playing it all the way leaves an empty screen. The button therefore plays forward only to frame 75 of 180 (the liked state stays on screen) and reverses back to frame 0, with a grey outlined thumb underneath for the not-liked state. **T19:** `RiveAnimation.asset` with `onInit` creating a `StateMachineController` for `State Machine 1`, added to the artboard, and a Flutter button that fires `Trigger 1` with `findSMI<SMITrigger>`. In the browser the machine changes state after the button is pressed (the eyes narrow and the lights come on).

**Remove `super(repaint: progress)` and run. What stops moving? Why does changing `shouldRepaint` to `true` not fix it?**
The wave freezes. Measured with a counter in `paint` for a wave alone on the screen over 10 frames of 100 ms: 11 paint calls with `super(repaint: progress)`, only 1 (the first) without it, and still only 1 without it and with `shouldRepaint` returning `true`. `shouldRepaint` is asked only when the widget is rebuilt with a new painter object; nothing rebuilds this widget (the controller does not call `setState`), so the question is never asked. The `repaint` listenable is what makes the render object repaint on every tick. (In my demo screen the dots painter shares the same paint layer and repaints it every frame, which would hide the effect, so it was measured on the wave alone.)

**Open your Lottie JSON and find `fr`, `ip` and `op`. Compute the length and compare it with `composition.duration`.**
`fr` = 60, `ip` = 0, `op` = 180, so the length is (180 − 0) / 60 = 3.0 s. `composition.duration` is 3000 ms: the same, because the duration is just (`op` − `ip`) frames at `fr` frames per second.

**Name one thing a Rive state machine can do that a Lottie file cannot.**
React to inputs while it runs: it has inputs (bool, number, trigger) and transitions with conditions between animation states, so Flutter can fire `Trigger 1` and the machine decides what plays next (seen in the demo). A Lottie file is one fixed timeline: code can only play, stop, reverse or seek it.

**When is a `CustomPainter` a better choice than a Lottie file?**
When the picture comes from data or from the app: the ring is a few lines driven by a `double` (`progress`), takes its colour from a parameter (theme colours are free, in a Lottie file they are baked in), needs no asset file (the Lottie here is 43 KB, the Rive file 17 KB) and has no licence to track. A Lottie / Rive file is better when a designer draws something complicated (an illustration with many layers) that would be a lot of code to paint by hand.

## Checkpoint questions

**1. Trace one frame of the explicit demo, from the screen refresh to the rotated logo.**
1. `lib/demos/explicit_demo.dart`: `_ExplicitDemoState` (with `SingleTickerProviderStateMixin`) creates the `AnimationController(vsync: this)`; the mixin creates the `Ticker`.
2. The screen refresh (vsync) makes the engine ask for a frame; the `SchedulerBinding` calls the `Ticker` callback with the elapsed time.
3. The `AnimationController` (linear 0 to 1 over 2 s) turns the elapsed time into `value` and notifies its listeners and status listeners.
4. The `CurvedAnimation` `_turns` (created in the same file, `Curves.easeInOut`) reads the controller's value and returns the curved one.
5. `RotationTransition` (Flutter's `transitions.dart`) listens to `_turns`, rebuilds only itself and passes the new turns to its `Transform`.
6. The render object (`RenderTransform`) gets the new rotation matrix, repaints, and the compositor shows the rotated logo. The `AnimatedBuilder`s with the "% text" and the slider listen to the controller and rebuild only their own subtrees.

**2. Implicit or explicit: for each, name one demo and why. When would you switch?**
Implicit: "4 · Implicit" (`AnimatedContainer`, `AnimatedOpacity`, ...): I only change an end value in `setState` and the widget animates from where it is; nothing needs to be played, stopped or synchronised. Explicit: "5 · Explicit" and "9 · Staggered": I need forward / reverse / repeat / stop, a slider to scrub, a status, or several properties on one timeline with intervals. Switch from implicit to explicit when you need to control playback (repeat, stop, reverse, scrub), to chain or overlap several animations, or to drive painting from the value.

**3. What does a Tween decide and what does a Curve decide? Value of `Tween<double>(begin: 100, end: 200)` at half the duration?**
A `Tween` decides which values: from where to where (here 100 to 200, or two colours). A `Curve` decides how fast: it maps the time progress (0 to 1) to the animation progress. At half the duration: with `Curves.linear` the value is **150.0**; with `Curves.easeIn` it is **131.6** (the curve gives 0.316 at 0.5), so it is **smaller**: easeIn starts slowly and has covered less of the distance.

**4. What does a Hero need to find its partner, and what does AnimatedList need to stay in step with your data? What goes wrong when it is missing?**
A Hero needs the same non-null `tag` on both routes, unique within each route's subtree. Without a matching tag there is no flight (the new page just appears); a duplicated tag on one screen throws "There are multiple heroes that share the same tag within a subtree" when a navigation starts. `AnimatedList` needs a `GlobalKey<AnimatedListState>` and the data and the list to be changed together with the same index: `_items.insert(0, ...)` with `insertItem(0)`, `_items.removeAt(i)` with `removeItem(i, builder)`. If they disagree, the list shows the wrong item or throws a range error.

**5. Why must every AnimationController be disposed, and why is `vsync` required?**
A controller owns a `Ticker`. If the `State` is disposed without disposing the controller, the ticker is still active: debug prints `... was disposed with an active Ticker` (seen in Part 3) and in release it leaks, keeps firing frames and calling listeners on a dead `State`. `vsync` ties the ticker to a `TickerProvider` (the State) so that it ticks once per screen refresh and is muted while the screen is not visible, which stops hidden animations from costing battery; without a provider the controller could not be synchronised with the display or silenced.

## Differences from the sheet

- Part 6 (Firebase) is individual work and is not part of this repository.
- No stretch goals and no screen recording.
- The `OpenContainer` tile is wrapped in `Material` (Part 4) and the Lottie like button rests on frame 75 with an outlined thumb (Part 5).
- The home list has twelve rows for the ten types: the second staggered screen (9) and the shopping list (10) are separate rows, each titled with its type number.
