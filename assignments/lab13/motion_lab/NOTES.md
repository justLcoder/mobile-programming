# Lab 13 – Motion Lab: Lab Notes

## Part 1 – Setup and the ten types

**The decision tree on docs.flutter.dev/ui/animations: what is its first question?**
"Is my animation more like a drawing?" If yes, it should be made in a design tool and played with a third-party package (Lottie or Rive). If no, the tree goes on to ask whether the animation is the kind that just moves to a new value (implicit) or needs to be controlled (explicit: repeats forever, stops, is driven by a gesture, or several animations are coordinated).

**Which three rows of T2 are really uses of a controller (explicit) even though you may never create one yourself?**
- **3 · Pre-canned**: `OpenContainer`, `PageTransitionSwitcher` and the transitions are built on the route's or the switcher's `AnimationController`. You only pass in the `Animation`s they give you.
- **8 · Shared element**: a `Hero` flight is driven by the `AnimationController` of the `PageRoute` that is being pushed or popped.
- **10 · Animated list**: `AnimatedList` creates an `AnimationController` for every inserted or removed item and hands its animation to your `itemBuilder`.

(Strictly, implicit widgets also own a controller inside their `State`, and `Lottie.asset` creates one when you do not pass one. But for those the controller is an implementation detail, not something you are given.)

**Set timeDilation = 5.0 and open a demo. Which built-in animation that you did not write also became slow?**
The page transition of `MaterialPageRoute`: the new screen slides/zooms in five times slower when it is pushed, and the back transition is slow too. The ink ripple of the `ListTile` tap is also slow. `timeDilation` slows down every `Ticker` in the app, not only ours.

## Part 2 – Implicit and tween animations

**T4 – what does `Curves.easeOutBack` add?**
I put it on the `AnimatedPadding`. The padding goes a little past the new value and then comes back, so the text below "springs" into place instead of just stopping. When the box shrinks it dips slightly below the small padding before settling. It gives a playful, physical feel without writing any physics.

**T5 – remove the `ValueKey(count)` from the Text. What breaks?**
The number still changes, but with no fade or scale. `AnimatedSwitcher` only animates when the new child is a *different* widget, which it decides with `Widget.canUpdate` (same runtime type and same key). Two `Text` widgets without keys look like the same widget with new data, so the switcher just updates it in place. The key tells it "this is a new child", so it keeps the old one to fade out and fades the new one in.

**Tap the FAB twice quickly while the box is growing. Does it jump, restart or turn around?**
It turns around: the box stops growing at whatever size it has reached and shrinks back from there, with no jump. An implicit animation always starts from the value it is *showing right now*, not from the old target. The widget remembers its current value and builds a new tween from that value to the new end.

**Change `begin: 0` to `begin: 0.5` in the tween demo. When is `begin` used, and when is it ignored?**
With `begin: 0.5` the logo moves by itself as soon as the screen opens: it animates from 0.5 to the end value 0. That is the only time `begin` is used: on the first build, when there is no current value yet. After that, tapping the button animates from wherever the logo currently is to the new `end`, and `begin` is ignored, just like `AnimatedContainer`.

**Which curve in T6 makes the logo go past its end point and come back? Is it still a tween between two values?**
`elasticOut`. It returns values above 1.0 (and below 0 when going back), so the logo goes past the end, wobbles and settles. (`bounceOut` bounces but never goes past 1.0: it bounces *against* the end point.) It is still a tween between the same two values: the `Tween` only does `begin + (end - begin) * t`. The curve gives a `t` outside 0 to 1, and the tween just extrapolates past the end.

## Part 3 – Explicit, staggered and physics animations

Extra screen for T9: the staggered list entrance is opened from the list icon in the app bar of **9 · Staggered**, so the home list keeps exactly ten entries.

**Press Repeat, comment out `_controller.dispose()` and go back. What error appears, and which line causes it?**
```
_ExplicitDemoState#6f310(ticker active) was disposed with an active Ticker.
_ExplicitDemoState created a Ticker via its SingleTickerProviderStateMixin, but at the time dispose() was
called on the mixin, that Ticker was still active. The Ticker must be disposed before calling
super.dispose().
Tickers used by AnimationControllers should be disposed by calling dispose() on the
AnimationController itself. Otherwise, the ticker will leak.
```
The assertion is thrown from the mixin's `dispose()`, which my `super.dispose()` calls. But the stack trace under "The stack trace when the Ticker was actually created" points at my line `late final AnimationController _controller = AnimationController(vsync: this, ...)`: that is where the ticker that leaked was made. The actual bug is the missing `_controller.dispose()`. (I reproduced this in a throwaway widget test: repeat, then remove the widget.)

