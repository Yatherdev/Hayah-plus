import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Utils/custom_color.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../utils/dimensions.dart';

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

  void _selectBloodType(String bloodType) {
    setState(() => _selectedBloodType = bloodType);
  }

  Future<bool> _showExitDialog() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const CustomExitDialog(),
    );
    return confirm ?? false;
  }

  Future<void> _handleBackPress() async {
    final bool shouldPop = await _showExitDialog();
    if (shouldPop && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currentData = _bloodCompatibility[_selectedBloodType]!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await _handleBackPress();
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: CustomColors.white,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(Dimensions.screenPadding),
              child: Column(
                children: [
                  SizedBox(height: Dimensions.spaceL),
                  _buildBloodTypeSelector(),
                  SizedBox(height: Dimensions.spaceL),
                  _buildMainCard(currentData),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------
  // Blood Type Selector (الجزء العلوي)
  // -------------------------------------------------
  Widget _buildBloodTypeSelector() {
    return Container(
      padding: EdgeInsets.all(Dimensions.cardPadding),
      decoration: BoxDecoration(
        color: CustomColors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        boxShadow: [Dimensions.shadowLight],
      ),
      child: Column(
        children: [
          Text(
            'إختر فصيلة الدم',
            style: TextStyle(
              fontSize: Dimensions.fontLarge,
              fontWeight: FontWeight.bold,
              color: CustomColors.arterial,
            ),
          ),
          const Divider(),
          SizedBox(height: Dimensions.spaceL),
          Wrap(
            spacing: Dimensions.spaceS,
            runSpacing: Dimensions.spaceS,
            alignment: WrapAlignment.center,
            children: _bloodCompatibility.keys
                .map(_buildBloodTypeItem)
                .toList(),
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
        width: Dimensions.containerXS,
        height: Dimensions.containerHeightBloodItem,
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.spaceXS,
          vertical: Dimensions.spaceXXXS,
        ),
        decoration: BoxDecoration(
          color: isSelected ? CustomColors.venous:Colors.grey.shade100,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          border: Border.all(
            color: isSelected ? CustomColors.arterial : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [Dimensions.shadowMedium] : null,
        ),
        child: Center(
          child: Text(
            bloodType,
            style: TextStyle(
              color: isSelected ? CustomColors.white : Colors.grey.shade800,
              fontSize: Dimensions.fontMedium,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------
  // Main Card (الجزء الأوسط)
  // -------------------------------------------------
  Widget _buildMainCard(Map<String, List<String>> currentData) {
    return Container(
      padding: EdgeInsets.all(Dimensions.spaceL),
      decoration: BoxDecoration(
        gradient: CustomColors.linearGradient,
        borderRadius: BorderRadius.circular(Dimensions.radiusXL),
        boxShadow: [Dimensions.shadowStrong],
      ),
      child: Column(
        children: [
          _buildBloodTypeSection(
            title: 'يتبرع لـ',
            icon: Icons.arrow_circle_up_rounded,
            bloodTypes: currentData['donates_to']!,
          ),
          SizedBox(height: Dimensions.spaceXL),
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
      padding: EdgeInsets.all(Dimensions.spaceM),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          _buildSectionHeader(title, icon),
          SizedBox(height: Dimensions.spaceM),
          _buildBloodTypeCards(bloodTypes),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: CustomColors.white, size: Dimensions.iconS),
        SizedBox(width: Dimensions.spaceS),
        Text(
          title,
          style: TextStyle(
            color: CustomColors.white,
            fontSize: Dimensions.fontMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildBloodTypeCards(List<String> bloodTypes) {
    return Wrap(
      spacing: Dimensions.spaceM,
      runSpacing: Dimensions.spaceS,
      alignment: WrapAlignment.center,
      children: bloodTypes.map(_buildSingleBloodTypeCard).toList(),
    );
  }

  Widget _buildSingleBloodTypeCard(String bloodType) {
    return Container(
      width: Dimensions.bloodCardWidth,
      height: Dimensions.bloodCardHeight,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceXXS,
        vertical: Dimensions.spaceXXXXS,
      ),
      decoration: BoxDecoration(
        color: CustomColors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        boxShadow: [Dimensions.shadowLight],
      ),
      child: Center(
        child: Text(
          bloodType,
          style: TextStyle(
            color: CustomColors.arterial,
            fontSize: Dimensions.fontRegular,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}