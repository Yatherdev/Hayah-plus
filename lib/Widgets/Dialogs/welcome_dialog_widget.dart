import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io';

import 'package:lottie/lottie.dart';

class ThanksDialog extends StatelessWidget {
  const ThanksDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 80,width: 80,child: Lottie.asset(
              'assets/animations/check_success.json',
              fit: BoxFit.contain,
            ),),
            const SizedBox(height: 8),
            const Text(
              'شكراً لإختيارك أن تكون من عائلتنا المميزه..',
              textDirection:TextDirection.rtl ,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green
              ),
            ),
             Text(
              ' بقلوب ممتنه ونبضات فرح ، نرحب بك فى منصه حياه +',
              textDirection:TextDirection.rtl ,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).scale(delay: 100.ms, curve: Curves.easeOut),
    );
  }
}