import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Provider/search_provider.dart';
import '../../Utils/custom_color.dart';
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
        child: Consumer<SearchProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              color: Colors.redAccent,
              onRefresh: () => provider.doRefresh(context),
              child: SearchResultsWidget(
                stream: provider.resultsStream,
                onRefresh: () => provider.doRefresh(context),
                onCall: (donor) => provider.callDonor(donor, context),
                onSendRequest: (donor) =>
                    provider.requestDonation(donor, context),
              ),
            );
          },
        ),
      ),
    );
  }
}