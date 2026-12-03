import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hayah/Widgets/requests_widgets/request_header_bar.dart';
import 'package:provider/provider.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Provider/search_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/Dialogs/delete_dialog.dart';
import '../../core/app_dialog_core.dart';
import '../Dialogs/app_dialog.dart';
import 'request_status_utils.dart';
import 'animated_scroll.dart';
import 'buttons.dart';
import 'card_shell.dart';
import '../../presentation/Screens/search_results_page.dart';

class MyRequestCard extends StatefulWidget {
  final RequestModel request;

  const MyRequestCard({super.key, required this.request});

  @override
  State<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends State<MyRequestCard> {

  String _getRequestCode() {
    // استخدام أول 8 أحرف من ID ككود الطلب
    if (widget.request.id.length >= 8) {
      return widget.request.id.substring(0, 8).toUpperCase();
    }
    return widget.request.id.toUpperCase();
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
            // عدد الأكياس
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

  Future<void> _showDeleteConfirmation() async {
    final provider = Provider.of<RequestProvider>(context, listen: false);

    // استدعاء الديالوج الجديد
    final result = await showDeleteDialog(context);

    // لو المستخدم أكد الحذف
    if (result == DialogResult.confirmed) {
      try {
        await provider.deleteRequest(widget.request.id);
        if (!mounted) return;

        AnimatedToast.show(
          context,
          message: 'تم الحذف بنجاح',
          type: ToastType.success,
        );
      } catch (e) {
        if (!mounted) return;

        AnimatedToast.show(
          context,
          message: 'حدث خطأ أثناء الحذف: $e',
          type: ToastType.error,
        );
      }
    }
  }
}
