import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// T18: a Lottie heart used as a like button. The first tap plays it
/// forward, the second plays it in reverse.
class HeartLikeButton extends StatefulWidget {
  const HeartLikeButton({super.key, this.size = 160});

  final double size;

  @override
  State<HeartLikeButton> createState() => _HeartLikeButtonState();
}

class _HeartLikeButtonState extends State<HeartLikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _liked = !_liked);
    _liked ? _lottie.forward() : _lottie.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: _liked ? 'Unlike' : 'Like',
          child: InkResponse(
            onTap: _toggle,
            radius: widget.size / 2,
            child: Lottie.asset(
              'assets/lottie/heart.json',
              controller: _lottie,
              width: widget.size,
              height: widget.size,
              onLoaded: (composition) {
                // Only the file knows how long it is.
                _lottie.duration = composition.duration;
              },
            ),
          ),
        ),
        Text(_liked ? 'Liked' : 'Tap the heart'),
      ],
    );
  }
}
