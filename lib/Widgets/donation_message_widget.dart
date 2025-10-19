import 'package:flutter/material.dart';

class SimpleDonationMessagesWidget extends StatefulWidget {
  const SimpleDonationMessagesWidget({Key? key}) : super(key: key);

  @override
  _SimpleDonationMessagesWidgetState createState() => _SimpleDonationMessagesWidgetState();
}

class _SimpleDonationMessagesWidgetState extends State<SimpleDonationMessagesWidget> {
  final List<String> _messages = [
    "لا تيأس... الأمل موجود.",
    "ومتبرعك المناسب موجود.",
    "ونحن هنا علشان نوصلك ليه.",
    "ابحث عن متبرعك الآن."
  ];

  int _currentMessageIndex = 0;

  @override
  void initState() {
    super.initState();
    _startMessageCycle();
  }

  void _startMessageCycle() {
    // غير الرسالة كل 3 ثواني
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _currentMessageIndex = (_currentMessageIndex + 1) % _messages.length;
        });
        _startMessageCycle();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite,
            color: Colors.red[400],
            size: 40,
          ),
          const SizedBox(height: 16),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: Text(
              _messages[_currentMessageIndex],
              key: ValueKey<int>(_currentMessageIndex),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_messages.length, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentMessageIndex == index
                      ? Colors.blue[600]!
                      : Colors.grey[300]!,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}