import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/error_mapper.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';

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
      AnimatedToast.show(context, message: 'من فضلك أدخل بريد إلكتروني صالح.', type: ToastType.warning);
      return;
    }

    setState(() => _loading = true);
    try {
      final email = _emailController.text.trim();
      await supabase.auth.resetPasswordForEmail(email, redirectTo: 'io.supabase.hayah://reset-password');

      if (!mounted) return;
      AnimatedToast.show(
        context,
        message: '📧 تم إرسال رابط إعادة تعيين كلمة المرور إلى $email',
        type: ToastType.success,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      AnimatedToast.show(context, message: friendlyError(e), type: ToastType.error);
    } catch (e) {
      if (!mounted) return;
      AnimatedToast.show(context, message: friendlyError(e), type: ToastType.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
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
                    color: Colors.white.withOpacity(.7),
                    borderRadius: BorderRadius.circular(Dimensions.radiusL),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(Dimensions.screenPadding),
                    child: Column(
                      children: [
                        Text("نسيت كلمة المرور",
                            style: TextStyle(fontSize: Dimensions.fontBigTitle, fontWeight: FontWeight.bold)),
                        SizedBox(height: Dimensions.sizedBoxH8),
                        Text("أدخل بريدك الإلكتروني لإعادة تعيين كلمة المرور.",
                            textAlign: TextAlign.center, style: TextStyle(fontSize: Dimensions.fontRegular)),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomTextFormField(
                          height: Dimensions.textFieldHeight,
                          borderRadius: Dimensions.textFieldRadius,
                          padding: Dimensions.textFieldPadding,
                          fontSize: Dimensions.textFieldFontSize,
                          controller: _emailController,
                          labelText: 'البريد الإلكتروني',
                          hintText: 'example@email.com',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'من فضلك أدخل البريد الإلكتروني';
                            if (!value.contains('@')) return 'يرجى إدخال بريد إلكتروني صالح';
                            return null;
                          },
                          isPassword: false,
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomButton(
                          onPressed: _sendResetEmail,
                          child: _loading
                              ? const CircularProgressIndicator()
                              : Text("إرسال الرابط",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: Dimensions.fontLarge)),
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
    );
  }
}