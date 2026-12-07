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
