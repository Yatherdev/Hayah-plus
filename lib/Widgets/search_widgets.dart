// lib/presentation/Widgets/search_widgets.dart (unchanged)
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../Utils/dimentions.dart';
import '../Provider/search_provider.dart';
import '../Model/user_model.dart';

/// Widget لاختيار فصيلة الدم
class BloodTypeSelector extends StatelessWidget {
  final String? selectedBloodType;
  final Function(String) onBloodTypeSelected;

  const BloodTypeSelector({
    super.key,
    required this.selectedBloodType,
    required this.onBloodTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: (SearchProvider.bloodTypes.length / 2).ceil() * 70.0,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: SearchProvider.bloodTypes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 3.2,
        ),
        itemBuilder: (context, index) {
          final blood = SearchProvider.bloodTypes[index];
          final isSelected = blood == selectedBloodType;

          return GestureDetector(
            onTap: () => onBloodTypeSelected(blood),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: isSelected ? Colors.red : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(Dimensions.radiusM),
                border: Border.all(
                  color: isSelected
                      ? Colors.red.shade700
                      : Colors.red.withOpacity(.1),
                ),
              ),
              child: Center(
                child: Text(
                  blood,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontSize: Dimensions.fontLarge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Widget لحقل البحث
class SearchTextField extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;

  const SearchTextField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.text,
      controller: controller,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        hintText: 'اكتب المحافظة أو المركز أو المنطقه (اختياري)...',
        hintTextDirection: TextDirection.rtl,
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
        ),
        helperStyle: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
      onChanged: onChanged,
    );
  }
}

/// Widget لنتائج البحث
class SearchResultsWidget extends StatelessWidget {
  final Stream<List<UserData>>? stream;
  final Function() onRefresh;
  final Function(UserData) onCall;
  final Function(UserData) onSendRequest;

  const SearchResultsWidget({
    super.key,
    required this.stream,
    required this.onRefresh,
    required this.onCall,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    if (stream == null) {
      return const _NoSearchStartedWidget();
    }

    return StreamBuilder<List<UserData>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingWidget();
        }

        if (snapshot.hasError) {
          return _ErrorWidget(
            error: snapshot.error.toString(),
            onRetry: onRefresh,
          );
        }

        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return _NoResultsWidget(onRetry: onRefresh);
        }

        return _ResultsListWidget(
          users: users,
          onCall: onCall,
          onSendRequest: onSendRequest,
        );
      },
    );
  }
}

/// Widget عندما لم يبدأ البحث
class _NoSearchStartedWidget extends StatelessWidget {
  const _NoSearchStartedWidget();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        textDirection: TextDirection.rtl,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'يرجى بدء البحث أولاً',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

/// Widget التحميل
class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return  Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: Dimensions.containerXL,
            height: Dimensions.containerM,
            child: Lottie.asset(
              'Assets/animations/searchProcessing.json',
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'جاري تحميل النتائج...',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}

/// Widget الخطأ
class _ErrorWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorWidget({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'حدث خطأ أثناء البحث',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'تأكد من اتصالك بالإنترنت وحاول مرة أخرى',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget عدم وجود نتائج
class _NoResultsWidget extends StatelessWidget {
  final VoidCallback onRetry;

  const _NoResultsWidget({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text(
            'لا توجد نتائج مطابقة',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'جرب البحث بفصيلة دم أو موقع مختلف',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة البحث'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget قائمة النتائج
class _ResultsListWidget extends StatelessWidget {
  final List<UserData> users;
  final Function(UserData) onCall;
  final Function(UserData) onSendRequest;

  const _ResultsListWidget({
    required this.users,
    required this.onCall,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView.builder(
          padding: EdgeInsets.all(Dimensions.spaceS),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return _UserCardWidget(
              user: user,
              onCall: () => onCall(user),
              onSendRequest: () => onSendRequest(user),
            );
          },
        ),
      ),
    );
  }
}

/// Widget بطاقة المستخدم

class _UserCardWidget extends StatelessWidget {
  final UserData user;
  final VoidCallback onCall;
  final VoidCallback onSendRequest;

  const _UserCardWidget({
    required this.user,
    required this.onCall,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    final address = '${user.governorate} - ${user.center} - ${user.village}';

    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.spaceL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          _HeaderBar(
            bloodType: user.bloodType,
            lastDonate: user.lastDonate,
          ),
          Padding(
            padding: EdgeInsets.all(Dimensions.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // معلومات المستخدم
                Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: Dimensions.sizedBoxH32,
                          backgroundImage: const AssetImage('Assets/images/person.webp') as ImageProvider,
                        ),
                      ],
                    ),
                    SizedBox(width: Dimensions.spaceM),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${user.firstName} ${user.secondName}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: Dimensions.fontLarge,
                              color: Colors.red[800],
                            ),
                          ),
                          Text(
                            address,
                            style: TextStyle(
                              fontSize: Dimensions.fontSmall,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Dimensions.spaceXXS),
                // الأزرار
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onCall,
                        icon: Icon(Icons.phone, size: Dimensions.buttonIconSize),
                        label: const Text('اتصال'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXS),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Dimensions.radiusS),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: Dimensions.spaceS),
                    ElevatedButton.icon(
                      onPressed: onSendRequest,
                      icon: Icon(Icons.bloodtype, size: Dimensions.buttonIconSize),
                      label: const Text('طلب تبرع'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.spaceXS,
                          vertical: Dimensions.spaceXS,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusS),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// الهيدر بار المخصص - باللون الأحمر وفصيلة الدم + lastDonate
class _HeaderBar extends StatelessWidget {
  final String bloodType;
  final String? lastDonate;

  const _HeaderBar({
    required this.bloodType,
    required this.lastDonate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceS,
        vertical: Dimensions.spaceXXS,
      ),
      decoration: BoxDecoration(
        color: Colors.red, // اللون الأحمر كما طلبت
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Dimensions.radiusL),
          topRight: Radius.circular(Dimensions.radiusL),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // فصيلة الدم في الجهة اليمنى
          Text(
              "فصيلة دم المتبرع : $bloodType",
              style: _headerStyle,
              textDirection: TextDirection.rtl
          ),
          // lastDonate في الجهة اليسرى (إذا كان موجوداً)
          if (lastDonate != null && lastDonate!.isNotEmpty)
            Text(
              "تاريخ آخر تبرع : $lastDonate",
              style: _headerStyle,
              textDirection: TextDirection.rtl,
            )
          else
            SizedBox(width: Dimensions.spaceS),
        ],
      ),
    );
  }
  TextStyle get _headerStyle => TextStyle(
    color: Colors.white,
    fontSize: Dimensions.fontSmall,
    fontWeight: FontWeight.bold,
  );
}