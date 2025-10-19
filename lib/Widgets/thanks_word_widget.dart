import 'package:flutter/material.dart';
import 'dart:math';

import 'package:hayah/Utils/dimentions.dart';

class ThankYouWidget extends StatefulWidget {
  const ThankYouWidget({super.key});

  @override
  _ThankYouWidgetState createState() => _ThankYouWidgetState();
}

class _ThankYouWidgetState extends State<ThankYouWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _textAnimation;
  bool _showWidget = true ;

  final List<String> _messages =  [
    "قرارك هذا يعني العالم لشخص ما.. شكراً من أعماق قلوبنا",
    "شكراً لك.. قرارك اليوم سيصنع فرقاً في حياة إنسان",
    "بموافقتك هذه.. أصبحت شريكاً في إنقاذ حياة. شكراً من القلب",
    "دمك هو هبة الحياة.. شكراً لأنك تمنحها بكل كرم",
    "لقد منحت الأمل بموافقتك.. كلمات الشكر لا تكفي",
    "أنت مميز! شكراً لموافقتك على إنقاذ حياة",
    "شكراً لأنك جعلت من دمك رسالة حياة لإنسان يحتاج إليك",
    "قرار كريم.. شكراً لك على هذه الموافقة",
    "بموافقتك هذه.. ستمنح عائلة كاملة سبباً للابتسام. شكراً جزيلاً"
  ];

  late String _selectedMessage;
  List<String> _words = [];
  int _currentWordIndex = 0;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _selectRandomMessage();
    _initializeAnimation();
    _disappearWidget();
  }

  void _selectRandomMessage() {
    _selectedMessage = _messages[_random.nextInt(_messages.length)];
    _words = _selectedMessage.split(' ');
  }

  void _initializeAnimation() {
    _controller = AnimationController(
      duration: Duration(milliseconds: _words.length * 400),
      vsync: this,
    );

    _textAnimation = IntTween(begin: 0, end: _words.length).animate(_controller);
    _startTextAnimation();
  }

  void _startTextAnimation() {
    _controller.forward();
    _controller.addListener(() {
      setState(() {
        _currentWordIndex = _textAnimation.value;
      });
    });
  }
  void _disappearWidget (){
    Future.delayed(Duration(seconds: 15),() {
      if (mounted) {
        setState(() {
          _showWidget = false;
        });
      }
    });}


  String get _animatedText {
    return _currentWordIndex == 0 ? "" : _words.sublist(0, _currentWordIndex).join(' ');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showWidget){
      return SizedBox(height: 1,);
    }
    return
        Center(child:
        Text(
          _animatedText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: Dimensions.fontSmall,
            fontWeight: FontWeight.w600,
            color: Colors.green[900],
            height: 1.6,
          ),
        ),);

  }
}