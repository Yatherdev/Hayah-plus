import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Provider/search_provider.dart';
import '../../Services/communication_service.dart';
import '../../Model/user_model.dart';
import '../../Widgets/search_widgets.dart';

/// صفحة نتائج البحث
class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key});

  /// معالج إجراء مكالمة
  Future<void> _handleCall(UserData donor, BuildContext context) async {
    final communicationService = CommunicationService();
    final success = await communicationService.makePhoneCall(donor.phone);
    
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'غير قادر على إجراء المكالمة',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
  }

  /// معالج إرسال طلب تبرع
  Future<void> _handleSendRequest(UserData donor, BuildContext context) async {
    final communicationService = CommunicationService();
    
    // التحقق من تسجيل الدخول
    if (!communicationService.isLoggedIn()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى تسجيل الدخول أولاً', textDirection: TextDirection.rtl),
          ),
        );
      }
      return;
    }

    try {
      final success = await communicationService.sendDonationRequest(
        toUid: donor.id,
        bloodType: donor.bloodType,
        message: '${donor.firstName} ${donor.secondName}، تم إرسال طلب تبرع بفصيلة دم ${donor.bloodType}',
      );

      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ تم إرسال طلب التبرع بنجاح', textDirection: TextDirection.rtl),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('حدث خطأ أثناء إرسال الطلب - اتصل بالمتبرع', textDirection: TextDirection.rtl),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء إرسال الطلب - اتصل بالمتبرع', textDirection: TextDirection.rtl),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('نتائج البحث'),
        backgroundColor: Colors.red[400],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final searchProvider = Provider.of<SearchProvider>(context, listen: false);
              searchProvider.refreshSearch();
            },
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Consumer<SearchProvider>(
          builder: (context, searchProvider, child) {
            return SearchResultsWidget(
              stream: searchProvider.resultsStream,
              onRefresh: () => searchProvider.refreshSearch(),
              onCall: (donor) => _handleCall(donor, context),
              onSendRequest: (donor) => _handleSendRequest(donor, context),
            );
          },
        ),
      ),
    );
  }
}