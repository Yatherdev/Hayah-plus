import 'package:flutter/material.dart';

import 'custom_color.dart';

enum ToastType { success, error, warning, info }

class AnimatedToast {
  static void show(
      BuildContext context, {
        required String message,
        ToastType type = ToastType.info,
        Duration duration = const Duration(seconds: 3),
      }) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    late IconData icon;
    late Color color;

    switch (type) {
      case ToastType.success:
        icon = Icons.check_circle_rounded;
        color = CustomColors.COLOR_SUCCESS;
        break;
      case ToastType.error:
        icon = Icons.cancel_rounded;
        color = CustomColors.COLOR_ERROR;
        break;
      case ToastType.warning:
        icon = Icons.warning_amber_rounded;
        color = CustomColors.COLOR_WARNING;
        break;
      case ToastType.info:
        icon = Icons.info_rounded;
        color = Colors.blue;
        break;
    }

    final overlayEntry = OverlayEntry(
      builder: (context) {
        return _ToastWidget(
          icon: icon,
          color: color,
          message: message,
          duration: duration,
        );
      },
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration + const Duration(milliseconds: 500), () {
      overlayEntry.remove();
    });
  }
}

class _ToastWidget extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String message;
  final Duration duration;

  const _ToastWidget({
    required this.icon,
    required this.color,
    required this.message,
    required this.duration,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));

    _offsetAnimation =
        Tween(begin: const Offset(0, 1.0), end: const Offset(0, 0))
            .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _opacityAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _controller.forward();

    Future.delayed(widget.duration, () {
      _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 80,
      left: 20,
      right: 20,
      child: SlideTransition(
        position: _offsetAnimation,
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Material(
            color: Colors.transparent,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(widget.icon, color: Colors.white, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}