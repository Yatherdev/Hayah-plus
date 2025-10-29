import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hayah/presentation/Screens/search_results_page.dart';
import 'package:provider/provider.dart';
import '../../../Utils/dimensions.dart';
import '../../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../../Widgets/custom_button.dart';
import '../../Provider/search_provider.dart';
import '../../Widgets/search_widgets/blood_type_selector.dart';
import '../../Widgets/search_widgets/search_text_field.dart';
import '../../Widgets/search_widgets/sections/donation_messages_section.dart';
import '../../Widgets/search_widgets/sections/search_button_section.dart';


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

    final ok = await searchProvider.runSearch(context);

    if (ok && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SearchResultsPage()),
      );
    }
  }

  Future<bool> _onWillPop() async {
    // نفس لوجيكك: لو مفيش رجوع في النافيجيتور اعمله exit dialog
    final canPop = Navigator.canPop(context);
    if (canPop) {
      return true;
    } else {
      final confirmExit = await showDialog<bool>(
        context: context,
        builder: (context) => const CustomExitDialog(),
      );
      return confirmExit ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) async {
          if (!didPop) {
            final canPop = await _onWillPop();
            if (canPop && context.mounted) {
              Navigator.pop(context);
            }
          }
        },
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

                    SizedBox(height: Dimensions.sizedBoxH24),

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
      ),
    );
  }
}