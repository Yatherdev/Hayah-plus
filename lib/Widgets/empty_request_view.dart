import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../Utils/dimentions.dart';

class EmptyRequestsView extends StatelessWidget {
  const EmptyRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: Dimensions.containerM,
            height: Dimensions.containerM,
            child: Lottie.asset(
              'Assets/animations/noRequestsFound.json',
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجــد طلبــات ',
            style: TextStyle(fontSize: 18, color: Colors.red[600]),
          ),
        ],
      ),
    );
  }
}