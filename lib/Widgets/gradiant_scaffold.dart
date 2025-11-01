import 'package:flutter/material.dart';

import '../Utils/custom_color.dart';

class GradientScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Color> gradientColors;
  final AppBar? appBar;
  final Widget? floatingActionButton;

  const GradientScaffold({
    super.key,
    required this.body,
    this.title,
    this.gradientColors = const [
      Color(0xFFFFEBEE),
      Color(0xFFFFCDD2),
      Color(0xFFC44444),
      Color(0xFFCC2110),



    ],
    this.appBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          appBar ??
          (title != null
              ? AppBar(
                title: Text(title!),
                backgroundColor: Colors.transparent,
                elevation: 0,
              )
              : null),
      extendBodyBehindAppBar: true,
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            stops: [0.0, 0.3, 0.7, 1.0],
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: body,
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}
