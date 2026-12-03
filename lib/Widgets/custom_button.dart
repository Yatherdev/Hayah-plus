import 'package:flutter/material.dart';
import 'package:hayah/Utils/dimensions.dart';
import '../Utils/custom_color.dart';

class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  final VoidCallback onPressed;
  final Widget child;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> with TickerProviderStateMixin {
  late AnimationController _fillController;
  late AnimationController _pulseController;
  late Animation<double> _fillAnimation;
  late Animation<double> _pulseAnimation;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();

    // تعبئة الزر
    _fillController =
        AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOut),
    );

    // نبض خفيف بعد التعبئة
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _pulseAnimation = Tween<double>(begin: 1, end: .97).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.stop(); // بيبدأ بعد التعبئة
  }

  void _startAnimation() {
    if (!_isAnimating) {
      _isAnimating = true;
      _fillController.forward().whenComplete(() {
        _pulseController.stop();
      });
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_fillAnimation, _pulseAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _isAnimating ? _pulseAnimation.value : 1.0,
          child: SizedBox(
            width: double.infinity,
            height: Dimensions.buttonHeight,
            child: GestureDetector(
              onTap: () {
                _startAnimation();
                widget.onPressed();
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      stops: [0, _fillAnimation.value],
                      colors: [
                        CustomColors.COLOR_PRIMARY,
                        CustomColors.COLOR_BLACK.withValues(alpha: 0.2),
                      ],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.srcATop,
                  child: Container(
                    alignment: Alignment.center,
                    color: CustomColors.COLOR_LIGHT_GREY,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}