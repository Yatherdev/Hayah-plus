import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../Utils/dimensions.dart';

class EmptyRequestsView extends StatelessWidget {
  const EmptyRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: Dimensions.containerM,
            height: Dimensions.containerM,
            child: Lottie.asset(
              'assets/animations/no_requests_found.json',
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