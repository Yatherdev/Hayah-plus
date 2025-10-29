import 'package:flutter/material.dart';
import '../../../Utils/dimensions.dart';
import '../../../Widgets/custom_button.dart';

class SearchButtonSection extends StatelessWidget {
  final bool isSearching;
  final VoidCallback onTap;

  const SearchButtonSection({
    super.key,
    required this.isSearching,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      onPressed: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isSearching)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          else
            const Icon(Icons.search),
          SizedBox(width: Dimensions.sizedBoxW8),
          Text(
            isSearching ? "جاري البحث..." : "عرض سجل المتبرعين",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.fontMedium,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}