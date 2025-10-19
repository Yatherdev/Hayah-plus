import 'package:flutter/material.dart';
import 'dart:math';

import 'package:hayah/Utils/dimentions.dart';

class RejectionWordWidget extends StatefulWidget {
  const RejectionWordWidget({super.key});

  @override
  _RejectionWordWidgetState createState() => _RejectionWordWidgetState();
}

class _RejectionWordWidgetState extends State<RejectionWordWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _textAnimation;
  bool _showWidget = true;

  final List<String> _messages = [
    "نشكرك على الاستجابة.. مجرد تفكيرك في المساعدة يعني الكثير",
    "نعلم صدقاً أنك تريد التبرع ولكن الظروف لا تسمح",
    "نحترم قرارك تماماً.. ونشكرك على الصراحة",
    "ظروف الجميع مختلفة.. ونقدر صدقك في الرد",
    "الأبواب مفتوحة دائماً.. يمكنك المساعدة عندما تتاح الفرصة",
    "شكراً لك.. تذكر أنك يمكنك العودة عندما تشعر بالاستعداد",
    "لا تقلق.. مجرد تفاعلك مع الطلب يعتبر مساعدة",
    "شكراً لمحاولتك.. ربما في وقت آخر تكون الظروف مناسبة لك",
    "نقدر نيتك الطيبة.. والخير في قلبك أهم من أي شيء",
    " نقدر وجودك في منصة حياه+ سواء قبلت أو رفضت"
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
      duration: Duration(milliseconds: _words.length * 450),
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
         Center(
           child: Text(
                _animatedText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Dimensions.fontSmall,
                  fontWeight: FontWeight.w600,
                  color: Colors.red[800],
                  height: 1.6,
                ),
              ),
         )
          ;
  }
}