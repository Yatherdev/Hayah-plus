// lib/presentation/Auth/user_data_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Services/auth_services.dart';
import '../../Services/notification_service.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/error_mapper.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/drop_down_form_field.dart'; // AnimatedDropdownFormField (لسه بنستخدمه في باقي الحقول)
import '../../Widgets/gradiant_scaffold.dart';
import '../../Widgets/Dialogs/welcome_dialog.dart';
import '../../core/app_transition.dart';
import '../../data/location_loader.dart';
import '../Screens/main_layout.dart';
import '../../Widgets/Sheets/last_donate_sheet.dart';
import '../../Utils/last_donate_util.dart';

class UserDataScreen extends StatefulWidget {
  final String firstName;
  final String secondName;
  final String email;
  final String password;
  final String userId;
  final Map<String, dynamic>? preloadedLocationData;

  const UserDataScreen({
    super.key,
    required this.secondName,
    required this.firstName,
    required this.email,
    required this.password,
    required this.userId,
    this.preloadedLocationData,
  });

  @override
  State<UserDataScreen> createState() => _UserDataScreenState();
}

class _UserDataScreenState extends State<UserDataScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  Map<String, dynamic>? locationData;
  String? _errorMessage;
  bool _isLoading = true;

  String? selectedGovernorate;
  String? selectedCenter;
  String? selectedVillage;

  final List<String> bloodTypes = const ["-B","+B","-A","+A","+O","-O","-AB","+AB"];
  String? selectedType;

  String? selectedLastDonateText;
  String? selectedLastDonateIso;


  final auth = AuthService();

  @override
  void initState() {
    super.initState();
    if (widget.preloadedLocationData != null) {
      locationData = widget.preloadedLocationData;
      _isLoading = false;
      _errorMessage = null;
      setState(() {});
    } else {
      _loadLocationDataWithTimeout();
    }
  }

  Future<void> _loadLocationDataWithTimeout() async {
    try {
      final rawData = await LocationLoader.loadLocationData().timeout(
        const Duration(seconds: 20),
        onTimeout: () => throw TimeoutException('انتهت مهلة تحميل بيانات المناطق'),
      );

      final Map<String, dynamic> transformed = {};
      if (rawData.containsKey('المحافظات')) {
        for (var govObj in rawData['المحافظات'] as List<dynamic>) {
          final govName = govObj['المحافظة'] as String;
          transformed[govName] = {'المراكز': govObj['المراكز'] as List<dynamic>};
        }
      }

      if (!mounted) return;
      setState(() {
        locationData = transformed;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      _isLoading = false;
      _errorMessage = friendlyError(e);
      setState(() {});
      AnimatedToast.show(context, message: _errorMessage!, type: ToastType.error);
    }
  }

  List<String> get centers {
    if (selectedGovernorate == null || locationData == null) return [];
    final centersList = locationData![selectedGovernorate]!['المراكز'] as List<dynamic>;
    return centersList.map((e) => e['name'] as String).toList();
  }

  List<String> get villages {
    if (selectedGovernorate == null || selectedCenter == null || locationData == null) return [];
    final centersList = locationData![selectedGovernorate]!['المراكز'] as List<dynamic>;
    final center = centersList.firstWhere((c) => c['name'] == selectedCenter, orElse: () => null);
    if (center == null) return [];
    return List<String>.from(center['القرى'] ?? []);
  }

  Future<void> _createAccount() async {
    // منع الضغط المتكرر (اختياري لو عندك _submitting في الحالة)
    if (mounted && (/* _submitting ?? */ false)) return;

    // ✅ 1) تحقّق الحقول المطلوبة
    if (selectedType == null ||
        selectedGovernorate == null ||
        selectedCenter == null ||
        selectedVillage == null ||
        selectedLastDonateIso == null) {
      AnimatedToast.show(
        context,
        message: "يرجى اختيار جميع الحقول المطلوبة.",
        type: ToastType.warning,
      );
      return;
    }

    // ✅ 2) تحقّق صحة النموذج
    if (!_formKey.currentState!.validate()) {
      AnimatedToast.show(
        context,
        message: "تحقق من صحة البيانات المدخلة.",
        type: ToastType.warning,
      );
      return;
    }

    // ✅ 3) تحقّق هوية المستخدم من Supabase
    String userId = widget.userId;
    final currentUser = _supabase.auth.currentUser;
    if (currentUser != null && currentUser.id.isNotEmpty && currentUser.id != 'uid') {
      userId = currentUser.id;
    }

    final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
    if (userId.isEmpty || userId == 'uid' || !uuidRegex.hasMatch(userId)) {
      AnimatedToast.show(
        context,
        message: 'خطأ بالمصادقة: معرّف المستخدم غير صالح. أعد تسجيل الدخول.',
        type: ToastType.error,
      );
      return;
    }

    // (اختياري) لو عندك متغير تحميل
    // setState(() => _submitting = true);

    try {
      // ✅ 4) إنشاء البروفايل
      await auth.createProfile(
        uid: userId,
        email: widget.email,
        firstName: widget.firstName,
        secondName: widget.secondName,
        bloodType: selectedType!,
        governorate: selectedGovernorate!,
        center: selectedCenter!,
        village: selectedVillage!,
        lastDonate: selectedLastDonateIso, // ISO-8601 فقط
      );

      if (!mounted) return;
      AnimatedToast.show(
        context,
        message: '✅ تم حفظ بياناتك بنجاح.',
        type: ToastType.success,
      );
      showThanksDialog(
        context,
        title: 'شكراً لانضمامك ❤',
        message: 'تم إنشاء حسابك بنجاح.',
      );

      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.of(context).pop(); // إغلاق Dialog الشكر

      // التحقق من الإشعارات عند أول تسجيل دخول
      // (سيتم معالجته في MainLayout بعد التحقق من حالة المستخدم)

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        appPageRoute(MainLayout(), transition: AppTransition.fade),
      );
    } catch (e) {
      try {
        await Supabase.instance.client.functions.invoke('cleanup_user', body: {'uid': userId});
        await Supabase.instance.client.auth.signOut();
      } catch (_) {}

      if (!mounted) return;
      AnimatedToast.show(
        context,
        message: friendlyError(e),
        type: ToastType.error,
      );
    }
  }

  Future<void> _openLastDonateSheet() async {
    final pickedText = await LastDonateSheet.pick(context);
    if (pickedText != null && pickedText.isNotEmpty) {
      final iso = LastDonateUtil.parseRelativeTextToIso(pickedText);
      setState(() {
        selectedLastDonateText = pickedText;
        selectedLastDonateIso = iso;
      });
    }
  }

  Widget _buildLastDonatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.rtl,
          child: InkWell(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            onTap: _openLastDonateSheet,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
                border: Border.all(color: CustomColors.COLOR_BLACK),
              ),
              padding: EdgeInsetsDirectional.only(
                end: Dimensions.textFieldPadding,
                start: Dimensions.textFieldPadding * .6,
              ),
              child: Row(
                children: [
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      selectedLastDonateText ?? 'اختر آخر تبرع',
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selectedLastDonateText == null ? Colors.grey[600] : Colors.black,
                        fontSize: Dimensions.fontRegular,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AnimatedToast.show(context, message: _errorMessage!, type: ToastType.error);
        Navigator.of(context).maybePop();
      });
      return const Scaffold(body: SizedBox.shrink());
    }
    if (_isLoading || locationData == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return GradientScaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.all(Dimensions.screenPadding),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Hero(
                    tag: 'app.logo',
                    child: SizedBox(
                      width: Dimensions.containerS,
                      height: Dimensions.containerS,
                      child: RepaintBoundary(
                        child: Lottie.asset(
                          'assets/animations/blood_drop.json',
                          fit: BoxFit.contain, repeat: true, frameRate: FrameRate.max,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.8),
                      borderRadius: BorderRadius.circular(Dimensions.radiusL),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 8))],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(Dimensions.screenPadding),
                      child: Column(
                        children: [
                          Text("أدخل بياناتك",
                              style: TextStyle(fontSize: Dimensions.fontHero, fontWeight: FontWeight.bold, color: CustomColors.COLOR_BLACK)),

                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisSpacing: Dimensions.sizedBoxW8,
                              mainAxisSpacing: Dimensions.sizedBoxH8,
                              crossAxisCount: 4,
                              childAspectRatio: 1.8,
                            ),
                            itemCount: bloodTypes.length,
                            itemBuilder: (context, index) {
                              final type = bloodTypes[index];
                              final isSelected = selectedType == type;
                              return GestureDetector(
                                onTap: () => setState(() => selectedType = type),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOut,
                                  decoration: BoxDecoration(
                                    color: isSelected ? CustomColors.COLOR_PRIMARY : Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(Dimensions.radiusM),
                                    border: Border.all(
                                      color: isSelected ? Colors.red.shade700 : Colors.grey.shade400,
                                      width: Dimensions.cardBorderWidth,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isSelected ? Colors.red.withOpacity(0.25) : Colors.black.withOpacity(0.03),
                                        blurRadius: isSelected ? 16 : 8,
                                        offset: Offset(0, isSelected ? 8 : 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      type,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.black,
                                        fontSize: Dimensions.fontMedium,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          SizedBox(height: Dimensions.sizedBoxH24),

                          AnimatedDropdownFormField<String>(
                            value: selectedGovernorate,
                            validator: (v) => v == null ? "اختر المحافظة" : null,
                            hintText: "اختر المحافظة",
                            items: (locationData?.keys.toList() ?? []),
                            itemBuilder: (val) => Text(val, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis),
                            onChanged: (value) {
                              setState(() {
                                selectedGovernorate = value;
                                selectedCenter = null;
                                selectedVillage = null;
                              });
                            },
                            itemHeight: 40,
                            menuMaxHeight: 300,
                            menuBorderRadius: BorderRadius.circular(Dimensions.radiusL),
                            textDirection: TextDirection.rtl,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(Dimensions.textFieldRadius)),
                              isDense: true,
                              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                              contentPadding: EdgeInsetsDirectional.only(
                                end: Dimensions.textFieldPadding, start: Dimensions.textFieldPadding * .6, top: 12, bottom: 12,
                              ),
                            ),
                          ),

                          SizedBox(height: Dimensions.sizedBoxH24),

                          AnimatedDropdownFormField<String>(
                            value: (centers.contains(selectedCenter ?? '') ? selectedCenter : null),
                            validator: (v) => v == null ? "اختر المركز" : null,
                            hintText: "اختر المركز",
                            items: centers,
                            itemBuilder: (val) => Text(val, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis),
                            onChanged: (v) => setState(() { selectedCenter = v; selectedVillage = null; }),
                            itemHeight: 40,
                            menuMaxHeight: 300,
                            menuBorderRadius: BorderRadius.circular(Dimensions.radiusL),
                            textDirection: TextDirection.rtl,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(Dimensions.textFieldRadius)),
                              isDense: true,
                              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                              contentPadding: EdgeInsetsDirectional.only(
                                end: Dimensions.textFieldPadding, start: Dimensions.textFieldPadding * .6, top: 12, bottom: 12,
                              ),
                            ),
                          ),

                          SizedBox(height: Dimensions.sizedBoxH24),

                          AnimatedDropdownFormField<String>(
                            value: (villages.contains(selectedVillage ?? '') ? selectedVillage : null),
                            validator: (v) => v == null ? "اختر المنطقة" : null,
                            hintText: "اختر المنطقة",
                            items: villages,
                            itemBuilder: (val) => Text(val, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis),
                            onChanged: (v) => setState(() => selectedVillage = v),
                            itemHeight: 40,
                            menuMaxHeight: 300,
                            menuBorderRadius: BorderRadius.circular(Dimensions.radiusL),
                            textDirection: TextDirection.rtl,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(Dimensions.textFieldRadius)),
                              isDense: true,
                              suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                              contentPadding: EdgeInsetsDirectional.only(
                                end: Dimensions.textFieldPadding, start: Dimensions.textFieldPadding * .6, top: 12, bottom: 12,
                              ),
                            ),
                          ),

                          SizedBox(height: Dimensions.sizedBoxH24),
                          const SizedBox(height: 8),
                          _buildLastDonatePicker(),

                          SizedBox(height: Dimensions.sizedBoxH24),

                          CustomButton(
                            onPressed: _createAccount,
                            child: Text("حفظ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: Dimensions.fontLarge)),
                          ),

                          SizedBox(height: Dimensions.sizedBoxH16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}