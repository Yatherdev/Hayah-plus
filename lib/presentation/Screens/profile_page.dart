import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hayah/Utils/custom_color.dart';
import 'package:provider/provider.dart'; // ✅ مهم
import '../../Model/user_model.dart';
import '../../Provider/profile_provider.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/custom_button.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<bool> _onWillPop(BuildContext context, ProfileProvider provider) async {
    if (!provider.editMode) return true;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => const CustomExitDialog(),
    );

    return shouldPop ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileProvider>(
      create: (_) => ProfileProvider(),
      child: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.userData == null) {
            // نفس الـ Loading بتاعك الأصلي
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              ),
            );
          }

          return WillPopScope(
            onWillPop: () => _onWillPop(context, provider),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                backgroundColor: Colors.grey.shade100,
                body: RefreshIndicator(
                  color: Colors.redAccent,
                  onRefresh: () async {
                    await provider.refreshProfile(context);
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(), // مهم للـ pull even لو المحتوى قصير
                    padding: EdgeInsets.all(Dimensions.screenPadding),
                    child: Column(
                      children: [
                        _buildProfileHeader(provider),
                        SizedBox(height: Dimensions.sizedBoxH8),
                        ..._buildInfoCards(provider, context),
                        SizedBox(height: Dimensions.sizedBoxH8),
                        _buildActionButton(provider, context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(ProfileProvider provider) {
    final UserData? data = provider.userData;

    return FadeInDown(
      duration: const Duration(milliseconds: 600),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(

            color:  CustomColors.mediumRed,

          borderRadius: BorderRadius.circular(Dimensions.radiusL),
          boxShadow: [
            BoxShadow(
              color: Colors.red,
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.sizedBoxH24,
          horizontal: Dimensions.screenPadding,
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: Dimensions.sizedBoxH32,
              backgroundImage:
              const AssetImage('Assets/images/person.png') as ImageProvider,
            ),
            SizedBox(height: Dimensions.sizedBoxH8),
            Text(
              data != null
                  ? "${data.firstName} ${data.secondName}"
                  : "مستخدم",
              style: TextStyle(
                fontSize: Dimensions.fontLarge,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Dimensions.sizedBoxH4),
            Container(
              padding: EdgeInsets.symmetric(
                vertical: Dimensions.sizedBoxH4,
                horizontal: Dimensions.sizedBoxW16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(Dimensions.radiusM),
              ),
              child: Text(
                "فصيلة الدم: ${data?.bloodType ?? 'غير محدد'}",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                  fontSize: Dimensions.fontMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildInfoCards(ProfileProvider provider, BuildContext context) {
    return [
      _buildInfoCard("رقم الهاتف", 'phone', Icons.phone, provider, context),
      _buildInfoCard("المحافظة", 'governorate', Icons.location_on, provider, context),
      _buildInfoCard("المركز", 'center', Icons.map, provider, context),
      _buildInfoCard("المنطقه", 'village', Icons.home, provider, context),
      _buildInfoCard("تاريخ آخر تبرع", 'lastDonate', Icons.timer, provider, context),
    ];
  }

  Widget _buildInfoCard(
      String title,
      String fieldKey,
      IconData icon,
      ProfileProvider provider,
      BuildContext context,
      ) {
    final controller = provider.controllers[fieldKey];
    if (controller == null) return const SizedBox();

    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      child: Card(
        elevation: Dimensions.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.cardRadius),
        ),
        child: ListTile(
          leading: CircleAvatar(
            radius: Dimensions.iconL / 2,
            backgroundColor: Colors.red.shade100,
            child: Icon(icon, color: Colors.redAccent, size: Dimensions.iconM),
          ),
          title: Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: Dimensions.fontRegular,
            ),
          ),
          trailing: provider.editMode && fieldKey == 'lastDonate'
              ? GestureDetector(
            onTap: () => _showLastDonateBottomSheet(context, provider),
            child: Container(
              width: 140.w,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(Dimensions.radiusS),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                  Expanded(
                    child: Text(
                      controller.text.isNotEmpty
                          ? controller.text
                          : 'اختر التاريخ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Dimensions.fontSmall,
                        color: controller.text.isNotEmpty
                            ? Colors.black
                            : Colors.grey[500],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          )
              : provider.editMode
              ? SizedBox(
            width: 140.w,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.left,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'أدخل القيمة',
              ),
              style: TextStyle(fontSize: Dimensions.textFieldFontSize),
            ),
          )
              : Text(
            controller.text.isNotEmpty
                ? controller.text
                : 'غير محدد',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: Dimensions.fontRegular),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(ProfileProvider provider, BuildContext context) {
    return AnimatedSwitcher(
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
    );
  }


  Future<void> _showLastDonateBottomSheet(
      BuildContext context, ProfileProvider provider) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) => _buildBottomSheetContent(context, provider),
    );
  }

  Widget _buildBottomSheetContent(BuildContext context, ProfileProvider provider) {
    return Container(
      padding: EdgeInsets.all(Dimensions.screenPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildBottomSheetHeader(context),
          SizedBox(height: Dimensions.sizedBoxH16),
          _buildRecentOptions(context, provider),
          _buildMonthlyOptions(context, provider),
          _buildYearlyOptions(context, provider),
          _buildCustomDateButton(context, provider),
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildBottomSheetHeader(BuildContext context) {
    return Column(
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.close, color: Colors.grey[600]),
            ),
            Text(
              'اختر تاريخ آخر تبرع',
              style: TextStyle(
                fontSize: Dimensions.fontLarge,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentOptions(BuildContext context, ProfileProvider provider) {
    return Column(
      children: [
        _buildTimeOption(context, provider, 'مؤخراً', Icons.access_time, 'مؤخراً'),
        _buildTimeOption(context, provider, 'منذ أسبوع', Icons.calendar_today, 'منذ أسبوع'),
        _buildTimeOption(context, provider, 'منذ أسبوعين', Icons.event_note, 'منذ أسبوعين'),
        SizedBox(height: Dimensions.sizedBoxH16),
        Divider(color: Colors.grey[300]),
        SizedBox(height: Dimensions.sizedBoxH8),
      ],
    );
  }

  Widget _buildMonthlyOptions(BuildContext context, ProfileProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الشهور الماضية',
          style: TextStyle(
            fontSize: Dimensions.fontMedium,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH16),
        Wrap(
          spacing: Dimensions.sizedBoxW8,
          runSpacing: Dimensions.sizedBoxH8,
          children: List.generate(
            6,
                (index) => _buildMonthOption(
              context,
              provider,
              '${index + 1} ${index == 0 ? 'شهر' : index == 1 ? 'شهرين' : 'أشهر'}',
              index + 1,
            ),
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH16),
        Divider(color: Colors.grey[300]),
        SizedBox(height: Dimensions.sizedBoxH8),
      ],
    );
  }

  Widget _buildYearlyOptions(BuildContext context, ProfileProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'السنوات الماضية',
          style: TextStyle(
            fontSize: Dimensions.fontMedium,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH16),
        Wrap(
          spacing: Dimensions.sizedBoxW8,
          runSpacing: Dimensions.sizedBoxH8,
          children: List.generate(
            5,
                (index) => _buildYearOption(
              context,
              provider,
              '${index + 1} ${index == 0 ? 'سنة' : index == 1 ? 'سنتين' : 'سنوات'}',
              index + 1,
            ),
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH24),
      ],
    );
  }

  Widget _buildCustomDateButton(BuildContext context, ProfileProvider provider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showDatePicker(context, provider),
        icon: Icon(Icons.calendar_month, size: Dimensions.iconM),
        label: Text(
          'اختر تاريخ مخصص',
          style: TextStyle(
            fontSize: Dimensions.fontMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: Dimensions.buttonHeight / 4,
            horizontal: Dimensions.buttonPadding,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeOption(
      BuildContext context,
      ProfileProvider provider,
      String title,
      IconData icon,
      String value,
      ) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.redAccent, size: 20),
      ),
      title: Text(title, style: TextStyle(fontSize: Dimensions.fontMedium)),
      trailing: Icon(Icons.chevron_left, color: Colors.grey[400]),
      onTap: () {
        provider.controllers['lastDonate']?.text = value;
        Navigator.pop(context);
        provider.notifyListeners();
      },
    );
  }

  Widget _buildMonthOption(
      BuildContext context,
      ProfileProvider provider,
      String title,
      int months,
      ) {
    return GestureDetector(
      onTap: () {
        final lastDonate = DateTime(
          DateTime.now().year,
          DateTime.now().month - months,
          DateTime.now().day,
        );

        provider.controllers['lastDonate']?.text =
        provider.loadProfile // nope, نستخدم نفس الـ formatter اللي جوا البروفايدر
        is Function
            ? _formatLastDonateInternal(provider, lastDonate)
            : _formatLastDonateInternal(provider, lastDonate);

        Navigator.pop(context);
        provider.notifyListeners();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Text(title, style: TextStyle(fontSize: Dimensions.fontSmall)),
      ),
    );
  }

  Widget _buildYearOption(
      BuildContext context,
      ProfileProvider provider,
      String title,
      int years,
      ) {
    return GestureDetector(
      onTap: () {
        final lastDonate = DateTime(
          DateTime.now().year - years,
          DateTime.now().month,
          DateTime.now().day,
        );

        provider.controllers['lastDonate']?.text =
            _formatLastDonateInternal(provider, lastDonate);

        Navigator.pop(context);
        provider.notifyListeners();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Text(title, style: TextStyle(fontSize: Dimensions.fontSmall)),
      ),
    );
  }

  String _formatLastDonateInternal(ProfileProvider provider, DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inDays < 1) return 'مؤخراً';
    if (diff.inDays < 30) {
      final days = diff.inDays;
      if (days == 1) return 'منذ يوم';
      if (days == 2) return 'منذ يومين';
      if (days <= 10) return 'منذ $days أيام';
      return 'منذ $days يوماً';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      if (months == 1) return 'منذ شهر';
      if (months == 2) return 'منذ شهرين';
      if (months <= 10) return 'منذ $months أشهر';
      return 'منذ $months شهراً';
    }

    final years = (diff.inDays / 365).floor();
    if (years == 1) return 'منذ سنة';
    if (years == 2) return 'منذ سنتين';
    return 'منذ $years سنوات';
  }

  Future<void> _showDatePicker(
      BuildContext context, ProfileProvider provider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.redAccent,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      provider.controllers['lastDonate']?.text =
          _formatLastDonateInternal(provider, picked);
      provider.notifyListeners();
      Navigator.pop(context); // نقفل الشيت بعد اختيار التاريخ
    }
  }
}