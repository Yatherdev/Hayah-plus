import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Provider/search_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../presentation/Screens/search_results_page.dart';
import '../../Widgets/requests_widgets/my_requests_card.dart';
import '../../Widgets/requests_widgets/request_status_utils.dart';

/// صفحة تفاصيل الاحتياج — بتعرض كل المتبرعين اللي اتبعت لهم طلب
/// وحالة كل طلب، مع تحديث لايف من الـ realtime stream.
class NeedDetailPage extends StatelessWidget {
  final String needKey;
  final List<RequestModel> requests;

  const NeedDetailPage({
    super.key,
    required this.needKey,
    required this.requests,
  });

  @override
  Widget build(BuildContext context) {
    final rep = requests.reduce((a, b) =>
        a.timestamp.isAfter(b.timestamp) ? a : b);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: CustomColors.COLOR_BACKGROUND,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(rep: rep, needKey: needKey),
              Expanded(
                child: Consumer<RequestProvider>(
                  builder: (context, prov, _) {
                    // فلترة لايف من الـ provider — لو الـ stream لسه
                    // ماوصلش نستخدم اللي اتبعت من الكارت
                    var group = prov.myRequests
                        .where((r) => MyRequestCard.needKeyOf(r) == needKey)
                        .toList();
                    if (group.isEmpty) group = requests;

                    if (group.isEmpty) {
                      return const _EmptyDonors();
                    }

                    // ترتيب: قيد الانتظار الأول (فيه إجراء)، بعدين المقبول، بعدين المرفوض
                    group.sort((a, b) {
                      int pri(RequestModel r) => switch (r.status) {
                            'pending' => 0,
                            'accepted' => 1,
                            _ => 2,
                          };
                      final c = pri(a).compareTo(pri(b));
                      return c != 0
                          ? c
                          : b.updatedAt.compareTo(a.updatedAt);
                    });

                    final accepted =
                        group.where((r) => r.status == 'accepted').length;

                    return ListView.builder(
                      padding: EdgeInsets.all(Dimensions.screenPadding),
                      itemCount: group.length + 1,
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return _SummaryHeader(
                            total: group.length,
                            accepted: accepted,
                            bagsCount: rep.bagsCount,
                            remaining: rep.remainingBags,
                          );
                        }
                        final req = group[i - 1];
                        return _DonorTile(
                          request: req,
                          index: i,
                        ).animate().fade(duration: 250.ms).slideX(
                              begin: -0.05,
                              end: 0,
                            );
                      },
                    );
                  },
                ),
              ),
              _BottomActions(rep: rep, needKey: needKey),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final RequestModel rep;
  final String needKey;

  const _TopBar({required this.rep, required this.needKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(Dimensions.screenPadding),
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceM,
        vertical: Dimensions.spaceM,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8A0303), Color(0xFFCC0000), Color(0xFFE53935)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: CustomColors.COLOR_PRIMARY.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.15),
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
                    color: Colors.white,
                    fontSize: Dimensions.fontLarge,
                    fontWeight: FontWeight.w900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Text(
                  '${rep.hospitalName ?? 'بدون مستشفى'} • ${rep.bloodType}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: Dimensions.fontSmall,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // كود كبير
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.spaceS,
              vertical: Dimensions.spaceXS,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(Dimensions.radiusM),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              MyRequestCard.codeOf(rep),
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontMedium,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final int total;
  final int accepted;
  final int bagsCount;
  final int remaining;

  const _SummaryHeader({
    required this.total,
    required this.accepted,
    required this.bagsCount,
    required this.remaining,
  });

  @override
  Widget build(BuildContext context) {
    final progress =
        bagsCount > 0 ? (accepted / bagsCount).clamp(0.0, 1.0) : 0.0;
    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.spaceM),
      padding: EdgeInsets.all(Dimensions.spaceM),
      decoration: BoxDecoration(
        color: CustomColors.COLOR_WHITE,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [Dimensions.softCardShadow],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _StatChip(
                icon: Icons.volunteer_activism,
                label: '$total متبرع',
                color: CustomColors.COLOR_PRIMARY,
              ),
              SizedBox(width: Dimensions.spaceS),
              _StatChip(
                icon: Icons.check_circle_outline,
                label: '$accepted تبرع',
                color: const Color(0xFF10B981),
              ),
              SizedBox(width: Dimensions.spaceS),
              _StatChip(
                icon: Icons.hourglass_top,
                label: '$remaining متبقي',
                color: Colors.orange.shade700,
              ),
            ],
          ),
          SizedBox(height: Dimensions.spaceS),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 10,
                backgroundColor: CustomColors.COLOR_NEUTRAL_LIGHT,
                valueColor: AlwaysStoppedAnimation(
                  remaining <= 0
                      ? const Color(0xFF10B981)
                      : CustomColors.COLOR_PRIMARY,
                ),
              ),
            ),
          ),
          SizedBox(height: Dimensions.spaceXS),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'تم جمع $accepted من $bagsCount أكياس',
              style: TextStyle(
                fontSize: Dimensions.fontSmall,
                fontWeight: FontWeight.w700,
                color: CustomColors.COLOR_TEXT_SECONDARY,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: Dimensions.spaceS),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: Dimensions.iconM),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: Dimensions.fontSmall,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonorTile extends StatelessWidget {
  final RequestModel request;
  final int index;

  const _DonorTile({required this.request, required this.index});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(request.status);
    final statusLabel = statusTextLabel(request.status);
    final icon = statusIcon(request.status);
    final name = request.toName.isNotEmpty
        ? request.toName
        : 'متبرع';
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join()
        : '؟';
    final location = [
      request.toGovernorate,
      request.toCenter,
    ].where((s) => s.isNotEmpty).join(' - ');

    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.spaceS),
      decoration: BoxDecoration(
        color: CustomColors.COLOR_WHITE,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [Dimensions.softCardShadow],
      ),
      child: Padding(
        padding: EdgeInsets.all(Dimensions.spaceM),
        child: Row(
          children: [
            // أفاتار بالأحرف الأولى
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.85),
                    color,
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
            SizedBox(width: Dimensions.spaceS),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: Dimensions.fontRegular,
                      fontWeight: FontWeight.w800,
                      color: CustomColors.COLOR_TEXT_PRIMARY,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (location.isNotEmpty) ...[
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.place_outlined,
                            size: Dimensions.iconXS,
                            color: CustomColors.COLOR_TEXT_SECONDARY),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            location,
                            style: TextStyle(
                              fontSize: Dimensions.fontSmall,
                              color: CustomColors.COLOR_TEXT_SECONDARY,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  SizedBox(height: 2),
                  Text(
                    formatUpdatedTime(request.updatedAt),
                    style: TextStyle(
                      fontSize: Dimensions.fontTiny,
                      color: CustomColors.COLOR_TEXT_SECONDARY,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: Dimensions.spaceXS),
            // شارة الحالة
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.spaceS,
                vertical: Dimensions.spaceXS,
              ),
              decoration: BoxDecoration(
                color: statusLightColor(request.status),
                borderRadius: BorderRadius.circular(Dimensions.radiusM),
                border: Border.all(
                  color: color.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon,
                      size: Dimensions.iconXS, color: color),
                  SizedBox(width: 4),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: Dimensions.fontTiny,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            // إلغاء الطلب المعلق
            if (request.status == 'pending') ...[
              SizedBox(width: Dimensions.spaceXS),
              _CancelButton(requestId: request.id),
            ],
          ],
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  final String requestId;
  const _CancelButton({required this.requestId});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        HapticFeedback.lightImpact();
        final prov =
            Provider.of<RequestProvider>(context, listen: false);
        try {
          await prov.deleteRequest(requestId);
          if (context.mounted) {
            AnimatedToast.show(
              context,
              message: 'تم إلغاء الطلب',
              type: ToastType.success,
            );
          }
        } catch (e) {
          if (context.mounted) {
            AnimatedToast.show(
              context,
              message: 'تعذر إلغاء الطلب',
              type: ToastType.error,
            );
          }
        }
      },
      child: Container(
        padding: EdgeInsets.all(Dimensions.spaceXS),
        decoration: BoxDecoration(
          color: CustomColors.COLOR_ERROR_LIGHT,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.close,
          size: Dimensions.iconS,
          color: CustomColors.COLOR_ERROR,
        ),
      ),
    );
  }
}

