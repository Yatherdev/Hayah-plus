import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:hayah/Utils/custom_color.dart';
import '../../Utils/dimensions.dart';
import 'main_layout.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // دالة الرجوع الذكية
  void _handleBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      // لو مفيش صفحة قبلها → نروح للـ MainLayout
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainLayout()),
        (route) => false,
      );
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        title,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontSize: Dimensions.fontExtraLarge,
          fontWeight: FontWeight.bold,
          color: CustomColors.COLOR_PRIMARY,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify, // توزيع متساوي للأسطر
        style: TextStyle(
          fontSize: Dimensions.fontRegular,
          height: 1.7,
          color: Colors.grey[850],
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildListItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 5, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: TextDirection.rtl,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5, top: 15),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: Dimensions.fontRegular,
                height: 1.7,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          onPressed: _handleBack,
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: Dimensions.iconM,
            color: CustomColors.COLOR_BLACK,
          ),
        ),
        backgroundColor: Colors.red.shade700,
        title: Text(
          "سياسة الخصوصية",
          style: TextStyle(
            color: CustomColors.COLOR_BLACK,
            fontWeight: FontWeight.bold,
            fontSize: Dimensions.fontLarge,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        toolbarHeight: Dimensions.appBarHeight,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Dimensions.screenPadding),
        child: FadeInUp(
          duration: const Duration(milliseconds: 800),
          child: Column(
            textDirection: TextDirection.rtl,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Icon(
                  Icons.privacy_tip,
                  color: CustomColors.COLOR_PRIMARY,
                  size: Dimensions.imageProfile,
                ),
              ),
              const SizedBox(height: 28),

              Center(
                child: Text(
                  "خصوصيتك هي أولويتنا",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Dimensions.fontExtraLarge + 2,
                    fontWeight: FontWeight.bold,
                    color: CustomColors.COLOR_PRIMARY,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildParagraph(
                "مرحبًا بك في تطبيق حياه + . نحن نولي خصوصيتك أهمية كبرى، وهذه السياسة توضح كيفية جمعنا، استخدامنا، وحمايتنا لبياناتك الشخصية أثناء استخدامك للتطبيق.",
              ),

              _buildSectionTitle("1. المعلومات التي نجمعها"),
              _buildParagraph("نقوم بجمع نوعين من المعلومات:"),
              _buildListItem(
                "المعلومات الشخصية التي تقدمها بنفسك: مثل الاسم، رقم الهاتف، فصيلة الدم، والموقع الجغرافي بموافقتك الصريحة.",
              ),
              _buildListItem(
                "المعلومات التلقائية: مثل نوع الجهاز، نظام التشغيل، ومعرفات الجهاز لتحسين الأداء وتشخيص الأخطاء.",
              ),

              _buildSectionTitle("2. كيفية استخدامنا للمعلومات"),
              _buildParagraph("نستخدم بياناتك فقط لتحقيق الأهداف التالية:"),
              _buildListItem(
                "تسهيل عملية التبرع بالدم وربط المتبرعين بالمرضى بسرعة وأمان.",
              ),
              _buildListItem(
                "إرسال إشعارات عاجلة حول طلبات التبرع أو تحديثات مهمة في التطبيق.",
              ),
              _buildListItem("تحليل الأداء، منع الاحتيال، وتعزيز أمان الخدمة."),

              _buildSectionTitle("3. مشاركة المعلومات"),
              _buildParagraph(
                "لا نبيع بياناتك أبدًا. نشاركها فقط في الحالات التالية:",
              ),
              _buildListItem(
                "بين المتبرع والمريض: بعد موافقة الطرفين، وفقط للمعلومات الضرورية (مثل رقم الهاتف).",
              ),
              _buildListItem(
                "الامتثال للقوانين: إذا طُلب منا ذلك رسميًا أو لحماية حقوق المستخدمين.",
              ),

              _buildSectionTitle("4. أمن البيانات"),
              _buildParagraph(
                "نستخدم تشفيرًا متقدمًا وإجراءات أمنية صارمة لحماية بياناتك. ومع ذلك، لا توجد تقنية آمنة 100%، لذا ننصح باستخدام كلمات مرور قوية.",
              ),

              _buildSectionTitle("5. حقوقك كمستخدم"),
              _buildParagraph(
                "لديك الحق الكامل في الوصول إلى بياناتك، تعديلها، أو طلب حذفها من خلال إعدادات التطبيق في أي وقت.",
              ),

              _buildSectionTitle("6. خصوصية الأطفال"),
              _buildParagraph(
                "التطبيق مخصص لمن هم فوق 18 عامًا. لا نجمع بيانات الأطفال عن قصد، ونحذف أي بيانات تُكتشف فورًا.",
              ),

              _buildSectionTitle("7. تحديثات السياسة"),
              _buildParagraph(
                "قد نُحدّث هذه السياسة دوريًا. سنُعلمك بأي تغيير جوهري عبر إشعار داخل التطبيق.",
              ),

              const SizedBox(height: 32),

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(Dimensions.spaceM),
                decoration: BoxDecoration(
                  color: CustomColors.COLOR_PRIMARY,
                  borderRadius: BorderRadius.circular(Dimensions.radiusM),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.shade100.withValues(alpha: 0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  "إستخدامك المستمر للتطبيق يُعتبر موافقة صريحة على شروط سياسة الخصوصية هذه وأي تحديثات مستقبلية.",
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: Dimensions.fontRegular,
                    color: Colors.white,
                    height: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
