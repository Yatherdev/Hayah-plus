import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hayah/Widgets/requests_widgets/request_header_bar.dart';
import 'package:provider/provider.dart';
import '../../Model/requests_model.dart';
import '../../Provider/search_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import 'animated_scroll.dart';
import 'buttons.dart';
import 'card_shell.dart';
import '../../presentation/Screens/search_results_page.dart';

class MyRequestCard extends StatefulWidget {
  final RequestModel request;
  final int donorCount;

  const MyRequestCard({
    super.key,
    required this.request,
    this.donorCount = 1,
  });

  @override
  State<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends State<MyRequestCard> {

  String _getRequestCode() {
    // كود الاحتياج — موحّد لكل طلبات نفس الحاجة مهما كان عدد المتبرعين
    final raw = widget.request.needId ?? widget.request.id;
    final clean = raw.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    if (clean.length >= 8) {
      return clean.substring(clean.length - 8);
    }
    return clean;
  }

  @override
  Widget build(BuildContext context) {
    return FadeSlide(
      child: FancyCardShell(
        header: RequestHeaderBar(
          status: widget.request.status,
          rightText: "كود الطلب: ${_getRequestCode()}",
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // كود الطلب كبير
            Center(
              child: Text(
                _getRequestCode(),
                style: TextStyle(
                  fontSize: Dimensions.fontTitle,
                  fontWeight: FontWeight.bold,
                  color: CustomColors.COLOR_PRIMARY,
                  letterSpacing: 2,
                ),
              ),
            ),
            SizedBox(height: Dimensions.spaceM),
            // عدد الأكياس + عدد المتبرعين
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bloodtype, color: CustomColors.COLOR_PRIMARY, size: Dimensions.iconM),
                SizedBox(width: Dimensions.spaceS),
                Text(
                  'عدد الأكياس: ${widget.request.bagsCount}',
                  style: TextStyle(
                    fontSize: Dimensions.fontMedium,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            if (widget.donorCount > 1) ...[
              SizedBox(height: Dimensions.spaceXS),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_alt, color: Colors.green.shade700, size: Dimensions.iconS),
                  SizedBox(width: Dimensions.spaceXS),
                  Text(
                    'تم الطلب من ${widget.donorCount} متبرع',
                    style: TextStyle(
                      fontSize: Dimensions.fontSmall,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ],
            if (widget.request.remainingBags > 0 && widget.request.remainingBags < widget.request.bagsCount)
              SizedBox(height: Dimensions.spaceXS),
            if (widget.request.remainingBags > 0 && widget.request.remainingBags < widget.request.bagsCount)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: Dimensions.iconS),
                  SizedBox(width: Dimensions.spaceXS),
                  Text(
                    'المتبقي: ${widget.request.remainingBags}',
                    style: TextStyle(
                      fontSize: Dimensions.fontSmall,
                      fontWeight: FontWeight.w500,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            SizedBox(height: Dimensions.spaceM),
            // الأزرار
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            label: 'مشاركة',
            icon: Icons.share,
            onTap: _shareRequest,
            color: CustomColors.COLOR_PRIMARY,
          ),
        ),
        SizedBox(width: Dimensions.spaceS),
        Expanded(
          child: PrimaryButton(
            label: 'عرض المتبرعين',
            icon: Icons.people,
            onTap: _showDonors,
            color: CustomColors.COLOR_SECONDARY,
          ),
        ),
      ],
    );
  }

  void _shareRequest() {
    final code = _getRequestCode();
    final shareText = 'طلب تبرع بالدم\nكود الطلب: $code\nفصيلة الدم: ${widget.request.bloodType}';
    
    Clipboard.setData(ClipboardData(text: shareText));
    AnimatedToast.show(
      context,
      message: 'تم نسخ بيانات الطلب',
      type: ToastType.success,
    );
  }

  Future<void> _showDonors() async {
    // تعيين فصيلة الدم في SearchProvider ثم تنفيذ البحث
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    searchProvider.setBloodType(widget.request.bloodType);
    
    // تعيين بيانات البحث من الطلب
    if (widget.request.patientName != null && widget.request.hospitalName != null) {
      searchProvider.setSearchRequestData(
        patientName: widget.request.patientName!,
        hospitalName: widget.request.hospitalName!,
        bagsCount: widget.request.bagsCount,
        requestId: widget.request.id, // لحفظ ID الطلب لعرض حالة المتبرعين
      );
    }
    
    // تنفيذ البحث
    await searchProvider.searchDonors();
    
    if (mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const SearchResultsPage(),
        ),
      );
    }
  }
}
