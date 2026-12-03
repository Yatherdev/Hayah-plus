import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hayah/Utils/custom_color.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Provider/search_provider.dart';

class BloodTypeSelector extends StatelessWidget {
  final String? selectedBloodType;
  final ValueChanged<String> onBloodTypeSelected;

  const BloodTypeSelector({
    super.key,
    required this.selectedBloodType,
    required this.onBloodTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bloodTypes = SearchProvider.bloodTypes;

    return SizedBox(
      height: (bloodTypes.length/1.2).ceil() *
          Dimensions.containerHeightBloodItem,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: bloodTypes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 3.2,
        ),
        itemBuilder: (context, index) {
          final blood = bloodTypes[index];
          final isSelected = blood == selectedBloodType;

          return GestureDetector(
            onTap: () => onBloodTypeSelected(blood),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: isSelected ? CustomColors.COLOR_PRIMARY : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(Dimensions.radiusM),
                border: Border.all(
                  color: isSelected
                      ? Colors.red.shade700
                      : Colors.grey.shade400,
                  width: Dimensions.cardBorderWidth,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? Colors.red.withOpacity(0.25)
                        : Colors.black.withOpacity(0.03),
                    blurRadius: isSelected ? 16 : 8,
                    offset: Offset(0, isSelected ? 8 : 3),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontSize: Dimensions.fontLarge,
                    fontWeight: FontWeight.bold,
                  ),
                  child: Text(blood),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}