**Change `damping: 12` to `damping: 30`. Describe the difference. Which damping gives no overshoot at all?**
With 12 the card shoots past the centre, wobbles a few times and settles. With 30 it glides back to the centre and stops without passing it. It feels heavy, like moving through honey. Critical damping is 2 × √(180 × 1) = 2 × 13.4 ≈ **26.8**. Any damping of about 26.8 or more gives no overshoot (26.8 is the fastest return without overshoot; above it, like 30, is overdamped and slower). Below 26.8 the spring is underdamped and wobbles.

**Which two parts of the staggered animation run at the same time? Make them strictly sequential.**
In the sample, the **width** (0.25–0.6) and the **border radius** (0.5–0.8) overlap between 0.5 and 0.6. The radius also overlaps the **colour** (0.75–1.0) between 0.75 and 0.8. (Opacity 0–0.25 and width 0.25–0.6 only touch, they do not overlap.) I changed the intervals to opacity `0.0–0.25`, width `0.25–0.5`, radius `0.5–0.75`, colour `0.75–1.0`, so every part starts exactly when the previous one ends.

**Why `AnimatedBuilder` and not `setState` inside an `addListener`? What is rebuilt in each case?**
`setState` in a listener marks the whole `State` dirty, so `build` runs on every frame (about 60 times a second) and rebuilds the entire screen: the `Scaffold`, `AppBar`, buttons and all. `AnimatedBuilder` listens to the animation itself and only re-runs its own `builder`, so just the small subtree that depends on the value (the `Opacity` and `Container`) is rebuilt. Everything else, plus the `child` passed into it, is built once. The physics sample does use `setState` in a listener, so that whole screen rebuilds on every frame of the spring. That is fine for a demo, but it is the more expensive way.

## Part 4 – Hero, Material motion and animated lists

Where the extra screens are: the onboarding (T13) and the `showModal` dialog are the two icons in the app bar of **3 · Pre-canned**. The shopping list (T14) is the cart icon in the app bar of **10 · Animated list**, and its grid/list icon switches between `AnimatedList` and `AnimatedGrid`.

Two fixes to the samples on Flutter 3.47:
- `OpenContainer` wraps the closed widget in a `ColoredBox` (its `closedColor`), and newer Flutter asserts "ListTile background color or ink splashes may be invisible". I wrapped the `ListTile` in a transparent `Material` inside `closedBuilder`.
- T15 says to tap the FAB, then `pump(150 ms)`. With one pump the new row's ticker only *starts* in that frame, so the row has 0 height and `find.text('Item 4')` skips it as offstage. The test does `pump()` and then `pump(150 ms)`, the same pattern as the explicit-demo test.

**T14 – what changed in the code with `AnimatedGrid` (2 columns)?**
Very little. The data code (`_items`, `insertItem`, `removeItem`, the item builders) did not change at all, because `AnimatedGridState` has the same `insertItem` / `removeItem` API as `AnimatedListState`. What changed:
- I needed a `GlobalKey<AnimatedGridState>` next to the `GlobalKey<AnimatedListState>`. The two states have no public common type, so two small helpers (`_insertAt`, `_removeAt`) call whichever is active.
- `AnimatedGrid` needs a `gridDelegate` (`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.4)`).
- Visually, the remove animation is different: in a list, `SizeTransition` shrinks the row's height and the rows below slide up smoothly. In a grid every cell has a fixed size from the delegate, so the cell only fades and its content shrinks inside it, and the following items jump to their new cells when it finishes.

**Give two Heroes on the same screen the same tag. What error appears, and at what moment?**
Nothing happens when the screen is built: the screen with two `Hero(tag: 'x')` shows fine. The error comes when you **navigate** (push or pop a route), because only then does the `HeroController` collect all heroes of the route to start the flight:
```
There are multiple heroes that share the same tag within a subtree.
Within each subtree for which heroes are to be animated (i.e. a PageRoute subtree), each Hero must
have a unique non-null tag.
In this case, multiple heroes had the following tag: x
```
It is thrown from `HeroController._startHeroTransition` in a scheduler callback on the first frame of the transition. (Checked with a throwaway widget test.)

**Why does `removeItem` need a builder for the removed item, when the item is already gone from `_items`?**
The item has to stay on screen for the 300 ms while it fades and shrinks, but the list's `itemBuilder` can no longer build it: it reads `_items[index]`, and that index now holds the *next* item (or is out of range). So `AnimatedList` asks for a separate builder that builds the old item from the value we saved (`removed`) and gets the reverse animation (1 → 0). That is also how the leaving row keeps showing its own name ("Apples · removing…") instead of its neighbour's.