class _EmptyDonors extends StatelessWidget {
  const _EmptyDonors();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search,
              size: 64, color: CustomColors.COLOR_TEXT_SECONDARY),
          SizedBox(height: Dimensions.spaceM),
          Text(
            'لا يوجد متبرعون في هذا الطلب',
            style: TextStyle(
              fontSize: Dimensions.fontMedium,
              fontWeight: FontWeight.w700,
              color: CustomColors.COLOR_TEXT_SECONDARY,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final RequestModel rep;
  final String needKey;

  const _BottomActions({required this.rep, required this.needKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Dimensions.screenPadding),
      decoration: BoxDecoration(
        color: CustomColors.COLOR_WHITE,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.person_add_alt_1,
                label: 'طلب من متبرعين',
                color: CustomColors.COLOR_PRIMARY,
                onTap: () => _addDonors(context),
              ),
            ),
            SizedBox(width: Dimensions.spaceS),
            Expanded(
              child: _ActionButton(
                icon: Icons.share,
                label: 'مشاركة',
                color: const Color(0xFF0EA5E9),
                onTap: () {
                  final text =
                      'طلب تبرع بالدم — Hayah Plus\nكود الطلب: ${MyRequestCard.codeOf(rep)}\n'
                      'فصيلة الدم: ${rep.bloodType}';
                  Clipboard.setData(ClipboardData(text: text));
                  AnimatedToast.show(
                    context,
                    message: 'تم نسخ الكود',
                    type: ToastType.success,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// فتح البحث لإضافة متبرعين جدد لنفس الاحتياج
  Future<void> _addDonors(BuildContext context) async {
    final searchProvider =
        Provider.of<SearchProvider>(context, listen: false);
    searchProvider.setBloodType(rep.bloodType);

    if (rep.patientName != null && rep.hospitalName != null) {
      searchProvider.setSearchRequestData(
        patientName: rep.patientName!,
        hospitalName: rep.hospitalName!,
        bagsCount: rep.bagsCount,
        requestId: rep.id, // الـ RPC بيحلها لمجموعة الاحتياج
      );
    }

    await searchProvider.searchDonors();
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SearchResultsPage()),
      );
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: Dimensions.spaceS),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: Dimensions.iconM),
              SizedBox(width: Dimensions.spaceXS),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Dimensions.fontRegular,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
