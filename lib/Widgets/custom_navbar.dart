import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;
  const CustomBottomNav({super.key, required this.currentIndex, this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) {
        if (onTap != null) onTap!(i);
      },
      selectedItemColor: Colors.redAccent,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: " طلبات التبرع"),
        BottomNavigationBarItem(icon: Icon(Icons.send_time_extension_outlined), label: "طلباتى"),
        BottomNavigationBarItem(icon: Icon(Icons.water_drop,), label: "بحث"),
        BottomNavigationBarItem(icon: Icon(Icons.compare_arrows_outlined), label: "توافق الدم"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "الملف الشخصي"),

      ],
    );
  }
}