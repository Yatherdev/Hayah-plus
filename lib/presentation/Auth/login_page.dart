import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hayah/presentation/Auth/signup_page1.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/Dialogs/failure_dialog_widget.dart';
import '../../Widgets/gradiant_scaffold.dart';
import '../../Widgets/login_button.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/Dialogs/thanks_dialog_widget.dart';
import '../Screens/main_layout.dart';
import 'forgetpassword_page.dart';
import '../../Services/auth_services.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService(); // ✅ استخدمنا AuthService بدل FirebaseAuth

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      try {
        final userData = await _authService.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        if (userData != null && mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const ThanksDialog(),
          );

          await Future.delayed(const Duration(seconds: 5));
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainLayout()),
          );
        } else {
          throw Exception("بيانات تسجيل الدخول غير صحيحة");
        }
      } catch (e) {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => FailureDialog(),
          );
        }
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) Navigator.pop(context);
      }
    }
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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: GradientScaffold(
        body: Form(
          key: _formKey,
          child: Padding(
            padding: EdgeInsets.all(Dimensions.screenPadding),
            child: SingleChildScrollView(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: Dimensions.spaceM),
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
                              "تسجيل الدخول",
                              style: TextStyle(
                                fontSize: Dimensions.fontBigTitle,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Dimensions.spaceL),

                            /// البريد الإلكتروني
                            CustomTextFormField(
                              controller: _emailController,
                              labelText: 'البريد الإلكتروني',
                              hintText: 'example@gmail.com',
                              prefixIcon: Icons.email_outlined,
                              isPassword: false,
                              keyboardType: TextInputType.emailAddress,
                              height: Dimensions.textFieldHeight,
                              borderRadius: Dimensions.textFieldRadius,
                              padding: Dimensions.textFieldPadding,
                              fontSize: Dimensions.textFieldFontSize,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'أدخل البريد الإلكتروني';
                                }
                                if (!value.contains('@')) {
                                  return 'يرجى إدخال بريد إلكتروني صالح';
                                }
                                return null;
                              },
                            ),

                            SizedBox(height: Dimensions.spaceM),

                            /// كلمة المرور
                            CustomTextFormField(
                              controller: _passwordController,
                              labelText: "كلمة المرور",
                              hintText: "example123##",
                              prefixIcon: Icons.lock_outline,
                              isPassword: true,
                              keyboardType: TextInputType.visiblePassword,
                              height: Dimensions.textFieldHeight,
                              borderRadius: Dimensions.textFieldRadius,
                              padding: Dimensions.textFieldPadding,
                              fontSize: Dimensions.textFieldFontSize,
                              validator: (value) {
                                if (value == null) {
                                  return "أدخل كلمة المرور";
                                }
                                if (value.length < 8) {
                                  return 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';
                                }
                                return null;
                              },
                            ),

                            SizedBox(height: Dimensions.spaceXXS),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      ForgetPasswordPage(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "هل نسيت كلمة المرور؟",
                                  style: TextStyle(
                                    color: CustomColors.darkRed,
                                    fontSize: Dimensions.fontSmall,
                                  ),
                                ),
                              ),
                            ),

                            CustomButton(
                              onPressed: _login,
                              child: Text(
                                "تسجيل الدخول",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: Dimensions.fontMedium,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.all(Dimensions.spaceS),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "ليس لديك حساب؟",
                            style: TextStyle(
                              color: CustomColors.white,
                              fontSize: Dimensions.fontRegular,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignUpScreen(),
                                ),
                              );
                            },
                            child: Text(
                              "سجّل الآن",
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
      ),
    );
  }
}