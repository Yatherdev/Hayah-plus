import 'package:flutter/material.dart';
import '../../Utils/dimensions.dart';

class FadeSlide extends StatefulWidget {
  final Widget child;
  final Duration? duration;
  final Offset? beginOffset;
  const FadeSlide({super.key, required this.child, this.duration, this.beginOffset});

  @override
  State<FadeSlide> createState() => _FadeSlideState();
}

class _FadeSlideState extends State<FadeSlide> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration ?? Dimensions.fadeSlideDuration)..forward();
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    _opacity = curve;
    _offset  = Tween<Offset>(begin: widget.beginOffset ?? Offset(0, Dimensions.listItemOffsetY), end: Offset.zero).animate(curve);
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: SlideTransition(position: _offset, child: widget.child));
  }
}