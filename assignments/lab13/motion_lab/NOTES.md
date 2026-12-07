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
