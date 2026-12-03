import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hayah/presentation/Screens/search_results_page.dart';
import 'package:provider/provider.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Utils/custom_toast.dart';
import 'package:hayah/Utils/request_validation_util.dart';
import '../../Provider/search_provider.dart';
import '../../Widgets/search_widgets/blood_type_selector.dart';
import '../../Widgets/search_widgets/search_text_field.dart';
import '../../Widgets/search_widgets/sections/donation_messages_section.dart';
import '../../Widgets/search_widgets/sections/search_button_section.dart';
import '../../Widgets/sheets/search_request_sheet.dart';


class DonateSearchPage extends StatefulWidget {
  const DonateSearchPage({super.key});

  @override
  State<DonateSearchPage> createState() => _DonateSearchPageState();
}

class _DonateSearchPageState extends State<DonateSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // debounce typing
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final searchProvider =
      Provider.of<SearchProvider>(context, listen: false);
      final query = _searchController.text.trim();
      searchProvider.setLocationQuery(query);
    });
  }

  Future<void> _onSearchPressed() async {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);

    // التحقق من اختيار فصيلة الدم أولاً
    if (searchProvider.selectedBloodType == null) {
      AnimatedToast.show(
        context,
        message: 'من فضلك اختر فصيلة الدم أولاً',
        type: ToastType.warning,
      );
      return;
    }

    // التحقق من إمكانية إنشاء طلب جديد
    final validationError = await RequestValidationUtil.canCreateNewRequest();
    if (!mounted) return;
    if (validationError != null) {
      AnimatedToast.show(
        context,
        message: validationError,
        type: ToastType.error,
      );
      return;
    }

    // فتح Bottom Sheet لإدخال بيانات البحث
    final result = await SearchRequestSheet.show(context);

    if (result != null && mounted) {
      // حفظ بيانات البحث في Provider
      searchProvider.setSearchRequestData(
        patientName: result['patientName'] as String,
        hospitalName: result['hospitalName'] as String,
        bagsCount: result['bagsCount'] as int,
      );

      // تنفيذ البحث
      final ok = await searchProvider.runSearch(context);

      if (ok && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SearchResultsPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(Dimensions.screenPadding),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  /// رسائل التوعية/التشجيع
                  const DonationMessagesSection(),
                  SizedBox(height: Dimensions.sizedBoxH8),

                  /// اختيار فصيلة الدم
                  Consumer<SearchProvider>(
                    builder: (context, searchProvider, _) {
                      return BloodTypeSelector(
                        selectedBloodType:
                        searchProvider.selectedBloodType,
                        onBloodTypeSelected: searchProvider.setBloodType,
                      );
                    },
                  ),

                  SizedBox(height: Dimensions.sizedBoxH8),

                  /// كتابة المكان (المحافظة/المركز...)
                  Consumer<SearchProvider>(
                    builder: (context, searchProvider, _) {
                      return SearchTextField(
                        controller: _searchController,
                        onChanged: searchProvider.setLocationQuery,
                      );
                    },
                  ),

                  SizedBox(height: Dimensions.sizedBoxH16),

                  /// تحذير التبرع في مراكز رسمية
                  Container(
                    padding: EdgeInsets.all(Dimensions.spaceM),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(Dimensions.radiusM),
                      border: Border.all(color: Colors.orange.shade300, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700, size: Dimensions.iconM),
                        SizedBox(width: Dimensions.spaceS),
                        Expanded(
                          child: Text(
                            'التبرع في مراكز نقل الدم الرسمية فقط',
                            style: TextStyle(
                              fontSize: Dimensions.fontRegular,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: Dimensions.sizedBoxH16),

                  /// زرار "عرض سجل المتبرعين"
                  Consumer<SearchProvider>(
                    builder: (context, searchProvider, _) {
                      return SearchButtonSection(
                        isSearching: searchProvider.isSearching,
                        onTap: _onSearchPressed,
                      );
                    },
                  ),

                  SizedBox(height: Dimensions.sizedBoxH8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}