import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/custom_color.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/custom_button.dart';

class SearchRequestSheet {
  const SearchRequestSheet._();

  static Future<Map<String, dynamic>?> show(BuildContext context) {
    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _SearchRequestSheetContent(),
    );
  }
}

class _SearchRequestSheetContent extends StatefulWidget {
  const _SearchRequestSheetContent();

  @override
  State<_SearchRequestSheetContent> createState() =>
      _SearchRequestSheetContentState();
}

class _SearchRequestSheetContentState
    extends State<_SearchRequestSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  int _bagsCount = 1;

  @override
  void dispose() {
    _patientNameController.dispose();
    _hospitalNameController.dispose();
    super.dispose();
  }

  void _incrementBags() {
    setState(() {
      _bagsCount++;
    });
    HapticFeedback.lightImpact();
  }

  void _decrementBags() {
    if (_bagsCount > 1) {
      setState(() {
        _bagsCount--;
      });
      HapticFeedback.lightImpact();
    }
  }

  void _onConfirm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop({
      'patientName': _patientNameController.text.trim(),
      'hospitalName': _hospitalNameController.text.trim(),
      'bagsCount': _bagsCount,
    });
  }

  void _onCancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .95),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Dimensions.screenPadding,
                Dimensions.sizedBoxH16,
                Dimensions.screenPadding,
                MediaQuery.of(context).viewInsets.bottom +
                    Dimensions.sizedBoxH16,
              ),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _Handle(),
                      SizedBox(height: Dimensions.sizedBoxH16),
                      const _Header(),
                      SizedBox(height: Dimensions.sizedBoxH24),
                      _buildPatientNameField(),
                      SizedBox(height: Dimensions.sizedBoxH16),
                      _buildHospitalNameField(),
                      SizedBox(height: Dimensions.sizedBoxH24),
                      _buildBagsCounter(),
                      SizedBox(height: Dimensions.sizedBoxH24),
                      _buildActionButtons(),
                      SizedBox(height: Dimensions.sizedBoxH8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientNameField() {
    return CustomTextFormField(
      controller: _patientNameController,
      labelText: 'اسم الحالة (المريض)',
      hintText: 'أدخل اسم المريض',
      prefixIcon: Icons.person_outline,
      isPassword: false,
      keyboardType: TextInputType.name,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'الرجاء إدخال اسم المريض';
        }
        return null;
      },
      height: Dimensions.textFieldHeight,
      borderRadius: Dimensions.textFieldRadius,
      padding: Dimensions.textFieldPadding,
      fontSize: Dimensions.textFieldFontSize,
    );
  }

  Widget _buildHospitalNameField() {
    return CustomTextFormField(
      controller: _hospitalNameController,
      labelText: 'اسم المستشفى',
      hintText: 'أدخل اسم المستشفى',
      prefixIcon: Icons.local_hospital_outlined,
      isPassword: false,
      keyboardType: TextInputType.text,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'الرجاء إدخال اسم المستشفى';
        }
        return null;
      },
      height: Dimensions.textFieldHeight,
      borderRadius: Dimensions.textFieldRadius,
      padding: Dimensions.textFieldPadding,
      fontSize: Dimensions.textFieldFontSize,
    );
  }

  Widget _buildBagsCounter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'عدد الأكياس المطلوبة',
          style: TextStyle(
            fontSize: Dimensions.fontRegular,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildCounterButton(
              icon: Icons.remove,
              onTap: _decrementBags,
              isEnabled: _bagsCount > 1,
            ),
            SizedBox(width: Dimensions.sizedBoxW24),
            Container(
              width: 80,
              padding: EdgeInsets.symmetric(vertical: Dimensions.sizedBoxH8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(Dimensions.radiusM),
                border: Border.all(color: CustomColors.COLOR_PRIMARY, width: 2),
              ),
              child: Text(
                '$_bagsCount',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Dimensions.fontLarge,
                  fontWeight: FontWeight.bold,
                  color: CustomColors.COLOR_PRIMARY,
                ),
              ),
            ),
            SizedBox(width: Dimensions.sizedBoxW24),
            _buildCounterButton(
              icon: Icons.add,
              onTap: _incrementBags,
              isEnabled: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCounterButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isEnabled,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(Dimensions.radiusM),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isEnabled ? CustomColors.COLOR_PRIMARY : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: CustomColors.COLOR_PRIMARY.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          color: isEnabled ? Colors.white : Colors.grey.shade600,
          size: Dimensions.iconM,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _onCancel,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Dimensions.sizedBoxH16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
              ),
              side: BorderSide(color: Colors.grey.shade400, width: 1.5),
            ),
            child: Text(
              'إلغاء',
              style: TextStyle(
                fontSize: Dimensions.fontMedium,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ),
        SizedBox(width: Dimensions.sizedBoxW16),
        Expanded(
          child: CustomButton(
            onPressed: _onConfirm,
            child: Text(
              'تأكيد',
              style: TextStyle(
                fontSize: Dimensions.fontMedium,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.search, color: CustomColors.COLOR_PRIMARY, size: 34),
        SizedBox(height: Dimensions.sizedBoxH8),
        Text(
          'بيانات البحث',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: Dimensions.fontLarge,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH4),
        Text(
          'أدخل بيانات طلب التبرع',
          style: TextStyle(
            fontSize: Dimensions.fontSmall,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
