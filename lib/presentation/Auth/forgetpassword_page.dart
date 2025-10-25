import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/dimentions.dart';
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
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final email = _emailController.text.trim();

      // ✅ إرسال إيميل إعادة التعيين من خلال Supabase
      await supabase.auth.resetPasswordForEmail(
        email,
        // لما المستخدم يضغط على اللينك هيعيد توجيهه للتطبيق أو صفحة معينة:
        redirectTo: 'io.supabase.hayah://reset-password', // عدّلها حسب الـ deeplink بتاعك
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('📧 تم إرسال رابط إعادة تعيين كلمة المرور إلى $email')),
      );
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ غير متوقع: $e')),
      );
    } finally {
      setState(() => _loading = false);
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
                Image.asset(
                  'Assets/Icon/bloodicon.png',
                  height: Dimensions.containerSS,
                  fit: BoxFit.contain,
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
                        Text(
                          "نسيت كلمة المرور",
                          style: TextStyle(
                            fontSize: Dimensions.fontBigTitle,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Dimensions.sizedBoxH16),
                        Text(
                          "أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: Dimensions.fontMedium),
                        ),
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
                            if (value == null || value.isEmpty) {
                              return 'من فضلك أدخل البريد الإلكتروني';
                            }
                            if (!value.contains('@')) {
                              return 'يرجى إدخال بريد إلكتروني صالح';
                            }
                            return null;
                          }, isPassword: false,
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomButton(
                          onPressed: _sendResetEmail,
                          child: _loading
                              ? const CircularProgressIndicator()
                              : Text(
                            "إرسال الرابط",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: Dimensions.fontLarge,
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
    );
  }
}