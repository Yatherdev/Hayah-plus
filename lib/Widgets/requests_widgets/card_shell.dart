import 'package:flutter/material.dart';

import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';


class FancyCardShell extends StatefulWidget {
  final Widget header;
  final Widget body;
  const FancyCardShell({super.key, required this.header, required this.body});

  @override
  State<FancyCardShell> createState() => _FancyCardShellState();
}

class _FancyCardShellState extends State<FancyCardShell> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: Dimensions.cardPressAnimDuration,
      scale: _down ? .98 : 1,
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        child: Container(
          margin: EdgeInsets.only(bottom: Dimensions.spaceL),
          decoration: BoxDecoration(
            color: CustomColors.COLOR_WHITE,
            borderRadius: BorderRadius.circular(Dimensions.radiusL),
            boxShadow: [Dimensions.softCardShadow],
            border: Border.all(color: CustomColors.COLOR_DIVIDER, width: Dimensions.cardBorderWidth),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.header,
              Padding(
                padding: EdgeInsets.all(Dimensions.cardPadding),
                child: widget.body,
              ),
            ],
          ),
        ),
      ),
    );
  }
}