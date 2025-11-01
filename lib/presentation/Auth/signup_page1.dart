// lib/presentation/Auth/signup_page1.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hayah/presentation/Auth/signup_page2.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/error_mapper.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';
import '../../core/app_transition.dart';
import '../../data/location_loader.dart';
import '../Auth/login_page.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _secondNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController(); // ← جديد
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  final _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> _preflightLoadLocationOrToast() async {
    try {
      final rawData = await LocationLoader.loadLocationData().timeout(
        const Duration(seconds: 12),
        onTimeout: () => throw TimeoutException('انتهت مهلة تحميل بيانات المناطق'),
      );
      final Map<String, dynamic> transformed = {};
      if (rawData.containsKey('المحافظات')) {
        for (var govObj in rawData['المحافظات'] as List<dynamic>) {
          final govName = govObj['المحافظة'] as String;
          transformed[govName] = {'المراكز': govObj['المراكز'] as List<dynamic>};
        }
      }
      return transformed;
    } catch (e) {
      if (mounted) {
        AnimatedToast.show(context, message: friendlyError(e), type: ToastType.error);
      }
      return null;
    }
  }

  String? _validateName(value) => (value == null || value.isEmpty) ? 'الرجاء إدخال الاسم' : null;

  String? _validateEmail(value) {
    if (value == null || value.trim().isEmpty) return 'الرجاء إدخال البريد الإلكتروني';
    final email = value.trim();
    final emailRegex = RegExp(r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z]{2,})+$");
    if (!emailRegex.hasMatch(email)) return 'صيغة البريد الإلكتروني غير صحيحة';
    return null;
  }

  String? _validatePhone(value) {
    if (value == null || value.trim().isEmpty) return 'الرجاء إدخال رقم الهاتف';
    final phone = value.trim();
    final egyptPhoneRegex = RegExp(r'^(?:\+201|01)[0-2,5]{1}[0-9]{8}$');
    if (!egyptPhoneRegex.hasMatch(phone)) return 'الرجاء إدخال رقم صحيح';
    return null;
  }

  String? _validatePassword(value, {int minLength = 8}) {
    if (value == null || value.isEmpty) return 'الرجاء إدخال كلمة المرور';
    if (value.length < minLength) return 'كلمة المرور يجب أن تكون على الأقل $minLength أحرف';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'كلمة المرور يجب أن تحتوي على حرف كبير واحد على الأقل';
    if (!RegExp(r'\d').hasMatch(value)) return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
    return null;
  }

  String? _validateConfirmPassword(value) {
    if (value == null || value.isEmpty) return 'الرجاء إدخال تأكيد كلمة المرور';
    if (value != _passwordController.text) return 'كلمة المرور غير متطابقة';
    return null;
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      AnimatedToast.show(context, message: 'تحقق من صحة البيانات أولاً.', type: ToastType.warning);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final preloaded = await _preflightLoadLocationOrToast();
      if (preloaded == null) { setState(() => _isLoading = false); return; }

      final response = await _supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (response.user == null) throw Exception('فشل إنشاء الحساب');

      final userId = response.user!.id;
      final uuidRegex = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
      if (userId.isEmpty || userId == 'uid' || !uuidRegex.hasMatch(userId)) {
        throw Exception('معرف المستخدم غير صالح - يرجى المحاولة مرة أخرى');
      }

      await Future.delayed(const Duration(milliseconds: 300));
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null || currentUser.id != userId) {
        throw Exception('فشل في إنشاء الجلسة - يرجى المحاولة مرة أخرى');
      }

      if (!mounted) return;
      AnimatedToast.show(context, message: '🎉 تم إنشاء الحساب بنجاح.', type: ToastType.success);

      Navigator.of(context).push(
        appPageRoute(
          UserDataScreen(
            firstName: _firstNameController.text.trim(),
            secondName: _secondNameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
            userId: userId,
            phone: _phoneController.text.trim(), // ← نمرّر الرقم
            preloadedLocationData: preloaded,
          ),
          transition: AppTransition.slideUp,
        ),
      );
    } catch (e) {
      if (mounted) AnimatedToast.show(context, message: friendlyError(e), type: ToastType.error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _secondNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.all(Dimensions.screenPadding),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: Dimensions.spaceS),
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
                  SizedBox(height: Dimensions.spaceM),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.7),
                      borderRadius: BorderRadius.circular(Dimensions.radiusL),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(Dimensions.spaceS),
                      child: Column(
                        children: [
                          Text("إنشاء حساب",
                              style: TextStyle(fontSize: Dimensions.fontBigTitle, fontWeight: FontWeight.bold,color: CustomColors.COLOR_BLACK)),
                          SizedBox(height: Dimensions.spaceM),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: Dimensions.containerM,
                                child: CustomTextFormField(
                                  controller: _firstNameController,
                                  labelText: 'الاسم الأول',
                                  hintText: 'أحمد',
                                  prefixIcon: Icons.person,
                                  isPassword: false,
                                  keyboardType: TextInputType.name,
                                  validator: _validateName,
                                  height: Dimensions.textFieldHeight,
                                  borderRadius: Dimensions.textFieldRadius,
                                  padding: Dimensions.textFieldPadding,
                                  fontSize: Dimensions.textFieldFontSize,
                                ),
                              ),
                              SizedBox(
                                width: Dimensions.containerM,
                                child: CustomTextFormField(
                                  controller: _secondNameController,
                                  labelText: 'الاسم الثاني',
                                  hintText: 'ياسر',
                                  prefixIcon: Icons.person,
                                  isPassword: false,
                                  keyboardType: TextInputType.name,
                                  validator: _validateName,
                                  height: Dimensions.textFieldHeight,
                                  borderRadius: Dimensions.textFieldRadius,
                                  padding: Dimensions.textFieldPadding,
                                  fontSize: Dimensions.textFieldFontSize,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Dimensions.spaceM),

                          CustomTextFormField(
                            controller: _emailController,
                            labelText: 'البريد الإلكتروني',
                            hintText: 'example@gmail.com',
                            prefixIcon: Icons.email_outlined,
                            isPassword: false,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),

                          SizedBox(height: Dimensions.spaceM),

                          // رقم الهاتف تحت الإيميل
                          CustomTextFormField(
                            controller: _phoneController,
                            labelText: 'رقم الهاتف',
                            hintText: '01012345678',
                            prefixIcon: Icons.phone,
                            isPassword: false,
                            keyboardType: TextInputType.phone,
                            validator: _validatePhone,
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),

                          SizedBox(height: Dimensions.spaceM),

                          CustomTextFormField(
                            controller: _passwordController,
                            labelText: "كلمة المرور",
                            hintText: "Example123##",
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            keyboardType: TextInputType.text,
                            validator: _validatePassword,
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),
                          SizedBox(height: Dimensions.spaceM),
                          CustomTextFormField(
                            controller: _confirmPasswordController,
                            labelText: "تأكيد كلمة المرور",
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            keyboardType: TextInputType.visiblePassword,
                            validator: _validateConfirmPassword,
                            hintText: 'Example123##',
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),
                          SizedBox(height: Dimensions.spaceM),
                          CustomButton(
                            onPressed: _isLoading ? () {} : _signUp,
                            child: Text(
                              _isLoading ? "يرجى الانتظار..." : "إنشاء حساب",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: Dimensions.fontMedium),
                            ),
                          ),
                          SizedBox(height: Dimensions.spaceM),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(Dimensions.spaceL),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("لديك حساب بالفعل؟",
                            style: TextStyle(color: CustomColors.COLOR_WHITE, fontSize: Dimensions.fontRegular)),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              appPageRoute(const LoginScreen(), transition: AppTransition.slideRight),
                            );
                          },
                          child: Text("تسجيل الدخول",
                              style: TextStyle(color: CustomColors.COLOR_BLACK, fontSize: Dimensions.fontRegular)),
                        ),
                      ],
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