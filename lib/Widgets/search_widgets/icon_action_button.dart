import 'package:flutter/material.dart';
import 'package:hayah/Utils/dimensions.dart';

class IconActionButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const IconActionButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<IconActionButton> createState() => _IconActionButtonState();
}

class _IconActionButtonState extends State<IconActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: Dimensions.cardPressAnimDuration,
      scale: _isPressed ? 0.92 : 1.0,
      curve: Curves.easeOut,
      child: Material(
        color: widget.color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(Dimensions.radiusS),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (isDown) {
            setState(() => _isPressed = isDown);
          },
          borderRadius: BorderRadius.circular(Dimensions.radiusS),
          child: Container(
            width: Dimensions.actionButtonWidth,
            height: Dimensions.actionButtonHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusS),
              border: Border.all(
                color: widget.color.withValues(alpha: .4),
                width: Dimensions.actionButtonBorderWidth,
              ),
            ),
            child: Icon(
              widget.icon,
              size: Dimensions.iconS,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}