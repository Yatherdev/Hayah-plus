import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../Provider/search_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/search_widgets/search_results.dart';

class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'نتائج البحث',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: CustomColors.COLOR_PRIMARY,

        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              searchProvider.doRefresh(context);
            },
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // تحذير التبرع في مراكز رسمية
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(Dimensions.spaceS),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border(
                  bottom: BorderSide(color: Colors.orange.shade300, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700, size: Dimensions.iconS),
                  SizedBox(width: Dimensions.spaceXS),
                  Text(
                    'التبرع في مراكز نقل الدم الرسمية فقط',
                    style: TextStyle(
                      fontSize: Dimensions.fontSmall,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange.shade900,
                    ),
                  ),
                ],
              ),
            ),
            // قائمة النتائج
            Expanded(
              child: Consumer<SearchProvider>(
                builder: (context, provider, child) {
                  return RefreshIndicator(
                    color: Colors.redAccent,
                    onRefresh: () => provider.doRefresh(context),
                    child: SearchResultsWidget(
                      stream: provider.resultsStream,
                      onRefresh: () => provider.doRefresh(context),
                      onSendRequest: (donor) {
                        HapticFeedback.lightImpact();
                        provider.requestDonation(donor, context);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}