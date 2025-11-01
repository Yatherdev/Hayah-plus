import 'package:flutter/material.dart';
import 'package:hayah/Widgets/search_widgets/user_card.dart';
import 'package:lottie/lottie.dart';

import '../../../Utils/dimensions.dart';
import '../../../Model/user_model.dart';
import 'animated_item_wrapper.dart';

class SearchResultsWidget extends StatelessWidget {
  final Stream<List<UserData>>? stream;
  final VoidCallback onRefresh;
  final ValueChanged<UserData> onCall;
  final ValueChanged<UserData> onSendRequest;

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
      return const _ScrollableWrapper(
        child: NoSearchStartedWidget(),
      );
    }

    return StreamBuilder<List<UserData>>(
      stream: stream,
      builder: (context, snapshot) {
        Widget body;

        if (snapshot.connectionState == ConnectionState.waiting) {
          body = const LoadingResultsWidget();
        } else if (snapshot.hasError) {
          body = ErrorResultsWidget(
            error: snapshot.error.toString(),
            onRetry: onRefresh,
          );
        } else {
          final users = snapshot.data ?? [];
          body = users.isEmpty
              ? NoResultsWidget(onRetry: onRefresh)
              : ResultsListWidget(
            users: users,
            onCall: onCall,
            onSendRequest: onSendRequest,
          );
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutQuad,
          switchOutCurve: Curves.easeInQuad,
          child: _ScrollableWrapper(
            key: ValueKey(body.runtimeType.toString()),
            child: body,
          ),
        );
      },
    );
  }
}

///
/// Scroll wrapper that ensures vertical centering when content is shorter than viewport.
///
class _ScrollableWrapper extends StatelessWidget {
  final Widget child;
  const _ScrollableWrapper({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.symmetric(
      horizontal: Dimensions.spaceXS,
      vertical: Dimensions.spaceXS,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // نحسب أقل ارتفاع لازم يكون نفس ارتفاع الشاشة تقريبًا
        final double minH = (constraints.maxHeight - padding.vertical).toDouble();
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            decelerationRate: ScrollDecelerationRate.fast,
          ),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minH < 0 ? 0 : minH,
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}
///
/// UI state widgets (empty / loading / error)
///

class NoSearchStartedWidget extends StatelessWidget {
  const NoSearchStartedWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search,
            size: Dimensions.iconXL,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: Dimensions.spaceM),
          Text(
            'ابدأ بالبحث عن متبرعين بالدم',
            style: TextStyle(
              fontSize: Dimensions.fontMedium,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class LoadingResultsWidget extends StatelessWidget {
  const LoadingResultsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Dimensions.containerL,
      height: Dimensions.containerM,
      child: Lottie.asset(
        'assets/animations/search_processing.json',
        fit: BoxFit.contain,
        repeat: true,
      ),
    );
  }
}

class ErrorResultsWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const ErrorResultsWidget({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 250),
      scale: 1,
      curve: Curves.easeOutBack,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: Dimensions.containerL,
            height: Dimensions.containerM,
            child: Lottie.asset(
              'assets/animations/error.json',
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),
          SizedBox(height: Dimensions.spaceS),
          Text(
            'حدث خطأ أثناء البحث',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.fontRegular,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Dimensions.spaceXS),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: Icon(
              Icons.refresh,
              size: Dimensions.iconS,
            ),
            label: Text(
              'إعادة المحاولة',
              style: TextStyle(
                fontSize: Dimensions.fontRegular,
              ),
            ),
          )
        ],
      ),
    );
  }
}

class NoResultsWidget extends StatelessWidget {
  final VoidCallback onRetry;
  const NoResultsWidget({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutQuad,
      offset: const Offset(0, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_outlined,
            size: Dimensions.iconXL,
            color: Colors.red.shade400,
          ),
          SizedBox(height: Dimensions.spaceS),
          Text(
            'لا توجد نتائج مطابقة',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.fontRegular,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Dimensions.spaceXS),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: Icon(
              Icons.refresh,
              size: Dimensions.iconS,
            ),
            label: Text(
              'إعادة البحث',
              style: TextStyle(
                fontSize: Dimensions.fontRegular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResultsListWidget extends StatelessWidget {
  final List<UserData> users;
  final ValueChanged<UserData> onCall;
  final ValueChanged<UserData> onSendRequest;

  const ResultsListWidget({
    super.key,
    required this.users,
    required this.onCall,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(
        decelerationRate: ScrollDecelerationRate.fast,
      ),
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final animDelay = Duration(milliseconds: 40 * index);

        return AnimatedItemWrapper(
          delay: animDelay,
          child: UserCardWidget(
            user: user,
            onCall: () => onCall(user),
            onSendRequest: () => onSendRequest(user),
          ),
        );
      },
    );
  }
}