import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hayah/presentation/Auth/signup_page2.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';
import 'login_page.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _secondNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  final _supabase = Supabase.instance.client;

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final response = await _supabase.auth.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (response.user != null) {
          final userId = response.user!.id;

          final uuidRegex = RegExp(
              r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
          if (userId.isEmpty || userId == 'uid' || !uuidRegex.hasMatch(userId)) {
            throw Exception('معرف المستخدم غير صالح - يرجى المحاولة مرة أخرى');
          }

          await Future.delayed(const Duration(milliseconds: 500));

          final currentUser = _supabase.auth.currentUser;
          if (currentUser == null || currentUser.id != userId) {
            throw Exception('فشل في إنشاء الجلسة - يرجى المحاولة مرة أخرى');
          }

          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserDataScreen(
                  firstName: _firstNameController.text.trim(),
                  secondName: _secondNameController.text.trim(),
                  email: _emailController.text.trim(),
                  password: _passwordController.text.trim(),
                  userId: userId,
                ),
              ),
            );
          }
        } else {
          throw Exception('فشل إنشاء الحساب');
        }
      } catch (e) {
        print('❌ Error: $e'); // يظهر فقط في الكونسول للتتبع

        String userFriendlyMessage = 'حدث خطأ غير متوقع. حاول مرة أخرى لاحقًا.';
        final error = e.toString().toLowerCase();

        if (error.contains('network') || error.contains('socketexception')) {
          userFriendlyMessage = 'تأكد من اتصالك بالإنترنت.';
        } else if (error.contains('user already registered') ||
            error.contains('duplicate') ||
            error.contains('unique')) {
          userFriendlyMessage = 'هذا البريد الإلكتروني مسجل بالفعل.';
        } else if (error.contains('invalid email')) {
          userFriendlyMessage = 'صيغة البريد الإلكتروني غير صحيحة.';
        } else if (error.contains('auth')) {
          userFriendlyMessage = 'حدث خطأ في نظام المصادقة. حاول مجددًا.';
        } else if (error.contains('timeout')) {
          userFriendlyMessage = 'انتهت مهلة الاتصال. تحقق من الإنترنت.';
        } else if (error.contains('password')) {
          userFriendlyMessage = 'كلمة المرور ضعيفة أو غير صالحة.';
        }

        if (mounted) {
          AnimatedToast.show(
            context,
            message: userFriendlyMessage,
            type: ToastType.error,
          );
        }
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  String? validateName(value) {
    if (value == null || value.isEmpty) return 'الرجاء إدخال الاسم';
    return null;
  }

  String? validateEmail(value) {
    if (value == null || value.trim().isEmpty) return 'الرجاء إدخال البريد الإلكتروني';
    final email = value.trim();
    final emailRegex = RegExp(
        r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z]{2,})+$");
    if (!emailRegex.hasMatch(email)) return 'صيغة البريد الإلكتروني غير صحيحة';
    return null;
  }

  String? validatePassword(value, {int minLength = 8}) {
    if (value == null || value.isEmpty) return 'الرجاء إدخال كلمة المرور';
    if (value.length < minLength) return 'كلمة المرور يجب أن تكون على الأقل $minLength أحرف';

    final upper = RegExp(r'[A-Z]');
    final digit = RegExp(r'\d');

    if (!upper.hasMatch(value)) return 'كلمة المرور يجب أن تحتوي على حرف كبير واحد على الأقل';
    if (!digit.hasMatch(value)) return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
    return null;
  }

  String? validateConfirmPassword(value) {
    if (value == null || value.isEmpty) return 'الرجاء إدخال تأكيد كلمة المرور';
    if (value != _passwordController.text) return 'كلمة المرور غير متطابقة';
    return null;
  }

  @override
  void dispose() {
    _emailController.dispose();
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: Dimensions.spaceS),
                  Image.asset(
                    'Assets/Icon/bloodicon.png',
                    height: Dimensions.containerSS,
                    fit: BoxFit.contain,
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
                          Text(
                            "إنشاء حساب",
                            style: TextStyle(
                              fontSize: Dimensions.fontBigTitle,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
                                  validator: validateName,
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
                                  validator: validateName,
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
                            validator: validateEmail,
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),
                          SizedBox(height: Dimensions.spaceL),
                          CustomTextFormField(
                            controller: _passwordController,
                            labelText: "كلمة المرور",
                            hintText: "Example123##",
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            keyboardType: TextInputType.text,
                            validator: validatePassword,
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),
                          SizedBox(height: Dimensions.spaceL),
                          CustomTextFormField(
                            controller: _confirmPasswordController,
                            labelText: "تأكيد كلمة المرور",
                            prefixIcon: Icons.lock_outline,
                            isPassword: true,
                            keyboardType: TextInputType.visiblePassword,
                            validator: validateConfirmPassword,
                            hintText: 'Example123##',
                            height: Dimensions.textFieldHeight,
                            borderRadius: Dimensions.textFieldRadius,
                            padding: Dimensions.textFieldPadding,
                            fontSize: Dimensions.textFieldFontSize,
                          ),
                          SizedBox(height: Dimensions.spaceL),
                          CustomButton(
                            onPressed: _isLoading ? () {} : _signUp,
                            child: Text(
                              _isLoading ? "يرجى الانتظار..." : "إنشاء حساب",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: Dimensions.fontMedium,
                              ),
                            ),
                          ),
                          SizedBox(height: Dimensions.spaceL),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(Dimensions.spaceL),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "لديك حساب بالفعل؟",
                          style: TextStyle(
                            color: CustomColors.white,
                            fontSize: Dimensions.fontRegular,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          child: Text(
                            "تسجيل الدخول",
                            style: TextStyle(
                              color: CustomColors.clotted,
                              fontSize: Dimensions.fontRegular,
                            ),
                          ),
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