**FadeThroughTransition or SharedAxisTransition: which tells the user that two screens are next to each other in space? Where would you use each?**
`SharedAxisTransition`. Both screens slide along the same axis, so it feels like moving left/right (or forward/back) through a sequence. I use it for the onboarding steps, and it would also fit a stepper, a checkout flow or tabs that are in a fixed order. `FadeThroughTransition` says the opposite: the screens are **not** related in space. The old one fades out, and the new one fades and scales in. That is what I used for the bottom navigation (Inbox ↔ Starred), where the destinations are separate places.

## Part 5 – Custom and designer-made animations

### Asset sources and licences

| File | Source | Licence |
|---|---|---|
| `assets/lottie/heart.json` | Written by hand for this lab (one shape layer: a heart path whose scale pops 70 % → 125 % → 92 % → 106 % → 100 % and whose fill goes from grey to pink). It is not from LottieFiles. | Our own work, no third-party rights. Free to use. |
| `assets/rive/vehicles.riv` | Rive's official Flutter runtime examples: `example/assets/vehicles.riv` in the `rive` package 0.13.20 (github.com/rive-app/rive-flutter). It is the same file as the lab sample's `https://cdn.rive.app/animations/vehicles.riv`, bundled offline. | MIT License, Copyright (c) 2020 Rive (the licence of the rive-flutter repository and package). |

The Rive input: the file has a state machine called `bumpy` with a **trigger** input `bump`. `onInit` creates a `StateMachineController.fromArtboard(artboard, 'bumpy')`, adds it to the artboard and keeps `findInput<bool>('bump')` (an `SMITrigger`). The **Bump the van** button calls `fire()` on it. The controller is disposed in `dispose()`, because `RiveAnimation` only disposes the controllers it created itself.

The like button (T18) is its own widget, `lib/widgets/heart_like_button.dart`, so it could be widget-tested. `DesignerDemo` itself is not widget-tested: `RiveAnimation` needs the native `rive_common_plugin.dll`, and `flutter test` fails with "Failed to load dynamic library".

**Remove `super(repaint: progress)` and run. What stops moving? Why does `shouldRepaint => true` not fix it?**
The wave freezes (and so do the loading dots, which use the same pattern). It is painted once, at the first frame, and never again, even though the controller is still repeating. `repaint:` is the only link between the animation and the painter: it makes the `RenderCustomPaint` listen to the animation and call `markNeedsPaint` on every tick. `shouldRepaint` is only asked when the `CustomPaint` widget is **rebuilt** with a new painter object. Nothing rebuilds `CustomDemo` while the controller runs (there is no `setState` and no `AnimatedBuilder`), so `shouldRepaint` is never called and returning `true` changes nothing.

**Find `fr`, `ip` and `op` in your Lottie JSON. Compute the length and compare with `composition.duration`.**
`"fr": 30, "ip": 0, "op": 60`. The length is (op − ip) / fr = (60 − 0) / 30 = **2.0 s**. `composition.duration` is `0:00:02.000000`, the same. A unit test loads the file with `LottieComposition.fromBytes` and checks it.

**Name one thing a Rive state machine can do that a Lottie file cannot.**
It can react to input at runtime. A state machine has inputs (bool, number, trigger) and pointer listeners, and it decides inside the file which animation to play next and blends between states. For example, the van in `vehicles.riv` switches to its "bump" animation when the trigger fires, then goes back to idle by itself. A Lottie file is just one fixed timeline. The app can only play, reverse, stop or seek it, so any logic has to be written in Flutter.

**When is a CustomPainter a better choice than a Lottie file?**
- **Drawing from data**: a progress ring, a chart, or a wave whose height follows a value. A Lottie timeline is fixed when it is exported, but a painter draws whatever number you give it (`RingPainter(0.75)`).
- **Theme colours**: a painter can use `Theme.of(context).colorScheme` and follow light/dark mode automatically. A Lottie file has its colours baked into the JSON (they can only be overridden with value delegates).
- **File size and dependencies**: `RingPainter` is about 40 lines of Dart and no asset. A Lottie needs a JSON file (often tens of kB) plus the `lottie` package.
- Simple geometric motion, like dots, rings, waves and spinners, is quick to write in code. Lottie is better when the designer's artwork is complex (characters, illustrations) and would take far longer to rebuild by hand.

## Checkpoint questions

