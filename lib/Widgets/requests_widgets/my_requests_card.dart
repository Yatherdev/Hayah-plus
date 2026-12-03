import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../Model/requests_model.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../presentation/Screens/need_detail_page.dart';

/// كارت الاحتياج — كارت واحد لكل "حاجة" (need) مهما كان عدد المتبرعين.
/// الضغط عليه يفتح صفحة فيها كل المتبرعين وحالات طلباتهم.
class MyRequestCard extends StatelessWidget {
  /// كل طلبات نفس الاحتياج (مجمّعة في الصفحة)
  final List<RequestModel> requests;

  const MyRequestCard({super.key, required this.requests});

  /// المفتاح الموحّد للاحتياج: need_id لو موجود.
  /// للطلبات القديمة (need_id = null) بنجمّعهم بالمفتاح الطبيعي
  /// (نفس المريض + مستشفى + فصيلة + عدد أكياس) — نفس قاعدة الـ RPC.
  static String needKeyOf(RequestModel r) {
    if (r.needId != null && r.needId!.isNotEmpty) return r.needId!;
    return 'need|${r.patientName}|${r.hospitalName}|'
        '${r.bloodType}|${r.bagsCount}';
  }

  static String codeOf(RequestModel r) {
    final raw = needKeyOf(r);
    final clean = raw.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    if (clean.length >= 8) return clean.substring(clean.length - 8);
    return clean;
  }

  RequestModel get _rep {
    // الممثل: الأحدث timestamp — مصدر بيانات الهيدر
    return requests.reduce((a, b) =>
        a.timestamp.isAfter(b.timestamp) ? a : b);
  }

  int get _acceptedCount =>
      requests.where((r) => r.status == 'accepted').length;
  int get _pendingCount =>
      requests.where((r) => r.status == 'pending').length;

  /// حالة الاحتياج ككل
  _NeedStatus get _needStatus {
    final rep = _rep;
    if (rep.remainingBags <= 0 && rep.bagsCount > 0) {
      return _NeedStatus.completed;
    }
    if (_acceptedCount > 0) return _NeedStatus.inProgress;
    if (_pendingCount == 0 && requests.isNotEmpty) {
      return _NeedStatus.closed;
    }
    return _NeedStatus.waiting;
  }

