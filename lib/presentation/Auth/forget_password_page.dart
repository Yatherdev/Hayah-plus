import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/error_mapper.dart';
import '../../Utils/custom_color.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';
import '../../Widgets/Dialogs/app_dialog.dart';
import '../../core/app_dialog_core.dart';

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({super.key});
  @override
  State<ForgetPasswordPage> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final supabase = Supabase.instance.client;
  bool _loading = false;

  @override
  void dispose() { _emailController.dispose(); super.dispose(); }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) {
      AnimatedToast.show(
        context, 
        message: 'من فضلك أدخل بريد إلكتروني صالح.', 
        type: ToastType.warning,
      );
      return;
    }

    if (_loading) return; // منع الضغط المتكرر

    setState(() => _loading = true);

    try {
      final email = _emailController.text.trim();
      
      // استخدام redirectTo الصحيح للـ deep link
      await supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: 'hayah://auth-callback',
      );

      if (!mounted) return;

      // عرض AlertDialog بنجاح
      await showAppDialog(
        context,
        config: AppDialogConfig(
          variant: AppDialogVariant.success,
          title: 'تم الإرسال بنجاح',
          message: 'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني',
          icon: Icons.check_circle,
          iconColor: Colors.green,
        ),
      );

      // العودة لشاشة Login
      if (!mounted) return;
      Navigator.of(context).pop();
    } on AuthException catch (e) {
      if (!mounted) return;
      
      await showAppDialog(
        context,
        config: AppDialogConfig(
          variant: AppDialogVariant.failure,
          title: 'حدث خطأ',
          message: friendlyError(e),
          icon: Icons.error,
          iconColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      // التحقق من الاتصال بالإنترنت
      final errorMessage = e.toString().toLowerCase();
      final isNetworkError = errorMessage.contains('network') || 
                            errorMessage.contains('internet') ||
                            errorMessage.contains('connection') ||
                            errorMessage.contains('timeout');

      await showAppDialog(
        context,
        config: AppDialogConfig(
          variant: AppDialogVariant.failure,
          title: 'حدث خطأ',
          message: isNetworkError 
              ? 'تأكد من الإنترنت وجرب تاني'
              : friendlyError(e),
          icon: Icons.error,
          iconColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: GradientScaffold(
        body: Padding(
          padding: EdgeInsets.all(Dimensions.screenPadding),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                SizedBox(height: Dimensions.sizedBoxH32),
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
                SizedBox(height: Dimensions.sizedBoxH24),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .7),
                    borderRadius: BorderRadius.circular(Dimensions.radiusL),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(Dimensions.screenPadding),
                    child: Column(
                      children: [
                        Text(
                          "نسيت كلمة المرور",
                          style: TextStyle(
                            fontSize: Dimensions.fontBigTitle,
                            fontWeight: FontWeight.bold,
                            color: CustomColors.COLOR_TEXT_PRIMARY,
                          ),
                        ),
                        SizedBox(height: Dimensions.sizedBoxH8),
                        Text(
                          "أدخل بريدك الإلكتروني لإعادة تعيين كلمة المرور.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Dimensions.fontRegular,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomTextFormField(
                          height: Dimensions.textFieldHeight,
                          borderRadius: Dimensions.textFieldRadius,
                          padding: Dimensions.textFieldPadding,
                          fontSize: Dimensions.textFieldFontSize,
                          controller: _emailController,
                          labelText: 'البريد الإلكتروني',
                          hintText: 'example@gmail.com',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'من فضلك أدخل البريد الإلكتروني';
                            }
                            if (!value.contains('@') || !value.contains('.')) {
                              return 'يرجى إدخال بريد إلكتروني صالح';
                            }
                            return null;
                          },
                          isPassword: false,
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomButton(
                          onPressed: _loading ? () {} : _sendResetEmail,
                          child: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  "إرسال رابط إعادة التعيين",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: Dimensions.fontLarge,
                                    color: CustomColors.COLOR_BLACK,
                                  ),
                                ),
                        ),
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