import 'package:flutter/material.dart';

import 'package:hayah/Provider/profile_provider.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Widgets/custom_button.dart';

class ProfileActionButton extends StatelessWidget {
  final ProfileProvider provider;
  const ProfileActionButton({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: provider.editMode
            ? CustomButton(
          key: const ValueKey('save'),
          onPressed: () async {
            await provider.saveProfile(context);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.save, size: Dimensions.iconM, color: Colors.black),
              const SizedBox(width: 8),
              Text(
                "حفظ التعديلات",
                style: TextStyle(
                  fontSize: Dimensions.fontMedium,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        )
            : CustomButton(
          key: const ValueKey('edit'),
          onPressed: () {
            provider.enableEditMode();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.edit, size: Dimensions.iconM, color: Colors.black),
              const SizedBox(width: 10),
              Text(
                "تعديل",
                style: TextStyle(
                  fontSize: Dimensions.fontMedium,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}