**1. Trace one frame of the explicit demo, from the screen refresh to the rotated logo.**
1. **Screen refresh (vsync).** The engine receives the display's vsync signal and calls `SchedulerBinding.handleBeginFrame` (flutter/scheduler/binding.dart).
2. **`Ticker`.** It is created by `SingleTickerProviderStateMixin.createTicker` when the `AnimationController` constructor calls `vsync.createTicker(_tick)`, so it effectively comes from `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`. It registered a transient frame callback, and the scheduler now calls it with the time elapsed since it started.
3. **`AnimationController`**, created in `lib/demos/explicit_demo.dart` (`late final _controller`). Its `_tick` asks its simulation for the value at that elapsed time (linear 0 → 1 over 2 s), clamps it, and calls `notifyListeners()`. It also notifies status listeners if the status changed (my status `Text`).
4. **`CurvedAnimation`** (`_turns`, also created in `explicit_demo.dart`). It is a proxy: its listeners are attached to the controller. Its `value` is `Curves.easeInOut.transform(controller.value)`.
5. **`RotationTransition`**, created in `_ExplicitDemoState.build` (`explicit_demo.dart`). As an `AnimatedWidget` it listens to `_turns`, and on the notification it calls `setState` on its own small state. It is marked dirty, and only it (not the whole screen) is rebuilt in the build phase, with `turns.value × 2π` as the rotation.
6. **Render object.** `RotationTransition` builds a `Transform` widget, which updates its `RenderTransform` (created by `Transform.createRenderObject`, flutter/rendering/proxy_box.dart) with the new matrix. That calls `markNeedsPaint`. In the paint phase the `RenderTransform` pushes a transform layer and paints its child, the `FlutterLogo`'s render box, rotated. The layer tree goes to the engine, which rasterises the frame. (The `AnimatedBuilder` showing "50 %" goes through the same steps, listening to the controller directly.)

**2. Implicit or explicit: name one demo for each and why that choice fits. When would you switch?**
- **Implicit: `ImplicitDemo` (4 · Implicit).** The box only has two states, small/orange and big/teal. All I do is change a flag in `setState` and let `AnimatedContainer` animate to the new values. There is no controller to create or dispose, and an interruption turns around smoothly by itself.
- **Explicit: `ExplicitDemo` (5 · Explicit)** and the physics demo. They need things an implicit widget cannot do: repeat forever, ping-pong, stop in the middle, scrub with a slider, react to the status, or follow a `SpringSimulation` from a drag velocity.
- **Switch from implicit to explicit** when the animation must repeat, be started/stopped/reversed on command, be driven by a gesture or a simulation, be coordinated with other animations (staggered), or when you need its status. **Switch from explicit to implicit** when the controller is only ever used as "animate to this new value". Then the controller, ticker mixin and `dispose` are just boilerplate.

**3. What does a Tween decide and what does a Curve decide? Tween<double>(100, 200) at half the duration?**
The `Tween` decides **which values**: the range from `begin` to `end` and how to interpolate between them (`lerp`). The `Curve` decides **how fast**: it maps linear time t (0 → 1) to progress, so the same tween can move evenly, ease in, overshoot or bounce. At half the duration (t = 0.5):
- `Curves.linear`: 100 + 100 × 0.5 = **150**.
- `Curves.easeIn` (cubic 0.42, 0, 1, 1): progress is about 0.315, so the value is about **131.5**. It is **smaller**, because easeIn starts slowly and does most of its movement in the second half.

**4. What does a Hero need to find its partner, and what does AnimatedList need to stay in step with your data? What goes wrong when it is missing?**
- A **Hero** needs a `tag` that is equal on the old route and the new route, and unique within each route. Without a matching tag on the other route, there is no flight: the widget just disappears and reappears with the normal page transition. With two heroes that share a tag on one route, the push or pop throws "There are multiple heroes that share the same tag within a subtree".
- **AnimatedList** needs every change to `_items` to be followed by `insertItem` / `removeItem` at the **same index**, through its `GlobalKey`. That is because it keeps its own item count. If you change the data without telling it, it shows stale or wrong rows, or throws a `RangeError` when `itemBuilder` reads `_items[index]` past the end. If you call `removeItem` without a builder that uses the saved removed value, the row that is leaving shows its neighbour's data.

**5. Why must every AnimationController be disposed, and why is `vsync` required? Give the bug each rule prevents.**
- **Dispose.** A controller owns a `Ticker`, which is registered with the scheduler. If the State goes away and the controller is not disposed, a running ticker keeps asking for frames and calling listeners on a dead State: CPU and battery use, and a memory leak (the closure keeps the State alive). In debug you get "_ExplicitDemoState was disposed with an active Ticker" (Part 3), and `setState` from a listener would hit "setState() called after dispose()".
- **vsync.** The `TickerProvider` ties the ticker to the widget's life and visibility. `TickerMode` mutes the ticker when the route is offscreen (for example another page is pushed over it, or a tab is hidden). Without it, animations on screens you cannot see would keep running at 60 fps and waste battery. It also lets `timeDilation` and the test binding's fake clock control every animation, which is why `pump(Duration)` works in the tests.
