import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hayah/Widgets/quran_verse_banner.dart';
import 'package:hayah/presentation/Auth/signup_page1.dart';
import 'package:lottie/lottie.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/error_mapper.dart';
import '../../Widgets/Dialogs/app_dialog.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/Dialogs/failure_dialog.dart';
import '../../Widgets/gradiant_scaffold.dart';
import '../../Widgets/Dialogs/exit_dialog.dart';
import '../../Widgets/Dialogs/welcome_dialog.dart';
import '../../core/app_transition.dart';
import '../Screens/main_layout.dart';
import '../../Services/auth_services.dart';
import 'forgetPassword_page.dart';
import 'signup_page2.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      AnimatedToast.show(context, message: 'تحقق من صحة البريد وكلمة المرور.', type: ToastType.warning);
      return;
    }

    if (_isLoading) return; // منع الضغط المتكرر

    setState(() => _isLoading = true);

    try {
      final userData = await _authService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (userData == null) {
        final pendingUser = Supabase.instance.client.auth.currentUser;
        if (pendingUser != null && mounted) {
          Navigator.push(
            context,
            appPageRoute(
              UserDataScreen(
                firstName: '',
                secondName: '',
                email: pendingUser.email ?? _emailController.text.trim(),
                password: '',
                userId: pendingUser.id,
              ),
              transition: AppTransition.slideUp,
            ),
          );
          return;
        }
        throw Exception("بيانات تسجيل الدخول غير صحيحة");
      }

      if (!mounted) return;
      AnimatedToast.show(context, message: '✅ تم تسجيل الدخول بنجاح.', type: ToastType.success);

      Navigator.pushReplacement(
        context,
        appPageRoute(const MainLayout(), transition: AppTransition.scaleFade),
      );
    } catch (e) {
      if (!mounted) return;
      
      // التحقق من الاتصال بالإنترنت
      final errorMessage = e.toString().toLowerCase();
      final isNetworkError = errorMessage.contains('network') || 
                            errorMessage.contains('internet') ||
                            errorMessage.contains('connection') ||
                            errorMessage.contains('timeout');

      AnimatedToast.show(
        context, 
        message: isNetworkError ? 'تأكد من الإنترنت وجرب تاني' : friendlyError(e), 
        type: ToastType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  Future<bool> _onWillPop() async {
    final canPop = Navigator.canPop(context);
    if (canPop) return true;

    // بدل CustomExitDialog -> استخدم الدالة الجاهزة
    final result = await showExitDialog(
      context,
      title: 'تأكيد الخروج',
      message: 'هل أنت متأكد أنك تريد الخروج من التطبيق؟',
    );

    // نخلي النتيجة Boolean زي ما كان قبل كده
    return result == DialogResult.confirmed;
  }
  @override
  void dispose() { _emailController.dispose(); _passwordController.dispose(); super.dispose(); }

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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: Dimensions.spaceM),
                    Hero(
                      tag: 'app.logo',
                      child: SizedBox(
                        width: Dimensions.containerS,
                        height: Dimensions.containerS,
                        child: RepaintBoundary(child: Lottie.asset(
                          'assets/animations/blood_drop.json',
                          fit: BoxFit.contain,
                          repeat: true,
                          frameRate: FrameRate.max,
                        )),
                      ),
                    ),
                      SizedBox(height: Dimensions.spaceM),
                    BloodDynamicGradientTextCard(),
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
                            Text("تسجيل الدخول",
                              style: TextStyle(
                                color: CustomColors.COLOR_TEXT_PRIMARY,
                                fontSize: Dimensions.fontBigTitle,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Dimensions.spaceL),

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
                                if (value == null || value.isEmpty) return 'أدخل البريد الإلكتروني';
                                if (!value.contains('@')) return 'يرجى إدخال بريد إلكتروني صالح';
                                return null;
                              },
                            ),

                            SizedBox(height: Dimensions.spaceM),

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
                                if (value == null) return "أدخل كلمة المرور";
                                if (value.length < 8) return 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';
                                return null;
                              },
                            ),

                            SizedBox(height: Dimensions.spaceXXS),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    appPageRoute(const ForgetPasswordPage(), transition: AppTransition.slideRight),
                                  );
                                },
                                child: Text("هل نسيت كلمة المرور؟",
                                    style: TextStyle(color: CustomColors.COLOR_SECONDARY, fontSize: Dimensions.fontSmall)),
                              ),
                            ),

                            CustomButton(
                              onPressed: _isLoading ? () {} : _login,
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text("تسجيل الدخول",
                                      style: TextStyle(
                                        color: CustomColors.COLOR_BLACK,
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
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("ليس لديك حساب؟",
                              style: TextStyle(color: CustomColors.COLOR_WHITE, fontSize: Dimensions.fontRegular)),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                appPageRoute(const SignUpScreen(), transition: AppTransition.slideUp),
                              );
                            },
                            child: Text("سجّل الآن",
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
      ),
    );
  }
}