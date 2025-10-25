import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';

class AboutAppPage extends StatefulWidget {
  const AboutAppPage({super.key});

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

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
    return PopScope(
      canPop: false, // ممنوع الرجوع تلقائيًا
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (!didPop) {
          final bool shouldExit = await _showCustomExitDialog();
          if (shouldExit && context.mounted) {
            Navigator.pop(context);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            onPressed: _handleBackButtonPress, // نفس سلوك زر الرجوع
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: Dimensions.iconM,
            ),
          ),
          backgroundColor: Colors.red.shade700,
          title: Text(
            "عن التطبيق",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: Dimensions.fontLarge,
            ),
          ),
          centerTitle: true,
          toolbarHeight: Dimensions.appBarHeight,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(Dimensions.screenPadding),
          child: FadeInUp(
            duration: const Duration(milliseconds: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Icon(
                    Icons.bloodtype,
                    color: Colors.red.shade700,
                    size: Dimensions.imageProfile,
                  ),
                ),
                SizedBox(height: Dimensions.sizedBoxH24),
                Center(
                  child: Text(
                    "قطرات من دمك تقدر تنقذ حياة",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Dimensions.fontExtraLarge,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
                SizedBox(height: Dimensions.sizedBoxH16),
                Center(
                  child: Pulse(
                    infinite: true,
                    duration: const Duration(seconds: 10),
                    child: Text(
                      '"ومن أحياها فكأنما أحيا الناس جميعًا"',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: Dimensions.fontMedium,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Dimensions.sizedBoxH24),
                Text(
                  "في كل يوم، وفي كل لحظة، فيه حد بيحارب علشان يعيش… محتاج نقطة دم تكون سبب في نجاته. "
                      "الفكرة بسيطة، بس أثرها عظيم: تبرّعك ممكن ينقذ حياة إنسان فعلاً.\n\n"
                      "من هنا بدأ تطبيق حياه + منصة إنسانية هدفها توصيل المتبرعين بالمرضى المحتاجين للدم بسرعة وسهولة، وفي كل محافظات مصر.\n\n"
                      "هدفنا إننا نخلّي التبرع بالدم حاجة سهلة، قريبة، وإنسانية. "
                      "بضغطة واحدة تقدر تساعد، وتكون سبب في أمل جديد لحد تاني.\n\n"
                      "كل متبرع فينا هو بطل حقيقي… لأنك بتتبرع مش بس بدمك، لكن بحياة جديدة لحد تاني",
                  style: TextStyle(
                    fontSize: Dimensions.fontRegular,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                SizedBox(height: Dimensions.sizedBoxH4),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(Dimensions.spaceM),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    borderRadius: BorderRadius.circular(Dimensions.radiusM),
                  ),
                  child: Text(
                    " إذا تم تبرعك فشكراً لأنك إختارات تساعد…\n"
                        "وإذا كنت محتاج دم فلا تقلق ستلقى متبرع\n"
                        " شفا الله جميع الأمه وأدام علينا العافيه ",
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontSize: Dimensions.fontRegular,
                      color: Colors.white,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: Dimensions.sizedBoxH4),
              ],
            ),
          ),
        ),
      ),
    );
  }

// دالة موحدة لعرض الـ CustomExitDialog
  Future<bool> _showCustomExitDialog() async {
    final bool? exitConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const CustomExitDialog(), // نفس الويدجت بتاعتك
    );
    return exitConfirmed ?? false;
  }

// دالة للضغط على زر الرجوع في الـ AppBar
  void _handleBackButtonPress() {
    _showCustomExitDialog().then((shouldExit) {
      if (shouldExit && context.mounted) {
        Navigator.pop(context);
      }
    });
  }
}