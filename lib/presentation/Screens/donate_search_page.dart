import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Provider/search_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/custom_button.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/donation_message_widget.dart';
import '../../Widgets/search_widgets.dart';
import 'search_results_page.dart';

/// صفحة البحث عن المتبرعين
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

  /// معالج تغيير النص مع debounce
  void _onTextChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        final searchProvider = Provider.of<SearchProvider>(context, listen: false);
        final query = _searchController.text.trim();
        searchProvider.setLocationQuery(query);
      }
    });
  }

  /// معالج الضغط على زر البحث
  void _onSearchPressed() {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    
    // التحقق من صحة البيانات
    final validationError = searchProvider.validationError;
    if (validationError != null) {
      _showErrorSnackBar(validationError);
      return;
    }
    
    // بدء البحث
    searchProvider.searchDonors().then((_) {
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SearchResultsPage())
        );
      }
    }).catchError((error) {
      if (mounted) {
        _showErrorSnackBar('حدث خطأ أثناء البحث: $error');
      }
    });
  }

  /// عرض رسالة خطأ
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// معالج الضغط على زر الرجوع
  Future<bool> _onWillPop() async {
    bool canPop = Navigator.canPop(context);
    if (canPop) {
      return true;
    } else {
      bool? confirmExit = await showDialog<bool>(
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
            bool canPop = await _onWillPop();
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
                    const SimpleDonationMessagesWidget(),
                    SizedBox(height: Dimensions.sizedBoxH8),
                    
                    // Blood Type Selector
                    Consumer<SearchProvider>(
                      builder: (context, searchProvider, child) {
                        return BloodTypeSelector(
                          selectedBloodType: searchProvider.selectedBloodType,
                          onBloodTypeSelected: (bloodType) {
                            searchProvider.setBloodType(bloodType);
                          },
                        );
                      },
                    ),
                    
                    SizedBox(height: Dimensions.sizedBoxH8),
                    
                    // Search Text Field
                    Consumer<SearchProvider>(
                      builder: (context, searchProvider, child) {
                        return SearchTextField(
                          controller: _searchController,
                          onChanged: (query) {
                            searchProvider.setLocationQuery(query);
                          },
                        );
                      },
                    ),
                    
                    SizedBox(height: Dimensions.sizedBoxH24),
                    
                    // Search Button
                    Consumer<SearchProvider>(
                      builder: (context, searchProvider, child) {
                        return CustomButton(
                          onPressed: searchProvider.canSearch ? _onSearchPressed : () {},
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (searchProvider.isSearching)
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              else
                                const Icon(Icons.search),
                              SizedBox(width: Dimensions.sizedBoxW8),
                              Text(
                                searchProvider.isSearching 
                                    ? "جاري البحث..." 
                                    : "عرض سجل المتبرعين",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: Dimensions.fontMedium,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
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