  @override
  Widget build(BuildContext context) {
    final rep = _rep;
    final status = _needStatus;
    final progress = rep.bagsCount > 0
        ? (_acceptedCount / rep.bagsCount).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(bottom: Dimensions.spaceM),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NeedDetailPage(
                  needKey: needKeyOf(rep),
                  requests: requests,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            decoration: BoxDecoration(
              color: CustomColors.COLOR_WHITE,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: CustomColors.COLOR_PRIMARY.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  code: codeOf(rep),
                  status: status,
                  onShare: () => _share(context, rep),
                ),
                Padding(
                  padding: EdgeInsets.all(Dimensions.spaceM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // اسم المريض + المستشفى
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: CustomColors.GRADIENT_BUTTON,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: CustomColors.COLOR_PRIMARY
                                      .withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.bloodtype,
                              color: Colors.white,
                              size: Dimensions.iconL,
                            ),
                          ),
                          SizedBox(width: Dimensions.spaceS),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rep.patientName ?? rep.fromName,
                                  style: TextStyle(
                                    fontSize: Dimensions.fontMedium,
                                    fontWeight: FontWeight.w800,
                                    color: CustomColors.COLOR_TEXT_PRIMARY,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2),
                                Text(
                                  rep.hospitalName ?? 'بدون مستشفى',
                                  style: TextStyle(
                                    fontSize: Dimensions.fontSmall,
                                    color: CustomColors.COLOR_TEXT_SECONDARY,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // فصيلة الدم
                          _BloodBadge(bloodType: rep.bloodType),
                        ],
                      ),
                      SizedBox(height: Dimensions.spaceM),

                      // شريط التقدم: الأكياس المتبرع بها
                      _ProgressSection(
                        accepted: _acceptedCount,
                        total: rep.bagsCount,
                        remaining: rep.remainingBags,
                        progress: progress,
                        donorCount: requests.length,
                      ),

                      SizedBox(height: Dimensions.spaceS),

                      // سطر الحالة + سهم الدخول
                      Row(
                        children: [
                          Icon(
                            Icons.groups_2_outlined,
                            size: Dimensions.iconS,
                            color: CustomColors.COLOR_TEXT_SECONDARY,
                          ),
                          SizedBox(width: Dimensions.spaceXS),
                          Text(
                            '${requests.length} متبرع • $_pendingCount قيد الانتظار',
                            style: TextStyle(
                              fontSize: Dimensions.fontSmall,
                              fontWeight: FontWeight.w600,
                              color: CustomColors.COLOR_TEXT_SECONDARY,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Dimensions.spaceS,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: CustomColors.COLOR_NEUTRAL_LIGHT,
                              borderRadius:
                                  BorderRadius.circular(Dimensions.radiusM),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'التفاصيل',
                                  style: TextStyle(
                                    fontSize: Dimensions.fontSmall,
                                    fontWeight: FontWeight.w700,
                                    color: CustomColors.COLOR_PRIMARY,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_left,
                                  size: Dimensions.iconS,
                                  color: CustomColors.COLOR_PRIMARY,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fade(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }

  void _share(BuildContext context, RequestModel rep) {
    final text =
        'طلب تبرع بالدم — Hayah Plus\nكود الطلب: ${codeOf(rep)}\n'
        'فصيلة الدم: ${rep.bloodType}\nالمريض: ${rep.patientName ?? rep.fromName}';
    Clipboard.setData(ClipboardData(text: text));
    AnimatedToast.show(
      context,
      message: 'تم نسخ بيانات الطلب',
      type: ToastType.success,
    );
  }
}

enum _NeedStatus { waiting, inProgress, completed, closed }

class _Header extends StatelessWidget {
  final String code;
  final _NeedStatus status;
  final VoidCallback onShare;

  const _Header({
    required this.code,
    required this.status,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      _NeedStatus.completed => ('مكتمل', const Color(0xFF10B981)),
      _NeedStatus.inProgress => ('قيد التنفيذ', const Color(0xFF3B82F6)),
      _NeedStatus.closed => ('منتهي', const Color(0xFF6B7280)),
      _NeedStatus.waiting => ('قيد الانتظار', const Color(0xFFF59E0B)),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceM,
        vertical: Dimensions.spaceS,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8A0303), Color(0xFFCC0000), Color(0xFFE53935)],
        ),
      ),
      child: Row(
        children: [
          // كود الطلب — ستايل تذكرة
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.spaceS,
              vertical: Dimensions.spaceXS,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(Dimensions.radiusM),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.confirmation_number_outlined,
                    size: Dimensions.iconS, color: Colors.white),
                SizedBox(width: Dimensions.spaceXS),
                Text(
                  code,
                  style: TextStyle(
                    fontSize: Dimensions.fontMedium,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2.5,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // حالة الاحتياج
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.spaceS,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(Dimensions.radiusM),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontSmall,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: Dimensions.spaceXS),
          // مشاركة سريعة
          GestureDetector(
            onTap: onShare,
            child: Container(
              padding: EdgeInsets.all(Dimensions.spaceXS),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.share_outlined,
                  size: Dimensions.iconS, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _BloodBadge extends StatelessWidget {
  final String bloodType;
  const _BloodBadge({required this.bloodType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceS,
        vertical: Dimensions.spaceXS,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFDC2626), Color(0xFF7F1D1D)],
        ),
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDC2626).withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        bloodType,
        style: TextStyle(
          color: Colors.white,
          fontSize: Dimensions.fontMedium,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final int accepted;
  final int total;
  final int remaining;
  final double progress;
  final int donorCount;

  const _ProgressSection({
    required this.accepted,
    required this.total,
    required this.remaining,
    required this.progress,
    required this.donorCount,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = remaining <= 0 && total > 0;
    final barColor = isDone
        ? const Color(0xFF10B981)
        : CustomColors.COLOR_PRIMARY;

    return Container(
      padding: EdgeInsets.all(Dimensions.spaceS),
      decoration: BoxDecoration(
        color: CustomColors.COLOR_NEUTRAL_LIGHT,
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bloodtype,
                  size: Dimensions.iconS, color: barColor),
              SizedBox(width: Dimensions.spaceXS),
              Text(
                isDone
                    ? 'تم جمع كل الأكياس المطلوبة'
                    : 'تم جمع $accepted من $total أكياس',
                style: TextStyle(
                  fontSize: Dimensions.fontSmall,
                  fontWeight: FontWeight.w800,
                  color: isDone
                      ? const Color(0xFF065F46)
                      : CustomColors.COLOR_TEXT_PRIMARY,
                ),
              ),
              const Spacer(),
              if (!isDone)
                Text(
                  'المتبقي: $remaining',
                  style: TextStyle(
                    fontSize: Dimensions.fontSmall,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade800,
                  ),
                ),
            ],
          ),
          SizedBox(height: Dimensions.spaceXS),
          // شريط التقدم المتحرك
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation(barColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
