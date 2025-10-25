import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart'; // تأكد من إضافة هذا الاستيراد

class BloodCompatibilityPage extends StatefulWidget {
  const BloodCompatibilityPage({super.key});

  @override
  State<BloodCompatibilityPage> createState() => _BloodCompatibilityPageState();
}

class _BloodCompatibilityPageState extends State<BloodCompatibilityPage> {
  String _selectedBloodType = '+A';

  final Map<String, Map<String, List<String>>> _bloodCompatibility = {
    '+A': {
      'donates_to': ['+A', '+AB'],
      'receives_from': ['+A', '-A', '+O', '-O'],
    },
    '-A': {
      'donates_to': ['+A', '-A', '+AB', '-AB'],
      'receives_from': ['-A', '-O'],
    },
    '+B': {
      'donates_to': ['+B', '+AB'],
      'receives_from': ['+B', '-B', '+O', '-O'],
    },
    '-B': {
      'donates_to': ['+B', '-B', '+AB', '-AB'],
      'receives_from': ['-B', '-O'],
    },
    '+AB': {
      'donates_to': ['+AB'],
      'receives_from': ['All'],
    },
    '-AB': {
      'donates_to': ['+AB', '-AB'],
      'receives_from': ['-AB', '-A', '-B', '-O'],
    },
    '+O': {
      'donates_to': ['+O', '+A', '+B', '+AB'],
      'receives_from': ['+O', '-O'],
    },
    '-O': {
      'donates_to': ['All'],
      'receives_from': ['-O'],
    },
  };

  final double _cardWidth = 60.w;
  final double _cardHeight = 40.h;
  final double _innerCardWidth = 50.w;
  final double _innerCardHeight = 40.h;

  void _selectBloodType(String bloodType) {
    setState(() {
      _selectedBloodType = bloodType;
    });
  }

  // دالة موحدة لعرض الـ CustomExitDialog
  Future<bool> _showExitDialog() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => const CustomExitDialog(),
    );
    return confirm ?? false;
  }

  // معالجة الضغط على زر الرجوع (سواء زر النظام أو زر الـ AppBar)
  Future<void> _handleBackPress() async {
    final bool shouldPop = await _showExitDialog();
    if (shouldPop && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentData = _bloodCompatibility[_selectedBloodType]!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (!didPop) {
          await _handleBackPress();
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.grey.shade50,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  _buildBloodTypeSelector(),
                  SizedBox(height: 20.h),
                  _buildMainCard(currentData),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // باقي الويدجتس زي ما هي بالضبط (بدون أي تغيير)
  Widget _buildBloodTypeSelector() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'إختر فصيلة الدم',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),
          const Divider(),
          SizedBox(height: 20.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            alignment: WrapAlignment.center,
            children: _bloodCompatibility.keys.map(_buildBloodTypeItem).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBloodTypeItem(String bloodType) {
    final bool isSelected = bloodType == _selectedBloodType;

    return GestureDetector(
      onTap: () => _selectBloodType(bloodType),
      child: Container(
        width: _cardWidth,
        height: _cardHeight,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          gradient: isSelected ? _selectedGradient : null,
          color: isSelected ? null : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.red.shade700 : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [_selectedShadow] : null,
        ),
        child: Center(
          child: Text(
            bloodType,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade800,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard(Map<String, List<String>> currentData) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: _mainCardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [_mainCardShadow],
      ),
      child: Column(
        children: [
          _buildBloodTypeSection(
            title: 'يتبرع لـ',
            icon: Icons.arrow_circle_up_rounded,
            bloodTypes: currentData['donates_to']!,
          ),
          SizedBox(height: 30.h),
          _buildBloodTypeSection(
            title: 'يستقبل من',
            icon: Icons.arrow_circle_down_rounded,
            bloodTypes: currentData['receives_from']!,
          ),
        ],
      ),
    );
  }

  Widget _buildBloodTypeSection({
    required String title,
    required IconData icon,
    required List<String> bloodTypes,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildSectionHeader(title, icon),
          SizedBox(height: 15.h),
          _buildBloodTypeCards(bloodTypes),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white, size: 22.w),
        SizedBox(width: 8.w),
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBloodTypeCards(List<String> bloodTypes) {
    return Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      alignment: WrapAlignment.center,
      children: bloodTypes.map(_buildSingleBloodTypeCard).toList(),
    );
  }

  Widget _buildSingleBloodTypeCard(String bloodType) {
    return Container(
      width: _innerCardWidth,
      height: _innerCardHeight,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [_innerCardShadow],
      ),
      child: Center(
        child: Text(
          bloodType,
          style: TextStyle(
            color: Colors.red.shade700,
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // Constants for reusable styles
  LinearGradient get _selectedGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.red.shade700,
      Colors.red.shade500,
      Colors.red.shade400,
    ],
  );

  BoxShadow get _selectedShadow => BoxShadow(
    color: Colors.red.shade300.withOpacity(0.4),
    blurRadius: 8,
    offset: const Offset(0, 3),
  );

  LinearGradient get _mainCardGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.red.shade700,
      Colors.red.shade500,
      Colors.red.shade400,
    ],
  );

  BoxShadow get _mainCardShadow => BoxShadow(
    color: Colors.red.shade300.withOpacity(0.4),
    blurRadius: 15,
    offset: const Offset(0, 5),
  );

  BoxShadow get _innerCardShadow => BoxShadow(
    color: Colors.black.withOpacity(0.15),
    blurRadius: 6,
    offset: const Offset(0, 3),
  );
}