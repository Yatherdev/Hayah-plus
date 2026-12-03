import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/error_mapper.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/gradiant_scaffold.dart';
import '../../Widgets/Dialogs/app_dialog.dart';
import '../../core/app_dialog_core.dart';
import '../../core/app_transition.dart';
import '../Screens/main_layout.dart';

class CreateNewPasswordPage extends StatefulWidget {
  final String email;
  final String? authCode;
  final String? refreshToken;

  const CreateNewPasswordPage({
    super.key,
    required this.email,
    this.authCode,
    this.refreshToken,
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
    if (!_formKey.currentState!.validate()) {
      AnimatedToast.show(
        context,
        message: 'تحقق من صحة البيانات المدخلة',
        type: ToastType.warning,
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final newPassword = _passwordController.text.trim();

      // التحقق من تطابق كلمات المرور
      if (newPassword != _confirmController.text.trim()) {
        throw Exception('كلمات المرور غير متطابقة');
      }

      // التحقق من قوة كلمة المرور
      if (newPassword.length < 8) {
        throw Exception('كلمة المرور يجب أن تكون 8 أحرف على الأقل');
      }

      final code = widget.authCode;
      final refreshToken = widget.refreshToken;
      if (code != null && code.isNotEmpty) {
        await supabase.auth.exchangeCodeForSession(code);
      } else if (refreshToken != null && refreshToken.isNotEmpty) {
        await supabase.auth.setSession(refreshToken);
      } else if (supabase.auth.currentSession == null) {
        throw AuthException('رابط استعادة كلمة المرور غير صالح أو منتهي');
      }

      // تحديث كلمة المرور
      final response = await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      if (response.user == null) {
        throw Exception('تعذر تحديث كلمة المرور');
      }

      if (!mounted) return;

      // عرض AlertDialog بنجاح
      await showAppDialog(
        context,
        config: AppDialogConfig(
          variant: AppDialogVariant.success,
          title: 'تم بنجاح',
          message: 'تم تغيير كلمة المرور بنجاح',
          icon: Icons.check_circle,
          iconColor: Colors.green,
        ),
      );

      // الانتقال إلى MainLayout
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        appPageRoute(const MainLayout(), transition: AppTransition.fade),
        (route) => false,
      );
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
                          "تغيير كلمة المرور",
                          style: TextStyle(
                            fontSize: Dimensions.fontBigTitle,
                            fontWeight: FontWeight.bold,
                            color: CustomColors.COLOR_TEXT_PRIMARY,
                          ),
                        ),
                        SizedBox(height: Dimensions.sizedBoxH8),
                        Text(
                          "أدخل كلمة المرور الجديدة",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Dimensions.fontRegular,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomTextFormField(
                          controller: _passwordController,
                          labelText: 'كلمة المرور الجديدة',
                          hintText: 'Example123##',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          keyboardType: TextInputType.visiblePassword,
                          height: Dimensions.textFieldHeight,
                          borderRadius: Dimensions.textFieldRadius,
                          padding: Dimensions.textFieldPadding,
                          fontSize: Dimensions.textFieldFontSize,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'أدخل كلمة المرور الجديدة';
                            }
                            if (value.length < 8) {
                              return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
                            }
                            if (!RegExp(r'[A-Z]').hasMatch(value)) {
                              return 'كلمة المرور يجب أن تحتوي على حرف كبير واحد على الأقل';
                            }
                            if (!RegExp(r'\d').hasMatch(value)) {
                              return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: Dimensions.sizedBoxH16),
                        CustomTextFormField(
                          controller: _confirmController,
                          labelText: 'تأكيد كلمة المرور',
                          hintText: 'Example123##',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          keyboardType: TextInputType.visiblePassword,
                          height: Dimensions.textFieldHeight,
                          borderRadius: Dimensions.textFieldRadius,
                          padding: Dimensions.textFieldPadding,
                          fontSize: Dimensions.textFieldFontSize,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'أدخل تأكيد كلمة المرور';
                            }
                            if (value != _passwordController.text) {
                              return 'كلمة المرور غير متطابقة';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: Dimensions.sizedBoxH24),
                        CustomButton(
                          onPressed: _loading ? () {} : _resetPassword,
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
                                  "تغيير كلمة المرور",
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