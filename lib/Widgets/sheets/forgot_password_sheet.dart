import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/error_mapper.dart';
import '../../Widgets/custom_text_form_field.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/Dialogs/app_dialog.dart';
import '../../core/app_dialog_core.dart';

class ForgotPasswordSheet {
  const ForgotPasswordSheet._();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _ForgotPasswordSheetContent(),
    );
  }
}

class _ForgotPasswordSheetContent extends StatefulWidget {
  const _ForgotPasswordSheetContent();

  @override
  State<_ForgotPasswordSheetContent> createState() => _ForgotPasswordSheetContentState();
}

class _ForgotPasswordSheetContentState extends State<_ForgotPasswordSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _supabase = Supabase.instance.client;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) {
      AnimatedToast.show(
        context,
        message: 'من فضلك أدخل بريد إلكتروني صالح',
        type: ToastType.warning,
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final email = _emailController.text.trim();
      
      // استخدام redirectTo الصحيح للـ deep link
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: 'hayah://auth-callback',
      );

      if (!mounted) return;

      // إغلاق الـ Bottom Sheet أولاً
      Navigator.of(context).pop();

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
    } on AuthException catch (e) {
      if (!mounted) return;
      
      Navigator.of(context).pop();
      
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
      
      Navigator.of(context).pop();
      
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

  void _onCancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .95),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Dimensions.screenPadding,
                Dimensions.sizedBoxH16,
                Dimensions.screenPadding,
                MediaQuery.of(context).viewInsets.bottom + Dimensions.sizedBoxH16,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _Handle(),
                    SizedBox(height: Dimensions.sizedBoxH16),
                    const _Header(),
                    SizedBox(height: Dimensions.sizedBoxH24),
                    CustomTextFormField(
                      controller: _emailController,
                      labelText: 'البريد الإلكتروني',
                      hintText: 'example@gmail.com',
                      prefixIcon: Icons.email_outlined,
                      isPassword: false,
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
                      height: Dimensions.textFieldHeight,
                      borderRadius: Dimensions.textFieldRadius,
                      padding: Dimensions.textFieldPadding,
                      fontSize: Dimensions.textFieldFontSize,
                    ),
                    SizedBox(height: Dimensions.sizedBoxH24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _loading ? null : _onCancel,
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: Dimensions.sizedBoxH16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                              ),
                              side: BorderSide(color: Colors.grey.shade400, width: 1.5),
                            ),
                            child: Text(
                              'إلغاء',
                              style: TextStyle(
                                fontSize: Dimensions.fontMedium,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: Dimensions.sizedBoxW16),
                        Expanded(
                          child: CustomButton(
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
                                    'إرسال رابط إعادة التعيين',
                                    style: TextStyle(
                                      fontSize: Dimensions.fontMedium,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimensions.sizedBoxH8),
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

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.lock_reset, color: CustomColors.COLOR_PRIMARY, size: 34),
        SizedBox(height: Dimensions.sizedBoxH8),
        Text(
          'نسيت كلمة المرور؟',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: Dimensions.fontLarge,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: Dimensions.sizedBoxH4),
        Text(
          'أدخل بريدك الإلكتروني لإرسال رابط إعادة التعيين',
          style: TextStyle(
            fontSize: Dimensions.fontSmall,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

