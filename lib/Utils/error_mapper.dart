String friendlyError(dynamic e) {
  final s = e.toString().toLowerCase();

  if (s.contains('socketexception') || s.contains('network')) {
    return 'تأكد من اتصالك بالإنترنت.';
  }

  if (s.contains('timeout') || s.contains('timeoutexception')) {
    return 'انتهت مهلة الاتصال. حاول لاحقًا.';
  }

  if (s.contains('user already registered') || s.contains('duplicate') || s.contains('unique')) {
    return 'هذا البريد مسجل بالفعل.';
  }

  if (s.contains('invalid email')) {
    return 'صيغة البريد الإلكتروني غير صحيحة.';
  }

  if (s.contains('password')) {
    return 'كلمة المرور ضعيفة أو غير صالحة.';
  }

  if (s.contains('auth')) {
    return 'حدث خطأ في نظام المصادقة. حاول مجددًا.';
  }

  if (s.contains('uuid') || s.contains('22p02')) {
    return 'معرّف المستخدم غير صالح، يرجى المحاولة مرة أخرى.';
  }

  if (s.contains('not found') || s.contains('no such')) {
    return 'العنصر المطلوب غير موجود.';
  }

  return 'حدث خطأ غير متوقع: ${e.toString()}';
}
