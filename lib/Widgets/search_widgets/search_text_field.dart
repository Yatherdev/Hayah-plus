import 'package:flutter/material.dart';
import '../../../Utils/dimensions.dart';

class SearchTextField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const SearchTextField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Dimensions.textFieldHeight,
      child: TextFormField(
        keyboardType: TextInputType.text,
        controller: controller,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontSize: Dimensions.textFieldFontSize,
        ),
        decoration: InputDecoration(
          hintText: 'اكتب المحافظة أو المركز أو المنطقه (اختياري)...',
          hintTextDirection: TextDirection.rtl,
          prefixIcon: Icon(
            Icons.search,
            size: Dimensions.iconM,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(
            horizontal: Dimensions.textFieldPadding,
            vertical: Dimensions.spaceS,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            borderSide: BorderSide(
              color: Colors.red.withOpacity(.2),
              width: Dimensions.cardBorderWidth,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            borderSide: BorderSide(
              color: Colors.red.withOpacity(.15),
              width: Dimensions.cardBorderWidth,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            borderSide: BorderSide(
              color: Colors.red.shade400,
              width: Dimensions.cardBorderWidth * 1.5,
            ),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}