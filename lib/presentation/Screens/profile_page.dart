import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Model/user_model.dart';
import '../../Services/auth_services.dart';
import '../../Services/profile_servieces.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  bool loading = true;
  bool editMode = false;
  UserData? userData;


  final Map<String, TextEditingController> controllers = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => loading = true);
    userData = await _authService.getCurrentUserProfile();
    if (userData != null) {
      controllers['phone'] = TextEditingController(text: userData!.phone ?? '');
      controllers['governorate'] = TextEditingController(text: userData!.governorate ?? '');
      controllers['center'] = TextEditingController(text: userData!.center ?? '');
      controllers['village'] = TextEditingController(text: userData!.village ?? '');
      controllers['bloodType'] = TextEditingController(text: userData!.bloodType ?? '');
      controllers['lastDonate'] = TextEditingController(text: userData!.lastDonate ?? '');
    }
    setState(() => loading = false);
  }


  Future<void> _saveProfile() async {
    if (userData == null) return;

    await _profileService.updateProfile(
      uid: userData!.id,
      phone: controllers['phone']?.text,
      governorate: controllers['governorate']?.text,
      center: controllers['center']?.text,
      village: controllers['village']?.text,
      bloodType: controllers['bloodType']?.text,
      lastDonate: controllers['lastDonate']!.text,
    );

    setState(() => editMode = false);
    await _loadProfile();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ التعديلات بنجاح ✅',textDirection: TextDirection.rtl,)),
    );
  }

  Future<bool> _onWillPop() async {
    bool canPop = Navigator.canPop(context);
    if (canPop) {
      return true;
    } else {
      bool? confirmExit = await showDialog<bool>(
        context: context,
        builder: (context) => const CustomExitDialog(),
      );
      return confirmExit ?? false;
    }
  }

  Widget _infoCard(String title, String fieldKey, IconData icon) {
    final controller = controllers[fieldKey]!;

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
          trailing: editMode
              ? SizedBox(
            width: 140.w,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.left,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'أدخل القيمة',
              ),
              style: TextStyle(fontSize: Dimensions.textFieldFontSize),
            ),
          )
              : Text(
            controller.text.isNotEmpty ? controller.text : 'غير محدد',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: Dimensions.fontRegular),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.redAccent)),
      );
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.grey.shade100,
          body: SingleChildScrollView(
            padding: EdgeInsets.all(Dimensions.screenPadding),
            child: Column(
              children: [
                FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.redAccent, Colors.red.shade700],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(Dimensions.radiusL),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.shade200,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: Dimensions.sizedBoxH24,
                        horizontal: Dimensions.screenPadding,
                      ),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: Dimensions.sizedBoxH32,
                                backgroundImage: const AssetImage('Assets/images/person.webp') as ImageProvider,
                              ),
                            ],
                          ),
                          SizedBox(height: Dimensions.sizedBoxH8),
                          Text(
                            "${userData?.firstName ?? ''} ${userData?.secondName ?? ''}",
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
                              "فصيلة الدم: ${userData?.bloodType ?? 'غير محدد'}",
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
                  ),


                SizedBox(height: Dimensions.sizedBoxH8),

                _infoCard("رقم الهاتف", 'phone', Icons.phone),
                _infoCard("المحافظة", 'governorate', Icons.location_on),
                _infoCard("المركز", 'center', Icons.map),
                _infoCard("المنطقه", 'village', Icons.home),
                _infoCard("تاريخ آخر تبرع", 'lastDonate', Icons.timer),

                SizedBox(height: Dimensions.sizedBoxH8),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: editMode
                      ? SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const ValueKey('save'),
                      onPressed: _saveProfile,
                      icon: Icon(Icons.save, size: Dimensions.iconM),
                      label: Text(
                        "حفظ التعديلات",
                        style: TextStyle(
                          fontSize: Dimensions.fontMedium,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.buttonPadding,
                          vertical: Dimensions.buttonHeight / 5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                        ),
                      ),
                    ),
                  )
                      : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const ValueKey('edit'),
                      onPressed: () => setState(() => editMode = true),
                      icon: Icon(Icons.edit, size: Dimensions.iconM),
                      label: Text(
                        "تعديل",
                        style: TextStyle(
                          fontSize: Dimensions.fontMedium,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.buttonPadding,
                          vertical: Dimensions.buttonHeight / 5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}