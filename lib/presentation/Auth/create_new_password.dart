import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';

class CreateNewPasswordPage extends StatefulWidget {
  final String email;
  final String accessToken;

  const CreateNewPasswordPage({
    super.key,
    required this.email,
    required this.accessToken,
  });

  @override
  State<CreateNewPasswordPage> createState() => _CreateNewPasswordPageState();
}

class _CreateNewPasswordPageState extends State<CreateNewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final supabase = Supabase.instance.client;
  bool _loading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final newPassword = _passwordController.text.trim();

      await supabase.auth.setSession(widget.accessToken);

      final response = await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      if (response.user == null) {
        throw const AuthException('تعذر تحديث كلمة المرور');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ تم تغيير كلمة المرور بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.popUntil(context, (route) => route.isFirst);
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ خطأ: ${e.message}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء تغيير كلمة المرور: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: Form(
        key: _formKey,
        child: Padding(
          padding: EdgeInsets.all(Dimensions.screenPadding),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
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
                        Text(
                          "Create New Password",
                          style: TextStyle(
                            fontSize: Dimensions.fontBigTitle,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomTextFormField(
                          controller: _passwordController,
                          labelText: 'New Password',
                          hintText: 'Enter new password',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          keyboardType: TextInputType.visiblePassword,
                          height: Dimensions.textFieldHeight,
                          borderRadius: Dimensions.textFieldRadius,
                          padding: Dimensions.textFieldPadding,
                          fontSize: Dimensions.textFieldFontSize,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter your new password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: Dimensions.sizedBoxH16),
                        CustomTextFormField(
                          controller: _confirmController,
                          labelText: 'Confirm Password',
                          hintText: 'Re-enter password',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          keyboardType: TextInputType.visiblePassword,
                          height: Dimensions.textFieldHeight,
                          borderRadius: Dimensions.textFieldRadius,
                          padding: Dimensions.textFieldPadding,
                          fontSize: Dimensions.textFieldFontSize,
                          validator: (value) {
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomButton(
                          onPressed: _resetPassword,
                          child: _loading
                              ? const CircularProgressIndicator()
                              : Text(
                            "Save Password",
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