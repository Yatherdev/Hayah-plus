import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../Provider/drawer_provider.dart';

class CustomDrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int index;
  final DrawerProvider drawerProv;
  final bool isLogout;

  const CustomDrawerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.index,
    required this.drawerProv,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        trailing: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        title: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: isLogout ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
        onTap: () {
          onTap();
          drawerProv.close();
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        tileColor: Colors.transparent,
        hoverColor: Colors.white.withValues(alpha: 0.1),
        splashColor: Colors.white.withValues(alpha: 0.2),
      ).animate().slideX(
        begin: 0.4,
        end: 0.0,
        duration: 500.ms,
        delay: (100 * index).ms,
        curve: Curves.easeOutQuad,
      ).fadeIn(duration: 500.ms, delay: (100 * index).ms),
    );
  }
}
